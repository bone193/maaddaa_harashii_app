import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/localization/language_provider.dart';
import 'package:maaddaa_harashii_app/core/theme/app_theme.dart';
import 'package:maaddaa_harashii_app/features/auth/presentation/language_selection_screen.dart';
import 'package:maaddaa_harashii_app/features/auth/presentation/welcome_gateway_screen.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/intro_video/presentation/intro_video_management_screen.dart';
import 'package:maaddaa_harashii_app/features/intro_video/presentation/intro_video_placeholder_card.dart';
import 'package:maaddaa_harashii_app/features/intro_video/services/intro_video_preference_store.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('intro video preference defaults to enabled and persists', () async {
    expect(await IntroVideoPreferenceStore.isEnabled(), isTrue);

    await IntroVideoPreferenceStore.setEnabled(false);

    expect(await IntroVideoPreferenceStore.isEnabled(), isFalse);
    await IntroVideoPreferenceStore.setEnabled(true);
    expect(await IntroVideoPreferenceStore.isEnabled(), isTrue);
  });

  testWidgets('language selection opens the existing login/register gateway', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_testApp(const LanguageSelectionScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeGatewayScreen), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(find.byType(OutlinedButton), findsOneWidget);
  });

  testWidgets('gateway keeps auth actions visible on a short phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetPadding);

    await tester.pumpWidget(_testApp(const WelcomeGatewayScreen()));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(IntroVideoPlaceholderCard), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(tester.takeException(), isNull);

    final size = tester.view.physicalSize;
    expect(
      tester.getRect(find.byType(ElevatedButton)).bottom,
      lessThan(size.height - 24),
    );
    expect(
      tester.getRect(find.byType(OutlinedButton)).bottom,
      lessThan(size.height - 24),
    );
  });

  testWidgets('gateway toggle hides placeholder and persists preference', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_testApp(const WelcomeGatewayScreen()));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(
      find.text(
        AppLocalizations(const Locale('om'))
            .translate('introVideoDontShowAgain'),
      ),
    );
    await tester.pump();

    expect(
      find.text(
        AppLocalizations(const Locale('om'))
            .translate('introVideoHiddenDescription'),
      ),
      findsOneWidget,
    );
    expect(await IntroVideoPreferenceStore.isEnabled(), isFalse);
  });

  testWidgets('non-admin users cannot access video management', (tester) async {
    await tester.pumpWidget(_testApp(const IntroVideoManagementScreen()));
    await tester.pumpAndSettle();

    final adminOnly = AppLocalizations(const Locale('om'))
        .translate('introVideoAdminOnly');
    expect(find.text(adminOnly), findsNWidgets(2));
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );
  });
}

Widget _testApp(Widget home) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
    ],
    child: Builder(
      builder: (context) {
        final language = context.watch<LanguageProvider>();
        return MaterialApp(
          locale: language.currentLocale,
          theme: AppTheme.lightTheme,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            FallbackMaterialLocalizationsDelegate(),
            FallbackCupertinoLocalizationsDelegate(),
          ],
          home: home,
        );
      },
    ),
  );
}
