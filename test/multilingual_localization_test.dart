import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/localization/language_provider.dart';
import 'package:maaddaa_harashii_app/core/models/course_model.dart';
import 'package:maaddaa_harashii_app/core/models/lesson_model.dart';
import 'package:maaddaa_harashii_app/core/models/exam_model.dart';
import 'package:maaddaa_harashii_app/core/models/announcement_model.dart';
import 'package:maaddaa_harashii_app/core/widgets/content_unavailable_banner.dart';
import 'package:maaddaa_harashii_app/features/home/presentation/home_dashboard_screen.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/courses_provider.dart';
import 'package:maaddaa_harashii_app/features/profile/providers/profile_provider.dart';
import 'package:maaddaa_harashii_app/features/subscriptions/providers/subscription_provider.dart';
import 'package:maaddaa_harashii_app/features/notifications/providers/notifications_provider.dart';
import 'package:maaddaa_harashii_app/features/exams/providers/exam_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'language_code': 'om'});
  });

  group('TASK: COMPLETE APPLICATION-WIDE MULTILINGUAL LOCALIZATION TESTS', () {
    test('1. Four official languages are supported', () {
      final supportedCodes =
          AppLocalizations.supportedLocales.map((l) => l.languageCode).toList();

      expect(supportedCodes, contains('om')); // Afaan Oromoo (Default)
      expect(supportedCodes, contains('am')); // Amharic
      expect(supportedCodes, contains('ar')); // Arabic (RTL)
      expect(supportedCodes, contains('en')); // English
      expect(supportedCodes.length, equals(4));
    });

    test('2. Key dictionary completeness across all 4 languages', () {
      final requiredKeys = [
        'appName',
        'appSubTitle',
        'welcomeGreeting',
        'home',
        'courses',
        'support',
        'announcements',
        'profile',
        'qa',
        'exams',
        'language',
        'selectLanguage',
        'chooseLanguage',
        'continueBtn',
        'student',
        'contentUnavailableTitle',
        'contentUnavailableMsg',
        'viewOriginalContent',
        'mainServicesTitle',
        'serviceCourses',
        'serviceArticles',
        'serviceVideos',
        'serviceBooks',
        'serviceQa',
        'serviceAnnouncements',
        'serviceExams',
        'serviceOnlinePayment',
        'statusActive',
        'statusPending',
        'statusRejectedPill',
        'statusExpiredPill',
        'statusNotPaidPill',
        'daysRemaining',
        'annualFeeSub',
        'renewAnnualBtn',
        'payAnnualBtn',
        'prophetHadithLabel',
        'supportHadithQuote',
        'progressReportTitle',
        'progressReportSubtitle',
        'accountSettings',
        'cancelBtn',
        'logoutConfirmBtn',
        'copy',
        'accountNumber',
        'mockExams',
        'officialExams',
        'examResults',
        'questionBank',
      ];

      for (final code in ['om', 'am', 'ar', 'en']) {
        final loc = AppLocalizations(Locale(code));
        for (final key in requiredKeys) {
          final translated = loc.translate(key);
          expect(
            translated,
            isNot(equals(key)),
            reason: 'Missing translation for key "$key" in locale "$code"',
          );
          expect(
            translated.trim(),
            isNotEmpty,
            reason: 'Empty translation for key "$key" in locale "$code"',
          );
        }
      }
    });

    test('3. Arabic RTL Text Directionality', () {
      final arabicProv = LanguageProvider();
      arabicProv.changeLanguage('ar');

      expect(arabicProv.isRtl, isTrue);
      expect(arabicProv.textDirection, equals(TextDirection.rtl));

      final oromoProv = LanguageProvider();
      oromoProv.changeLanguage('om');
      expect(oromoProv.isRtl, isFalse);
      expect(oromoProv.textDirection, equals(TextDirection.ltr));

      final englishProv = LanguageProvider();
      englishProv.changeLanguage('en');
      expect(englishProv.isRtl, isFalse);
      expect(englishProv.textDirection, equals(TextDirection.ltr));

      final amharicProv = LanguageProvider();
      amharicProv.changeLanguage('am');
      expect(amharicProv.isRtl, isFalse);
      expect(amharicProv.textDirection, equals(TextDirection.ltr));
    });

    test('4. Dynamic Content Model Localization & Safe Fallback', () {
      final course = CourseModel(
        id: 'c_test',
        title: 'Bu\'uura Islaamaa',
        instructor: 'Sheekh Dawid',
        description: 'Koorsii bu\'uuraa',
        academicYear: '2026',
        monthIndex: 1,
        category: 'Aqiidaa',
        localizedTitles: {
          'ar': 'أصول العقيدة الإسلامية',
          'en': 'Foundations of Islamic Creed',
        },
      );

      // Afaan Oromoo (default)
      expect(course.hasContentForLanguage('om'), isTrue);
      expect(course.getLocalizedTitle('om'), equals('Bu\'uura Islaamaa'));

      // Arabic available
      expect(course.hasContentForLanguage('ar'), isTrue);
      expect(course.getLocalizedTitle('ar'), equals('أصول العقيدة الإسلامية'));

      // Amharic not yet translated (fallback safe)
      expect(course.hasContentForLanguage('am'), isFalse);
      expect(course.getLocalizedTitle('am'), equals('Bu\'uura Islaamaa'));

      // LessonModel multi-language
      final lesson = LessonModel(
        id: 'l_test',
        courseId: 'c_test',
        title: 'Mata duree 1ffaa',
        description: 'Ibsa darsii',
        duration: '15:00',
        lessonNumber: 1,
        localizedTitles: {
          'en': 'Lesson 1 Title',
        },
      );

      expect(lesson.hasContentForLanguage('om'), isTrue);
      expect(lesson.hasContentForLanguage('en'), isTrue);
      expect(lesson.hasContentForLanguage('ar'), isFalse);
      expect(lesson.getLocalizedTitle('ar'), equals('Mata duree 1ffaa'));

      // ExamQuestionModel Arabic script
      const question = ExamQuestionModel(
        id: 'q_test',
        questionText: 'Hiikni Tawhiidaa maali?',
        questionArabic: 'ما هو معنى التوحيد؟',
        explanation: 'Ibsa...',
      );

      expect(question.hasContentForLanguage('om'), isTrue);
      expect(question.hasContentForLanguage('ar'), isTrue);
      expect(question.getLocalizedText('ar'), equals('ما هو معنى التوحيد؟'));
      expect(question.getLocalizedText('om'), equals('Hiikni Tawhiidaa maali?'));
    });

    testWidgets('5. ContentUnavailableBanner renders correctly with localized notice', (tester) async {
      bool viewOriginalClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            FallbackMaterialLocalizationsDelegate(),
          ],
          home: Scaffold(
            body: ContentUnavailableBanner(
              onViewOriginal: () {
                viewOriginalClicked = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Educational Content'), findsOneWidget);
      expect(
        find.textContaining('Educational content is not yet available in your selected language'),
        findsOneWidget,
      );
      expect(find.text('View Original Content'), findsOneWidget);

      await tester.tap(find.text('View Original Content'));
      expect(viewOriginalClicked, isTrue);
    });

    testWidgets('6. Language switching updates Home Dashboard labels across all 4 locales', (tester) async {
      final authProv = AuthProvider();
      final coursesProv = CoursesProvider();
      final profileProv = ProfileProvider();
      final subProv = SubscriptionProvider();
      final notifProv = NotificationsProvider();
      final examProv = ExamProvider();

      Widget buildAppWithLocale(Locale locale) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: authProv),
            ChangeNotifierProvider.value(value: coursesProv),
            ChangeNotifierProvider.value(value: profileProv),
            ChangeNotifierProvider.value(value: subProv),
            ChangeNotifierProvider.value(value: notifProv),
            ChangeNotifierProvider.value(value: examProv),
          ],
          child: MaterialApp(
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              FallbackMaterialLocalizationsDelegate(),
              FallbackCupertinoLocalizationsDelegate(),
            ],
            home: const HomeDashboardScreen(),
          ),
        );
      }

      // Test 1: Afaan Oromoo (Default)
      await tester.pumpWidget(buildAppWithLocale(const Locale('om')));
      await tester.pumpAndSettle();
      expect(find.text('Tajaajiloota Ijoo (Main Services)'), findsOneWidget);
      expect(find.text('Koorsoota'), findsWidgets);
      expect(find.text('Kitaabota'), findsOneWidget);
      expect(find.text('Qormaata'), findsWidgets);

      // Test 2: English
      await tester.pumpWidget(buildAppWithLocale(const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.text('Main Services'), findsOneWidget);
      expect(find.text('Courses'), findsWidgets);
      expect(find.text('Books'), findsOneWidget);
      expect(find.text('Exams'), findsWidgets);

      // Test 3: Amharic
      await tester.pumpWidget(buildAppWithLocale(const Locale('am')));
      await tester.pumpAndSettle();
      expect(find.text('ዋና አገልግሎቶች'), findsOneWidget);
      expect(find.text('ኮርሶች'), findsWidgets);
      expect(find.text('መጻሕፍት'), findsOneWidget);
      expect(find.text('ፈተናዎች'), findsWidgets);

      // Test 4: Arabic
      await tester.pumpWidget(buildAppWithLocale(const Locale('ar')));
      await tester.pumpAndSettle();
      expect(find.text('الخدمات الرئيسية'), findsOneWidget);
      expect(find.text('المقررات'), findsWidgets);
      expect(find.text('الكتب'), findsOneWidget);
      expect(find.text('الامتحانات'), findsWidgets);
    });
  });
}
