import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../localization/app_localizations.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/student_register_screen.dart';

enum _AuthRequiredAction { login, register }

/// Explains why a guest must authenticate before using an account-owned action.
///
/// This is a navigation/UX gate only. Database RLS and authorized RPCs remain
/// the final security boundary.
class AuthRequiredDialog {
  const AuthRequiredDialog._();

  static Future<void> show(BuildContext context) async {
    final loc = AppLocalizations.of(context);
    final action = await showDialog<_AuthRequiredAction>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            const Icon(Icons.lock_outline_rounded, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                loc.translate('authRequiredTitle'),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          loc.translate('authRequiredMessage'),
          style: const TextStyle(fontSize: 14, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(loc.translate('cancelBtn')),
          ),
          OutlinedButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_AuthRequiredAction.login),
            child: Text(loc.translate('login')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () =>
                Navigator.of(dialogContext).pop(_AuthRequiredAction.register),
            child: Text(loc.translate('registerStudentTitle')),
          ),
        ],
      ),
    );

    if (!context.mounted || action == null) return;
    final destination = action == _AuthRequiredAction.login
        ? const LoginScreen()
        : const StudentRegisterScreen();
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => destination));
  }
}

/// Full-page boundary for routes that belong only to authenticated accounts.
///
/// This protects direct navigation as well as buttons that lead to the route.
class AuthRequiredPage extends StatelessWidget {
  const AuthRequiredPage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 64,
                color: AppColors.primary,
              ),
              SizedBox(height: 18),
              Text(
                loc.translate('authRequiredTitle'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary(context),
                ),
              ),
              SizedBox(height: 10),
              Text(
                loc.translate('authRequiredMessage'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: AppColors.textSecondary(context),
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: () => AuthRequiredDialog.show(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text(loc.translate('login')),
              ),
              TextButton(
                onPressed: () => AuthRequiredDialog.show(context),
                child: Text(loc.translate('registerStudentTitle')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
