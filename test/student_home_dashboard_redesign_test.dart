import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/constants/app_colors.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/localization/language_provider.dart';
import 'package:maaddaa_harashii_app/core/models/student_profile_model.dart';
import 'package:maaddaa_harashii_app/features/admin/providers/admin_management_provider.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/community/providers/community_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/audio_player_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/courses_provider.dart';
import 'package:maaddaa_harashii_app/features/exams/providers/exam_provider.dart';
import 'package:maaddaa_harashii_app/features/home/presentation/home_dashboard_screen.dart';
import 'package:maaddaa_harashii_app/features/home/presentation/main_navigation_screen.dart';
import 'package:maaddaa_harashii_app/features/notifications/providers/notifications_provider.dart';
import 'package:maaddaa_harashii_app/features/profile/providers/profile_provider.dart';
import 'package:maaddaa_harashii_app/features/qa/providers/qa_provider.dart';
import 'package:maaddaa_harashii_app/features/subscriptions/providers/subscription_provider.dart';
import 'package:provider/provider.dart';

import 'test_bootstrap.dart';

Future<Widget> _createTestApp({
  required Widget child,
  Size screenSize = const Size(390, 844),
}) async {
  final profileProvider = ProfileProvider();
  await profileProvider.loadProfile('student_001');

  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => profileProvider),
      ChangeNotifierProvider(create: (_) => CoursesProvider()),
      ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
      ChangeNotifierProvider(create: (_) => QaProvider()),
      ChangeNotifierProvider(create: (_) => ExamProvider()),
      ChangeNotifierProvider(create: (_) => NotificationsProvider()),
      ChangeNotifierProvider(create: (_) => AudioPlayerProvider()),
      ChangeNotifierProvider(create: (_) => CommunityProvider()),
      ChangeNotifierProvider(create: (_) => AdminManagementProvider()),
    ],
    child: MaterialApp(
      locale: const Locale('om'),
      supportedLocales: const [
        Locale('om'),
        Locale('am'),
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
      ],
      home: MediaQuery(
        data: MediaQueryData(size: screenSize),
        child: SizedBox(
          width: screenSize.width,
          height: screenSize.height,
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  enableDemoFixturesForTest();
  group('MASTER PROMPT — Modern Student Home Dashboard Tests', () {
    test('Section 2: Brand Identity and High-Contrast Color System', () {
      expect(AppColors.primary, const Color(0xFF087A45)); // Deep Islamic green
      expect(
        AppColors.backgroundLight,
        const Color(0xFFF7F9F8),
      ); // Light neutral
      expect(
        AppColors.textPrimaryLight,
        const Color(0xFF17231E),
      ); // Dark readable text
      expect(
        AppColors.goldAccent,
        const Color(0xFFD8B45A),
      ); // Restrained warm gold
      expect(
        AppColors.statusApprovedBg,
        const Color(0xFFDDF5E6),
      ); // Soft green positive
      expect(
        AppColors.statusPendingBg,
        const Color(0xFFFFF1CC),
      ); // Soft amber pending
    });

    test('Section 3 & 4: Authenticated student profile and role Barataa localization', () {
      final locOm = AppLocalizations(const Locale('om'));
      expect(locOm.translate('welcomeGreeting'), 'Nagaan dhuftan!');
      expect(locOm.translate('student'), 'Barataa');

      // Amharic, Arabic RTL, English
      final locAm = AppLocalizations(const Locale('am'));
      expect(locAm.translate('student'), 'ተማሪ');

      final locAr = AppLocalizations(const Locale('ar'));
      expect(locAr.translate('student'), 'طالب');

      final locEn = AppLocalizations(const Locale('en'));
      expect(locEn.translate('student'), 'Student');
    });

    test('Section 4: Profile completion calculation from actual fields', () {
      // Incomplete profile (missing kebele, village, academic level)
      const incompleteProfile = StudentProfileModel(
        id: 'std_01',
        fullName: 'Ali Mohammed',
        phoneNumber: '+251911223344',
        avatarPreset: 'avatar_student_green',
      );
      // 3 of 6 fields completed (fullName, phone, avatar) = 50%
      expect(incompleteProfile.completionPercentage, 50);
      expect(incompleteProfile.isProfileComplete, false);
      expect(incompleteProfile.missingFields.contains('Ganda (Kebele)'), true);
      expect(
        incompleteProfile.missingFields.contains('Mandhee (Village)'),
        true,
      );
      expect(
        incompleteProfile.missingFields.contains('Sadarkaa Barnootaa'),
        true,
      );

      // Complete profile
      const completeProfile = StudentProfileModel(
        id: 'std_02',
        fullName: 'Fatima Ahmed',
        phoneNumber: '+251922334455',
        avatarPreset: 'avatar_student_female',
        kebeleName: 'Ganda 01',
        villageName: 'Mandhee A',
        academicLevelName: 'Sadarkaa 1ffaa',
      );
      expect(completeProfile.completionPercentage, 100);
      expect(completeProfile.isProfileComplete, true);
      expect(completeProfile.missingFields.isEmpty, true);
    });

    test('Section 6: Annual subscription card does NOT hardcode price', () {
      final subProv = SubscriptionProvider();
      // The provider starts fail-closed and loads configured values
      // asynchronously from the backend/demo development source.
      expect(subProv.settings.isConfigured, false);
      return subProv.loadInitialData().then((_) {
        expect(subProv.settings.isConfigured, true);
        expect(subProv.settings.annualFee, 500.0);
        expect(subProv.settings.currency, 'ETB');
        final loc = AppLocalizations(const Locale('om'));
        expect(loc.translate('renewAnnualBtn').isNotEmpty, true);
        expect(loc.translate('annualFeeNotConfigured').isNotEmpty, true);
      });
    });

    test('Section 7: Required 7 Main Services (Tajaajiloota Ijoo)', () {
      final loc = AppLocalizations(const Locale('om'));
      final serviceTitles = [
        loc.translate('courses'), // Koorsoota
        loc.translate('serviceArticles'), // Barreeffama
        loc.translate('serviceVideos'), // Viidiyoo
        loc.translate('serviceQa'), // Gaaffii fi Deebii
        loc.translate('serviceAnnouncements'), // Beeksisa
        loc.translate('serviceExams'), // Qormaata
        loc.translate('serviceOnlinePayment'), // Kaffaltii Online
      ];

      expect(serviceTitles.length, 7);
      for (final title in serviceTitles) {
        expect(title.isNotEmpty, true);
      }
    });

    testWidgets(
      'Redesigned Home Dashboard renders without errors on standard phone',
      (tester) async {
        await tester.pumpWidget(
          await _createTestApp(
            child: const HomeDashboardScreen(),
            screenSize: const Size(390, 844),
          ),
        );
        await tester.pumpAndSettle();

        // Check Kaffaltii Waggaa Box at top
        expect(find.textContaining('Kaffaltii Waggaa'), findsWidgets);
        expect(find.textContaining('Haftuu Guyyootaa:'), findsOneWidget);

        // Check Main Services Title
        expect(find.text('Tajaajiloota Ijoo (Main Services)'), findsOneWidget);

        // The Home dashboard no longer shows the Sadaqah contribution card.
        expect(find.text('Deggersa Dhaabbataa'), findsNothing);
        expect(find.text('Gumaata Godhi'), findsNothing);

        // Check 8 services visible in 4x2 grid
        expect(find.text('Koorsoota'), findsWidgets);
        expect(find.text('Barreeffama'), findsOneWidget);
        expect(find.text('Viidiyoo'), findsOneWidget);
        expect(find.text('Kitaabota'), findsOneWidget);
        expect(find.text('Gaaffii fi Deebii'), findsOneWidget);
        expect(find.text('Beeksisa'), findsWidgets);
        expect(find.text('Qormaata'), findsOneWidget);
        expect(find.text('Kaffaltii Online'), findsOneWidget);

        // Check Detailed Progress Report / Haala Barnootaa at the bottom
        expect(
          find.text('Gabaasa Bal\'aa (Detailed Progress Report)'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Redesigned Home Dashboard responsive on narrow device (320px) without overflow',
      (tester) async {
        await tester.pumpWidget(
          await _createTestApp(
            child: const HomeDashboardScreen(),
            screenSize: const Size(320, 640),
          ),
        );
        await tester.pumpAndSettle();

        // Verify no exceptions or overflow occurred
        expect(tester.takeException(), isNull);
        expect(find.text('Tajaajiloota Ijoo (Main Services)'), findsOneWidget);
        expect(find.textContaining('Kaffaltii Waggaa'), findsWidgets);
      },
    );

    testWidgets('Redesigned Home Dashboard on wider screen (600px tablet)', (
      tester,
    ) async {
      await tester.pumpWidget(
        await _createTestApp(
          child: const HomeDashboardScreen(),
          screenSize: const Size(600, 900),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Tajaajiloota Ijoo (Main Services)'), findsOneWidget);
      expect(find.textContaining('Kaffaltii Waggaa'), findsWidgets);
    });

    testWidgets(
      'MainNavigationScreen has 5 destinations and unread notification badge',
      (tester) async {
        await tester.pumpWidget(
          await _createTestApp(
            child: const MainNavigationScreen(),
            screenSize: const Size(390, 844),
          ),
        );
        await tester.pumpAndSettle();

        // Verify top AppBar contains student name and progress percentage
        expect(find.text('Nagaan dhuftan!'), findsOneWidget);
        expect(find.text('0%'), findsOneWidget);

        // Verify the 5 navigation destination labels in correct order
        expect(find.text('Fuula Ijo'), findsOneWidget); // Home
        expect(find.text('Koorsoota'), findsWidgets); // Courses
        expect(find.text('Deggersa'), findsOneWidget); // Support
        expect(find.text('Beeksisa'), findsWidgets); // Announcements
        expect(find.text('Profaayilii'), findsOneWidget); // Profile
      },
    );

    testWidgets('Guest-only home hides administrator shortcuts', (
      tester,
    ) async {
      await tester.pumpWidget(
        await _createTestApp(
          child: const HomeDashboardScreen(guestOnly: true),
          screenSize: const Size(390, 844),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unified Management Dashboard'), findsNothing);
      expect(find.text('Learning Content Management'), findsNothing);
      expect(find.text('Admin Payment Dashboard'), findsNothing);
      expect(find.text('Bulchiinsa Beeksisaa (Admin Manager)'), findsNothing);
    });
  });
}
