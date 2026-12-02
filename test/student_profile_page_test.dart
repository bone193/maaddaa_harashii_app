import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/constants/preset_avatars.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/localization/language_provider.dart';
import 'package:maaddaa_harashii_app/core/models/notification_preferences_model.dart';
import 'package:maaddaa_harashii_app/core/models/profile_change_request_model.dart';
import 'package:maaddaa_harashii_app/core/models/student_profile_model.dart';
import 'package:maaddaa_harashii_app/features/admin/providers/admin_management_provider.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/community/providers/community_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/audio_player_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/courses_provider.dart';
import 'package:maaddaa_harashii_app/features/exams/providers/exam_provider.dart';
import 'package:maaddaa_harashii_app/features/profile/presentation/dialogs/change_password_dialog.dart';
import 'package:maaddaa_harashii_app/features/profile/presentation/dialogs/edit_profile_dialog.dart';
import 'package:maaddaa_harashii_app/features/profile/presentation/dialogs/notification_preferences_dialog.dart';
import 'package:maaddaa_harashii_app/features/profile/presentation/profile_screen.dart';
import 'package:maaddaa_harashii_app/features/profile/providers/profile_provider.dart';
import 'package:maaddaa_harashii_app/features/profile/services/profile_service.dart';
import 'package:maaddaa_harashii_app/features/subscriptions/providers/subscription_provider.dart';
import 'package:provider/provider.dart';

