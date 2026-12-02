import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/localization/language_provider.dart';
import 'package:maaddaa_harashii_app/core/theme/app_theme.dart';
import 'package:maaddaa_harashii_app/core/theme/theme_provider.dart';
import 'package:maaddaa_harashii_app/features/admin/providers/admin_management_provider.dart';
import 'package:maaddaa_harashii_app/features/auth/presentation/login_screen.dart';
import 'package:maaddaa_harashii_app/features/auth/presentation/welcome_gateway_screen.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/community/providers/community_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/audio_player_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/courses_provider.dart';
import 'package:maaddaa_harashii_app/features/exams/providers/exam_provider.dart';
import 'package:maaddaa_harashii_app/features/home/presentation/main_navigation_screen.dart';
import 'package:maaddaa_harashii_app/features/notifications/providers/notifications_provider.dart';
import 'package:maaddaa_harashii_app/features/profile/providers/profile_provider.dart';
import 'package:maaddaa_harashii_app/features/project_support/providers/client_portal_provider.dart';
import 'package:maaddaa_harashii_app/features/project_support/providers/project_support_admin_provider.dart';
import 'package:maaddaa_harashii_app/features/project_support/providers/project_support_provider.dart';
import 'package:maaddaa_harashii_app/features/qa/providers/qa_provider.dart';
import 'package:maaddaa_harashii_app/features/subscriptions/providers/subscription_provider.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('WelcomeGatewayScreen translates guestAccess and opens MainNavigationScreen(guestOnly: true) without error', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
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
          ChangeNotifierProvider.value(value: AudioPlayerProvider()),
          ChangeNotifierProvider(create: (_) => CommunityProvider()),
          ChangeNotifierProvider(create: (_) => AdminManagementProvider()),
          ChangeNotifierProvider(create: (_) => ProjectSupportProvider()),
          ChangeNotifierProvider(create: (_) => ProjectSupportAdminProvider()),
          ChangeNotifierProvider(create: (_) => ClientPortalProvider()),
        ],
        child: Consumer2<LanguageProvider, ThemeProvider>(
          builder: (context, langProv, themeProv, _) {
            return MaterialApp(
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
              home: const WelcomeGatewayScreen(),
            );
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Ensure raw key 'guestAccess' is not shown
    expect(find.text('guestAccess'), findsNothing);

    final guestButton = find.byIcon(Icons.explore_outlined);
    expect(guestButton, findsOneWidget);

    await tester.ensureVisible(guestButton);
    await tester.tap(guestButton);
    await tester.pumpAndSettle();

    expect(find.byType(MainNavigationScreen), findsOneWidget);
  });

  testWidgets('From guest view, pressing login button and then top back arrow returns safely without black screen', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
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
          ChangeNotifierProvider.value(value: AudioPlayerProvider()),
          ChangeNotifierProvider(create: (_) => CommunityProvider()),
          ChangeNotifierProvider(create: (_) => AdminManagementProvider()),
          ChangeNotifierProvider(create: (_) => ProjectSupportProvider()),
          ChangeNotifierProvider(create: (_) => ProjectSupportAdminProvider()),
          ChangeNotifierProvider(create: (_) => ClientPortalProvider()),
        ],
        child: Consumer2<LanguageProvider, ThemeProvider>(
          builder: (context, langProv, themeProv, _) {
            return MaterialApp(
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
              home: const WelcomeGatewayScreen(),
            );
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 1. Enter as Guest
    final guestButton = find.byIcon(Icons.explore_outlined);
    await tester.ensureVisible(guestButton);
    await tester.tap(guestButton);
    await tester.pumpAndSettle();
    expect(find.byType(MainNavigationScreen), findsOneWidget);

    // 2. Tap on Profile tab (index 4) which renders AuthRequiredPage
    final profileTab = find.byIcon(Icons.person_outline_rounded);
    expect(profileTab, findsOneWidget);
    await tester.tap(profileTab);
    await tester.pumpAndSettle();

    // 3. Tap Login button on AuthRequiredPage
    final loginBtn = find.widgetWithText(ElevatedButton, 'Seeni');
    expect(loginBtn, findsOneWidget);
    await tester.tap(loginBtn);
    await tester.pumpAndSettle();

    // 4. In AuthRequiredDialog, tap the dialog's Login button
    final dialogLoginBtn = find.widgetWithText(OutlinedButton, 'Seeni');
    expect(dialogLoginBtn, findsOneWidget);
    await tester.tap(dialogLoginBtn);
    await tester.pumpAndSettle();

    // 5. Verify LoginScreen is now visible
    expect(find.byType(LoginScreen), findsOneWidget);

    // 6. Press the back arrow in the AppBar
    final backArrow = find.byIcon(Icons.arrow_back_rounded);
    expect(backArrow, findsOneWidget);
    await tester.tap(backArrow);
    await tester.pumpAndSettle();

    // 7. Verify we are safely back on MainNavigationScreen
    expect(find.byType(MainNavigationScreen), findsOneWidget);
  });
}
