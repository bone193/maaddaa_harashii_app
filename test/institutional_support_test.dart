import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/localization/language_provider.dart';
import 'package:maaddaa_harashii_app/features/home/presentation/deggersa_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildScreen(LanguageProvider language) {
  return ChangeNotifierProvider<LanguageProvider>.value(
    value: language,
    child: MaterialApp(
      locale: language.currentLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
      ],
      home: const DeggersaScreen(),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'institutional support shows no unverified payment details or personal project link',
    (tester) async {
      final language = LanguageProvider();
      await language.changeLanguage('en');
      await tester.pumpWidget(_buildScreen(language));
      await tester.pumpAndSettle();

      expect(find.text('Commercial Bank of Ethiopia (CBE)'), findsOneWidget);
      expect(find.text('Awash Bank'), findsOneWidget);
      expect(find.text('Oromia Bank'), findsOneWidget);
      expect(find.text('Telebirr'), findsOneWidget);
      expect(find.text('E-Birr'), findsOneWidget);
      expect(find.text('1000123456789'), findsNothing);
      expect(find.text('01320987654321'), findsNothing);
      expect(find.text('0911223344'), findsNothing);
      expect(find.textContaining('Project Development Support'), findsNothing);
      expect(find.textContaining('Sheekh Dawid Mohammed Shune'), findsNothing);
    },
  );

  testWidgets(
    'institutional support purposes and preview-only proposal are available',
    (tester) async {
      final language = LanguageProvider();
      await language.changeLanguage('en');
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(_buildScreen(language));
      await tester.pumpAndSettle();

      expect(find.text('General institutional support'), findsOneWidget);
      expect(find.text('Islamic education'), findsOneWidget);
      expect(find.text('Student support'), findsOneWidget);
      final technologyPurpose = find.text('Technology and digital development');
      await tester.ensureVisible(technologyPurpose);
      await tester.tap(technologyPurpose);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'This form is a preview only. Information will not be sent or saved.',
        ),
        findsOneWidget,
      );

      final amountField = find.byType(TextFormField).first;
      await tester.ensureVisible(amountField);
      await tester.enterText(amountField, '0');
      await tester.pumpAndSettle();
      expect(
        find.text('The amount must be greater than zero.'),
        findsOneWidget,
      );

      final proposalButton = find.text('Preview support proposal');
      await tester.ensureVisible(proposalButton);
      await tester.tap(proposalButton);
      await tester.pumpAndSettle();

      expect(find.text('Non-financial support'), findsNWidgets(2));
      expect(
        find.text(
          'Official institutional contact information is not configured.',
        ),
        findsNWidgets(2),
      );
    },
  );

  testWidgets(
    'institutional support strings resolve in all supported locales',
    (tester) async {
      final language = LanguageProvider();

      for (final locale in AppLocalizations.supportedLocales) {
        await language.changeLanguage(locale.languageCode);
        await tester.pumpWidget(_buildScreen(language));
        await tester.pumpAndSettle();

        expect(find.byType(DeggersaScreen), findsOneWidget);
        expect(find.text('institutionalSupportIntro'), findsNothing);
        expect(find.text('noPaymentMethods'), findsNothing);
      }
    },
  );
}