import 'test_bootstrap.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  enableDemoFixturesForTest();

  group('STUDENT PROFILE - MODEL & ID GENERATION TESTS', () {
    test(
      'StudentProfileModel generates student ID matching MH-YYYY-NNNN format',
      () {
        final id1 = StudentProfileModel.generateStudentId(2026, 1);
        expect(id1, 'MH-2026-0001');

        final id42 = StudentProfileModel.generateStudentId(2026, 42);
        expect(id42, 'MH-2026-0042');

        final id1234 = StudentProfileModel.generateStudentId(2026, 1234);
        expect(id1234, 'MH-2026-1234');
      },
    );

    test('StudentProfileModel serializes and deserializes cleanly with all profile attributes', () {
      final prefs = NotificationPreferencesModel(
        learningMaterials: true,
        qaReplies: true,
        examAnnouncements: false,
        meetingAnnouncements: true,
        paymentNotifications: true,
        generalAnnouncements: true,
      );

      final profile = StudentProfileModel(
        id: 'std-99',
        fullName: 'Alii Mohammed Tuula',
        phoneNumber: '+251911445566',
        studentIdNumber: 'MH-2026-0099',
        accountStatus: 'Active',
        avatarPreset: 'avatar_student_emerald',
        profilePhotoUrl: 'https://example.com/photos/ali.jpg',
        kebeleName: 'Ganda 01 (Tuula Magaalaa)',
        villageName: 'Mandhee C',
        academicLevelName: 'Sadarkaa 1ffaa - Bu\'uura',
        preferredLanguage: 'om',
        notificationPreferences: prefs,
      );

      final json = profile.toJson();
      expect(json['full_name'], 'Alii Mohammed Tuula');
      expect(json['student_id_number'], 'MH-2026-0099');
      expect(json['account_status'], 'Active');
      expect(json['avatar_preset'], 'avatar_student_emerald');
      expect(json['profile_photo_url'], 'https://example.com/photos/ali.jpg');

      final fromJson = StudentProfileModel.fromJson(json);
      expect(fromJson.id, 'std-99');
      expect(fromJson.fullName, 'Alii Mohammed Tuula');
      expect(fromJson.studentIdNumber, 'MH-2026-0099');
      expect(fromJson.accountStatus, 'Active');
      expect(fromJson.avatarPreset, 'avatar_student_emerald');
      expect(fromJson.notificationPreferences.examAnnouncements, false);
      expect(fromJson.notificationPreferences.meetingAnnouncements, true);
    });

    test(
      'NotificationPreferencesModel toggles and copyWith work as expected',
      () {
        final initial = NotificationPreferencesModel();
        expect(initial.learningMaterials, true);
        expect(initial.qaReplies, true);
        expect(initial.examAnnouncements, true);
        expect(initial.meetingAnnouncements, true);
        expect(initial.paymentNotifications, true);
        expect(initial.generalAnnouncements, true);

        final updated = initial.copyWith(
          learningMaterials: false,
          paymentNotifications: false,
        );
        expect(updated.learningMaterials, false);
        expect(updated.paymentNotifications, false);
        expect(updated.qaReplies, true); // unmutated
      },
    );

    test('ProfileChangeRequestModel tracks status and reason properly', () {
      final req = ProfileChangeRequestModel(
        id: 'cr-101',
        studentId: 'std-99',
        studentName: 'Alii Mohammed',
        requestType: ChangeRequestType.kebeleVillage,
        oldKebeleName: 'Ganda 01',
        newKebeleName: 'Ganda 02',
        oldVillageName: 'Mandhee A',
        newVillageName: 'Mandhee D',
        reason: 'Maatiin koo gara ganda 02tti godaananiiru.',
        status: ChangeRequestStatus.pending,
        createdAt: DateTime.now(),
      );

      final json = req.toJson();
      expect(json['status'], 'pending');
      expect(json['request_type'], 'kebeleVillage');
      expect(json['reason'], 'Maatiin koo gara ganda 02tti godaananiiru.');

      final fromJson = ProfileChangeRequestModel.fromJson(json);
      expect(fromJson.status, ChangeRequestStatus.pending);
      expect(fromJson.newVillageName, 'Mandhee D');
    });

    test('PresetAvatars catalog contains 6 Islamic educational avatars with fallback', () {
      expect(PresetAvatars.all.length, 6);

      final green = PresetAvatars.getById('avatar_student_green');
      expect(green.id, 'avatar_student_green');
      expect(green.label, contains('Green'));

      // Unknown ID falls back safely to default green avatar
      final fallback = PresetAvatars.getById('non_existent_avatar');
      expect(fallback.id, 'avatar_student_green');
    });
  });

  group('STUDENT PROFILE - SERVICE & PROVIDER TESTS', () {
    test('ProfileService loads profile and records change requests', () async {
      final service = ProfileService();
      final profile = await service.getStudentProfile('test-std-1');
      expect(profile, isNotNull);
      expect(profile!.studentIdNumber.startsWith('MH-'), true);

      final requests = await service.getStudentChangeRequests('test-std-1');
      expect(requests.isNotEmpty, true);

      // Submit new change request
      final newReq = ProfileChangeRequestModel(
        id: 'cr-test-new',
        studentId: 'test-std-1',
        studentName: 'Barataa Test',
        requestType: ChangeRequestType.kebeleVillage,
        oldKebeleName: 'Ganda 01',
        newKebeleName: 'Ganda 03',
        oldVillageName: 'Mandhee 1',
        newVillageName: 'Mandhee 5',
        reason: 'Iddoo jireenyaa jijjiirree jirra.',
        status: ChangeRequestStatus.pending,
        createdAt: DateTime.now(),
      );
      final submitSuccess = await service.submitChangeRequest(newReq);
      expect(submitSuccess, true);

      final updatedRequests = await service.getStudentChangeRequests(
        'test-std-1',
      );
      expect(updatedRequests.length, requests.length + 1);
    });

    test(
      'ProfileProvider manages live state and updates preferences',
      () async {
        final provider = ProfileProvider();
        await provider.loadProfile('test-std-2');

        expect(provider.profile, isNotNull);
        expect(provider.profile!.accountStatus, 'Active');

        // Update avatar
        final avatarSuccess = await provider.selectAvatar(
          'avatar_student_gold',
        );
        expect(avatarSuccess, true);
        expect(provider.profile?.avatarPreset, 'avatar_student_gold');

        // Update notification preferences
        final updatedPrefs = NotificationPreferencesModel(
          learningMaterials: true,
          qaReplies: false,
          examAnnouncements: true,
          meetingAnnouncements: false,
          paymentNotifications: true,
          generalAnnouncements: true,
        );
        final prefSuccess = await provider.updatePreferences(updatedPrefs);
        expect(prefSuccess, true);
        expect(provider.profile!.notificationPreferences.qaReplies, false);
        expect(
          provider.profile!.notificationPreferences.meetingAnnouncements,
          false,
        );
      },
    );

    test('ProfileProvider validates password change requirements', () async {
      final provider = ProfileProvider();
      await provider.loadProfile('test-std-3');

      // Too short password
      final tooShort = await provider.changePassword(
        currentPassword: 'password123',
        newPassword: '123',
        confirmPassword: '123',
      );
      expect(tooShort, false);

      // Mismatched passwords
      final mismatched = await provider.changePassword(
        currentPassword: 'password123',
        newPassword: 'securePassword2026',
        confirmPassword: 'wrongPassword2026',
      );
      expect(mismatched, false);

      // A valid password still requires the authenticated backend; local
      // validation must not pretend that the password was changed.
      final valid = await provider.changePassword(
        currentPassword: 'password123',
        newPassword: 'securePassword2026',
        confirmPassword: 'securePassword2026',
      );
      expect(valid, false);
    });
  });

  group('STUDENT PROFILE - WIDGET INTEGRATION TESTS', () {
    Widget createTestApp({required Widget child}) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
          ChangeNotifierProvider(create: (_) => CoursesProvider()),
          ChangeNotifierProvider(create: (_) => ExamProvider()),
          ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
          ChangeNotifierProvider(create: (_) => AudioPlayerProvider()),
          ChangeNotifierProvider(create: (_) => CommunityProvider()),
          ChangeNotifierProvider(create: (_) => AdminManagementProvider()),
        ],
        child: MaterialApp(
          locale: const Locale('om'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            FallbackMaterialLocalizationsDelegate(),
            FallbackCupertinoLocalizationsDelegate(),
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      );
    }

    testWidgets(
      'ProfileScreen renders identity header, student ID, and account status',
      (tester) async {
        await tester.pumpWidget(createTestApp(child: const ProfileScreen()));
        await tester.pumpAndSettle();

        // Verify Student ID Number widget exists
        expect(find.textContaining('MH-2026'), findsWidgets);

        // Verify Personal Info card
        expect(find.textContaining('Odeeffannoo Dhuunfaa'), findsOneWidget);

        // Verify Academic Records card
        expect(find.textContaining('Odeeffannoo Barnootaa'), findsOneWidget);

        // Verify Subscription card
        expect(find.textContaining('Miseensummaa'), findsWidgets);

        // Switch to Settings tab
        await tester.tap(find.textContaining('Qindaa\'ina Herregaa').first);
        await tester.pumpAndSettle();

        // Verify Settings options
        expect(
          find.textContaining('Suuraa fi Mallattoo Profaayilii'),
          findsOneWidget,
        );
        expect(find.textContaining('Jecha Icchiitii Jijjiiri'), findsOneWidget);
        expect(find.textContaining('Afaan Appii'), findsOneWidget);
        expect(find.textContaining('Qindaa\'ina Beeksisaa'), findsOneWidget);

        // Verify Logout button
        expect(find.textContaining('Herrega Keessaa Ba\'i'), findsOneWidget);
      },
    );

    testWidgets(
      'ChangePasswordDialog validates matching passwords and shows form',
      (tester) async {
        await tester.pumpWidget(
          createTestApp(
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ChangePasswordDialog.show(context),
                child: const Text('Open Password Dialog'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Password Dialog'));
        await tester.pumpAndSettle();

        expect(find.text('Jecha Icchiitii Jijjiiri'), findsOneWidget);
        expect(
          find.byType(TextField),
          findsNWidgets(3),
        ); // Current, New, Confirm
        expect(find.text('Jecha Icchiitii Haaromsi'), findsOneWidget);
      },
    );

    testWidgets(
      'NotificationPreferencesDialog presents all 6 interactive switches',
      (tester) async {
        await tester.pumpWidget(
          createTestApp(
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => NotificationPreferencesDialog.show(context),
                child: const Text('Open Preferences'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Preferences'));
        await tester.pumpAndSettle();

        expect(find.text('Qindaa\'ina Beeksisaa'), findsOneWidget);
        // Verify all 6 Switch widgets are present
        expect(find.byType(Switch), findsNWidgets(6));
        expect(find.text('Filannoo Olkaa\'i'), findsOneWidget);
      },
    );

    testWidgets('EditProfileDialog allows picking preset Islamic avatars', (
      tester,
    ) async {
      final sampleProfile = StudentProfileModel(
        id: 'std-test',
        fullName: 'Ahmad Tuula',
        phoneNumber: '+251911000000',
        studentIdNumber: 'MH-2026-0001',
        avatarPreset: 'avatar_student_green',
      );

      await tester.pumpWidget(
        createTestApp(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => EditProfileDialog.show(context, sampleProfile),
              child: const Text('Open Edit Profile'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Edit Profile'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Preset Avatars'), findsOneWidget);
      expect(find.textContaining('Suuraa Fe\'i'), findsOneWidget);
    });
  });
}
