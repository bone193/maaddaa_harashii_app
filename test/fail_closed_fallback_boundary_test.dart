import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/config/supabase_config.dart';
import 'package:maaddaa_harashii_app/features/auth/services/location_service.dart';
import 'package:maaddaa_harashii_app/features/community/services/audit_log_service.dart';
import 'package:maaddaa_harashii_app/features/community/services/community_service.dart';
import 'package:maaddaa_harashii_app/features/community/services/moderation_service.dart';
import 'package:maaddaa_harashii_app/features/courses/services/academic_service.dart';
import 'package:maaddaa_harashii_app/features/exams/services/exam_service.dart';
import 'package:maaddaa_harashii_app/features/notifications/services/announcements_service.dart';
import 'package:maaddaa_harashii_app/features/notifications/services/notifications_service.dart';
import 'package:maaddaa_harashii_app/core/models/notification_model.dart';
import 'package:maaddaa_harashii_app/features/profile/services/profile_service.dart';
import 'package:maaddaa_harashii_app/features/subscriptions/services/subscription_service.dart';
import 'test_bootstrap.dart';

void main() {
  setUp(() => SupabaseConfig.setDemoDataForTesting(false));
  tearDown(() => SupabaseConfig.setDemoDataForTesting(false));

  test('unconfigured backend does not return demo registration data', () async {
    final location = LocationService();

    expect(SupabaseConfig.demoDataEnabled, isFalse);
    expect(await location.getActiveKebeles(), isEmpty);
    expect(await location.getActiveAcademicLevels(), isEmpty);
    expect(await location.getActiveAcademicYears(), isEmpty);
  });

  test('unconfigured backend denies secure lesson content', () async {
    final result = await AcademicService().getSecureLessonContent(
      lessonId: 'lesson-1',
      metadata: testLessonMetadata('lesson-1'),
      isStudentSubscribed: true,
      isAdminOrTeacher: true,
    );

    expect(result.isSuccess, isFalse);
    expect(result.isLocked, isTrue);
    expect(result.lesson, isNull);
  });

  test('unconfigured backend never fabricates subscription approval', () async {
    final service = SubscriptionService();

    expect((await service.fetchSubscriptionSettings()).isConfigured, isFalse);
    expect(await service.fetchStudentSubscription('student-1'), isNull);
    expect(
      await service.submitPayment(
        studentId: 'student-1',
        studentName: 'Student',
        studentPhone: '+251900000000',
        paymentMethodId: 'method-1',
        paymentMethodName: 'Test method',
        amount: 500,
        currency: 'ETB',
        transactionReference: 'TEST-1',
        paymentDate: DateTime(2026, 11, 16),
      ),
      isFalse,
    );
  });

  test('unconfigured backend does not expose demo exam content', () async {
    final service = ExamService();

    expect(await service.getExams(), isEmpty);
    expect(await service.getQuestionBank(), isEmpty);
    expect(await service.getStudentAttempts('student-1'), isEmpty);
    expect(await service.getPendingGradingAttempts(), isEmpty);
  });

  test('unconfigured backend does not expose a demo profile', () async {
    final service = ProfileService();

    expect(await service.getStudentProfile('student-1'), isNull);
    expect(
      await service.changePassword(
        currentPassword: 'old-password',
        newPassword: 'new-password',
      ),
      isFalse,
    );
  });

  test(
    'unconfigured backend does not expose demo community security records',
    () async {
      expect(CommunityService().allPosts, isEmpty);
      expect(ModerationService().reports, isEmpty);
      expect(AuditLogService().logs, isEmpty);
    },
  );

  test('unconfigured backend does not fabricate notifications', () async {
    final service = NotificationsService();

    expect(await service.getNotifications(userId: 'student-1'), isEmpty);
    expect(await service.getUnreadCount('student-1'), 0);
    expect(
      await service.createNotification(
        recipientUserId: 'student-1',
        title: 'Test',
        message: 'Test',
        category: NotificationCategory.general,
      ),
      isFalse,
    );
  });

  test('unconfigured backend does not fabricate announcements', () async {
    final service = AnnouncementsService();

    expect(await service.getStudentAnnouncements(), isEmpty);
    expect(
      await service.createAnnouncement(
        title: 'Test',
        message: 'Test',
        adminUserId: 'admin-1',
      ),
      isNull,
    );
  });
}
