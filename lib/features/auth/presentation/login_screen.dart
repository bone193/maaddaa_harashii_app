import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/models/user_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/islamic_app_emblem.dart';
import '../providers/auth_provider.dart';
import '../services/supabase_auth_service.dart';
import 'student_register_screen.dart';
import '../../home/presentation/main_navigation_screen.dart';
import '../../admin/presentation/unified_admin_dashboard_screen.dart';
import 'welcome_gateway_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePass = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() async {
    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    if (_formKey.currentState!.validate()) {
      final authProv = context.read<AuthProvider>();
      final success = await authProv.login(
        _phoneController.text.trim(),
        _passwordController.text.trim(),
      );

      if (success && mounted) {
        final destination = authProv.currentUser?.role == UserRole.admin
            ? const UnifiedAdminDashboardScreen()
            : const MainNavigationScreen();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => destination),
          (route) => false,
        );
      }
    }
  }

  void _showForgotPasswordDialog(BuildContext context, AppLocalizations loc) {
    final resetEmailCtrl = TextEditingController(text: _phoneController.text);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.lock_reset_rounded, color: Color(0xFF0D3823)),
            const SizedBox(width: 8),
            Text(
              loc.translate('forgotPasswordLink'),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.translate('passwordRecoveryUnavailable'),
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary(context)),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: resetEmailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'maqaa@example.com',
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('close')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D3823),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final sent = await context
                  .read<AuthProvider>()
                  .requestPasswordReset(resetEmailCtrl.text.trim());
              if (!mounted || !ctx.mounted) return;
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    loc.translate(sent
                        ? 'forgotPasswordSent'
                        : 'passwordRecoveryUnavailable'),
                  ),
                  backgroundColor: const Color(0xFF0D3823),
                ),
              );
            },
            child: Text(loc.translate('submit')),
          ),
        ],
      ),
    );
  }

  void _handleBackNavigation(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const WelcomeGatewayScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProv = context.watch<AuthProvider>();
    final langProv = context.watch<LanguageProvider>();
    final loc = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBackNavigation(context);
      },
      child: Theme(
        data: AppTheme.lightTheme,
        child: Directionality(
          textDirection: langProv.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.scaffoldBg(context),
            appBar: AppBar(
              elevation: 0,
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                onPressed: () => _handleBackNavigation(context),
              ),
              title: Text(
                loc.translate('login'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),

                    // Institution Emblem & Logo Placeholder matching guidelines
                    const Center(
                      child: IslamicAppEmblem(size: 80, borderWidth: 2.5),
                    ),
                    const SizedBox(height: 16),

                    // Exact Institution Name per requirement
                    const Text(
                      'MAADDAA HARAASHII\nSHEEKH ADAM TUULA',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0D3823),
                        height: 1.3,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Subtitle
                    Text(
                      loc.translate('loginSubtitle'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    SizedBox(height: 20),

                    // Supabase Status Banner (if not yet configured)
                    if (!SupabaseConfig.isConfigured)
                      Container(
                        margin: const EdgeInsets.only(bottom: 18),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceBg(context),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: Color(0xFFD97706),
                              size: 20,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Backend not configured. Sign-in and registration are unavailable.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF92400E),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Error message banner
                    if (authProv.errorMessage != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 18),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: Color(0xFFDC2626),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                authProv.errorMessage!,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFDC2626),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: Color(0xFFDC2626),
                              ),
                              onPressed: () => authProv.clearError(),
                            ),
                          ],
                        ),
                      ),

                    // Temporary development email input until SMS Auth is
                    // configured in the hosted Supabase project.
                    AppTextField(
                      controller: _phoneController,
                      label: 'Imeelii',
                      hintText: 'maqaa@example.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return loc.translate('requiredError');
                        }
                        if (!SupabaseAuthService.isValidEmail(val)) {
                          return 'Imeelii sirrii galchaa.';
                        }
                        return null;
                      },
                    ),

                    // Reusable Password Input with Show/Hide toggle
                    AppTextField(
                      controller: _passwordController,
                      label: loc.translate('passwordHint'),
                      hintText: '••••••••',
                      prefixIcon: Icons.lock_outline_rounded,
                      isPassword: true,
                      obscureText: _obscurePass,
                      onToggleObscure: () =>
                          setState(() => _obscurePass = !_obscurePass),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return loc.translate('requiredError');
                        }
                        if (val.length < 6) {
                          return 'Jechi icchiitii yoo xiqqaate herrega 6 qabaachuu qaba';
                        }
                        return null;
                      },
                    ),

                    // Forgot Password Link
                    Align(
                      alignment: langProv.isArabic
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: TextButton(
                        onPressed: () =>
                            _showForgotPasswordDialog(context, loc),
                        child: Text(
                          loc.translate('forgotPasswordLink'),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0D3823),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Submit Login Button with Loading Indicator
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D3823),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 1,
                        ),
                        onPressed: authProv.isLoading ? null : _onLogin,
                        child: authProv.isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                loc.translate('login'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // "Don't have an account? Register" navigation link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          loc.translate('noAccountYet'),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const StudentRegisterScreen(),
                              ),
                            );
                          },
                          child: Text(
                            loc.translate('registerNowLink'),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0D3823),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
}
