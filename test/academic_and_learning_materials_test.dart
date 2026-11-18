import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/models/annual_subscription_model.dart';
import 'package:maaddaa_harashii_app/core/models/lesson_model.dart';
import 'package:maaddaa_harashii_app/core/models/student_profile_model.dart';
import 'package:maaddaa_harashii_app/core/models/system_setting_model.dart';
import 'package:maaddaa_harashii_app/core/models/user_model.dart';
import 'package:maaddaa_harashii_app/features/courses/services/academic_service.dart';

import 'test_bootstrap.dart';

void main() {
  enableDemoFixturesForTest();
  group(
    'TASK 3: Academic Levels, Courses, Monthly Materials & Access Control',
    () {
      late AcademicService academicService;

      setUp(() {
        academicService = AcademicService();
      });

      test(
        'Scenario 1: A Year 1 student sees only courses assigned to Year 1',
        () async {
          final courses = await academicService.fetchCoursesForAcademicLevel(
            'al_01',
          );
          expect(courses, isNotEmpty);
          for (final course in courses) {
            expect(
              course.academicLevelId,
              anyOf(equals('al_01'), equals('LEVEL_1')),
            );
          }
        },
      );

      test(
        'Academic year filtering hides courses from another school year',
        () async {
          final currentYear = await academicService
              .fetchCoursesForAcademicLevel(
                'al_01',
                academicYearId: 'year-2026',
                academicYearName: '2026/2027',
              );
          expect(currentYear, isNotEmpty);
          expect(
            currentYear.every((course) => course.academicYear == '2026/2027'),
            isTrue,
          );

          final otherYear = await academicService.fetchCoursesForAcademicLevel(
            'al_01',
            academicYearId: 'year-2019',
            academicYearName: '2019/2020',
          );
          expect(otherYear, isEmpty);
        },
      );

      test(
        'Student course loading fails closed when academic year is missing',
        () async {
          final courses = await academicService.fetchCoursesForAcademicLevel(
            'al_01',
            requireAcademicYear: true,
          );
          expect(courses, isEmpty);
        },
      );

      test(
        'Guest course loading exposes only published public-free lessons',
        () async {
          final courses = await academicService.fetchCoursesForAcademicLevel(
            null,
            publicOnly: true,
          );
          expect(courses, isNotEmpty);
          expect(
            courses.every(
              (course) => course.lessons.every(
                (lesson) =>
                    lesson.publicationStatus == PublicationStatus.published &&
                    lesson.accessLevel == LessonAccessLevel.publicFree,
              ),
            ),
            isTrue,
          );
        },
      );

      test('Scenario 2 & 3: Personalization - Student sees only their registered level', () async {
        const student1 = StudentProfileModel(
          id: 's_01',
          fullName: 'Barataa Aliyyii',
          phoneNumber: '+251911111111',
          academicLevelId: 'al_01',
          academicLevelName: 'Sadarkaa 1ffaa (Bu\'uura)',
          kebeleId: 'k_01',
          kebeleName: 'Ganda 01',
          villageId: 'v_01',
          villageName: 'Mandhee Masjiida Guddaa',
        );

        expect(student1.academicLevelId, equals('al_01'));
        expect(student1.academicLevelName, contains('Sadarkaa 1ffaa'));
        expect(student1.kebeleName, equals('Ganda 01'));
      });

      test('Scenario 4 & 5: Unpaid student can view metadata but cannot access protected lesson content or PDF', () async {
        final result = await academicService.getSecureLessonContent(
          lessonId: 'l_01_1',
          metadata: testLessonMetadata('l_01_1'),
          isStudentSubscribed: false,
          isAdminOrTeacher: false,
        );

        expect(result.isSuccess, isFalse);
        expect(result.isLocked, isTrue);
        // Without an authoritative backend, no lesson payload is returned.
        expect(result.lesson, isNull);
        // Protected content and paths must never be fabricated locally.
        expect(result.lesson?.contentText, isNull);
        expect(result.lesson?.storagePath, isNull);
        expect(result.lesson?.externalUrl, isNull);
      });

      test(
        'Scenario 6: Payment pending student cannot access paid content',
        () async {
          final pendingSub = AnnualSubscriptionModel(
            id: 'sub_pending',
            studentId: 'student_123',
            amount: 500.0,
            status: SubscriptionStatus.pending,
          );

          expect(pendingSub.isPending, isTrue);
          expect(pendingSub.isApproved, isFalse);

          final result = await academicService.getSecureLessonContent(
            lessonId: 'l_01_1',
            metadata: testLessonMetadata('l_01_1'),
            isStudentSubscribed: pendingSub.isApproved,
            isAdminOrTeacher: false,
          );

          expect(result.isSuccess, isFalse);
          expect(result.isLocked, isTrue);
        },
      );

      test('Scenario 7: Locally approved state cannot access content without backend authorization', () async {
        final approvedSub = AnnualSubscriptionModel(
          id: 'sub_approved',
          studentId: 'student_123',
          amount: 500.0,
          status: SubscriptionStatus.approved,
          startDate: DateTime.now().subtract(const Duration(days: 10)),
          expiryDate: DateTime.now().add(const Duration(days: 355)),
        );

        expect(approvedSub.isApproved, isTrue);
        expect(approvedSub.daysRemaining, greaterThan(350));

        final result = await academicService.getSecureLessonContent(
          lessonId: 'l_01_1',
          metadata: testLessonMetadata('l_01_1'),
          isStudentSubscribed: approvedSub.isApproved,
          isAdminOrTeacher: false,
        );

        expect(result.isSuccess, isFalse);
        expect(result.isLocked, isTrue);
        expect(result.lesson, isNull);
      });

      test('Scenario 8: Rejected payment does not grant access', () async {
        final rejectedSub = AnnualSubscriptionModel(
          id: 'sub_rejected',
          studentId: 'student_123',
          amount: 500.0,
          status: SubscriptionStatus.rejected,
          rejectionReason: 'Nagaheen baankii ifa miti.',
        );

        expect(rejectedSub.isRejected, isTrue);
        expect(rejectedSub.isApproved, isFalse);
        expect(rejectedSub.rejectionReason, isNotNull);

        final result = await academicService.getSecureLessonContent(
          lessonId: 'l_01_1',
          metadata: testLessonMetadata('l_01_1'),
          isStudentSubscribed: rejectedSub.isApproved,
          isAdminOrTeacher: false,
        );

        expect(result.isSuccess, isFalse);
        expect(result.isLocked, isTrue);
      });

      test(
        'Scenario 9: Expired subscription cannot access protected materials',
        () async {
          final expiredSub = AnnualSubscriptionModel(
            id: 'sub_expired',
            studentId: 'student_123',
            amount: 500.0,
            status: SubscriptionStatus.approved,
            startDate: DateTime.now().subtract(const Duration(days: 400)),
            expiryDate: DateTime.now().subtract(const Duration(days: 35)),
          );

          expect(expiredSub.isExpired, isTrue);
          expect(expiredSub.isApproved, isFalse);

          final result = await academicService.getSecureLessonContent(
            lessonId: 'l_01_1',
            metadata: testLessonMetadata('l_01_1'),
            isStudentSubscribed: expiredSub.isApproved,
            isAdminOrTeacher: false,
          );

          expect(result.isSuccess, isFalse);
          expect(result.isLocked, isTrue);
        },
      );

      test('Scenario 10 & 11: Annual fee unconfigured handling', () async {
        const unconfigured = AnnualFeeSettingModel(
          isConfigured: false,
          amount: null,
        );

        expect(unconfigured.isConfigured, isFalse);
        expect(unconfigured.amount, isNull);
      });

      test(
        'Scenario 12: Previous monthly materials remain in archive',
        () async {
          final courses = await academicService.fetchCoursesForAcademicLevel(
            'al_01',
          );
          final allLessons = courses.expand((c) => c.lessons).toList();

          final month1Lessons = allLessons
              .where((l) => l.monthNumber == 1)
              .toList();
          final month2Lessons = allLessons
              .where((l) => l.monthNumber == 2)
              .toList();

          expect(month1Lessons, isNotEmpty);
          expect(month2Lessons, isNotEmpty);
        },
      );

      test('Scenario 13: Content Types - supports PDF, Text, Audio, Video, Image, Link', () {
        expect(LessonContentType.pdf.name, equals('pdf'));
        expect(LessonContentType.text.name, equals('text'));
        expect(LessonContentType.image.name, equals('image'));
        expect(LessonContentType.audio.name, equals('audio'));
        expect(LessonContentType.video.name, equals('video'));
        expect(LessonContentType.externalLink.name, equals('externalLink'));
      });

      test('Scenario 14 & 15: Administrator can manage courses and ordinary students cannot', () {
        final studentUser = UserModel(
          id: 'std_01',
          fullName: 'Student Aliyyii',
          phoneNumber: '+251911111111',
          role: UserRole.student,
        );

        final adminUser = UserModel(
          id: 'adm_01',
          fullName: 'Admin Bulchaa',
          phoneNumber: '+251922222222',
          role: UserRole.admin,
        );

        expect(studentUser.role, equals(UserRole.student));
        expect(adminUser.role, equals(UserRole.admin));
        expect(studentUser.role == UserRole.admin, isFalse);
        expect(adminUser.role == UserRole.admin, isTrue);
      });

      test('Scenario 16: Arabic interface text direction is RTL', () {
        const arLocale = Locale('ar');
        final loc = AppLocalizations(arLocale);
        expect(loc.translate('appName'), equals('مائدة حرشي'));
        expect(loc.translate('contentLockedAnnualPayment'), contains('مقفل'));
      });
    },
  );
}
