import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../providers/client_portal_provider.dart';
import 'client_portal_dashboard_screen.dart';

class ClientPortalAccessScreen extends StatefulWidget {
  const ClientPortalAccessScreen({super.key});

  @override
  State<ClientPortalAccessScreen> createState() => _ClientPortalAccessScreenState();
}

class _ClientPortalAccessScreenState extends State<ClientPortalAccessScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identityController = TextEditingController(text: 'abdulsalam@example.com');
  final _codeController = TextEditingController(text: 'PORTAL-9821');

  @override
  void dispose() {
    _identityController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;

    final prov = context.read<ClientPortalProvider>();
    final success = prov.loginClient(
      emailOrPhone: _identityController.text,
      accessCode: _codeController.text,
    );

    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const ClientPortalDashboardScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final portalProv = context.watch<ClientPortalProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: const Text(
          'Seensa Poortaalii Maamilaa (Client Portal)',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Lock Emblem
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: AppColors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.vpn_key_rounded,
                          color: AppColors.primary,
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Poortaalii Pirojektii Dhuunfaa',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Poortaaliin kun maamiltoota afeeramaniif qofa banaadha. Koodii seensaa qopheessaa irraa isiniif kenname galchaa.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondaryLight,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),

                      if (portalProv.errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFCA5A5)),
                          ),
                          child: Text(
                            portalProv.errorMessage!,
                            style: const TextStyle(fontSize: 11.5, color: Color(0xFFB91C1C)),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Email / Phone
                      const Text(
                        'Imeelii ykn Bilbila Galmeeffame',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _identityController,
                        decoration: InputDecoration(
                          hintText: 'email@example.com / +2519...',
                          prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Teessoo galchaa' : null,
                      ),
                      const SizedBox(height: 14),

                      // Access Code
                      const Text(
                        'Koodii Seensaa (Access Code)',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _codeController,
                        decoration: InputDecoration(
                          hintText: 'Fkn: PORTAL-9821',
                          prefixIcon: const Icon(Icons.password_rounded, size: 20),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Koodii galchaa' : null,
                      ),
                      const SizedBox(height: 22),

                      // Login Button
                      SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _login,
                          child: const Text(
                            'Seeni (Access My Project)',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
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
