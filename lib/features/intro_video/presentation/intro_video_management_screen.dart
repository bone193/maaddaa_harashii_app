import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';

class IntroVideoManagementScreen extends StatelessWidget {
  const IntroVideoManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context);
    final language = context.watch<LanguageProvider>();
    final user = context.watch<AuthProvider>().currentUser;
    final isAdmin = user?.role == UserRole.admin;

    return Directionality(
      textDirection: language.textDirection,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(title: Text(loc.translate('introVideoManagement'))),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isAdmin
                              ? Icons.video_library_outlined
                              : Icons.lock_outline_rounded,
                          size: 52,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isAdmin
                              ? loc.translate('introVideoManagement')
                              : loc.translate('introVideoAdminOnly'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          isAdmin
                              ? SupabaseConfig.isConfigured
                                    ? loc.translate(
                                        'introVideoManagementNeedsMedia',
                                      )
                                    : loc.translate(
                                        'introVideoBackendUnavailable',
                                      )
                              : loc.translate('introVideoAdminOnly'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 20),
                        OutlinedButton.icon(
                          onPressed: null,
                          icon: const Icon(Icons.upload_file_rounded),
                          label: Text(
                            loc.translate('introVideoUploadUnavailable'),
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
      ),
    );
  }
}
