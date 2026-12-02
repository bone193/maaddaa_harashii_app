import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/config/supabase_config.dart';
import 'core/localization/app_localizations.dart';
import 'core/localization/language_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/admin/providers/admin_management_provider.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/community/providers/community_provider.dart';
import 'features/courses/providers/audio_player_provider.dart';
import 'features/courses/providers/courses_provider.dart';
import 'features/exams/providers/exam_provider.dart';
import 'features/notifications/providers/notifications_provider.dart';
import 'features/profile/providers/profile_provider.dart';
import 'features/project_support/providers/client_portal_provider.dart';
import 'features/project_support/providers/project_support_admin_provider.dart';
import 'features/project_support/providers/project_support_provider.dart';
import 'features/qa/providers/qa_provider.dart';
import 'features/splash/splash_screen.dart';
import 'features/subscriptions/providers/subscription_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Safely initialize Supabase backend connection if configured
  await SupabaseConfig.initialize();

  runApp(const MaaddaaHarashiiApp());
}

class MaaddaaHarashiiApp extends StatelessWidget {
  const MaaddaaHarashiiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CoursesProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        ChangeNotifierProvider(create: (_) => QaProvider()),
        ChangeNotifierProvider(create: (_) => ExamProvider()),
        ChangeNotifierProvider(create: (_) => NotificationsProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => AudioPlayerProvider()),
        ChangeNotifierProvider(create: (_) => CommunityProvider()),
        ChangeNotifierProvider(create: (_) => AdminManagementProvider()),
        ChangeNotifierProvider(create: (_) => ProjectSupportProvider()),
        ChangeNotifierProvider(create: (_) => ProjectSupportAdminProvider()),
        ChangeNotifierProvider(create: (_) => ClientPortalProvider()),
      ],
      child: Consumer2<LanguageProvider, ThemeProvider>(
        builder: (context, langProv, themeProv, child) {
          return MaterialApp(
            title: 'MAADDAA HARAASHII SHEEKH ADAM TUULA',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProv.themeMode,
            locale: langProv.currentLocale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              FallbackMaterialLocalizationsDelegate(),
              FallbackCupertinoLocalizationsDelegate(),
            ],
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
