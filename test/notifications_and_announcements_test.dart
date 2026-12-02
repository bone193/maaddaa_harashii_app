import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/models/announcement_model.dart';
import 'package:maaddaa_harashii_app/core/models/notification_model.dart';
import 'package:maaddaa_harashii_app/core/models/notification_preference_model.dart';
import 'package:maaddaa_harashii_app/core/models/user_device_token_model.dart';
import 'package:maaddaa_harashii_app/features/notifications/services/announcements_service.dart';
import 'package:maaddaa_harashii_app/features/notifications/services/notifications_service.dart';

import 'test_bootstrap.dart';

void main() {
  enableDemoFixturesForTest();
  group('Notification Model & Categories Tests', () {
    test('NotificationModel serializes and deserializes properly', () {
      final json = {
        'id': 'n-001',
        'recipient_user_id': 'u-001',
        'title': 'Deebii Gaaffii',
        'message': 'Sheekh Daawud deebii kenneera',
        'category': 'qa_reply',
        'related_entity_type': 'question',
        'related_entity_id': 'q-101',
        'is_read': false,
        'created_at': DateTime(2026, 11, 5, 10, 0).toIso8601String(),
      };

      final model = NotificationModel.fromJson(json);
      expect(model.id, 'n-001');
      expect(model.recipientUserId, 'u-001');
      expect(model.category, NotificationCategory.qaReply);
      expect(model.isRead, false);

      final outJson = model.toJson();
      expect(outJson['category'], 'qa_reply');
      expect(outJson['related_entity_type'], 'question');
    });

    test('NotificationCategory covers all required categories', () {
      expect(
        NotificationCategoryExtension.fromString('qa_reply'),
        NotificationCategory.qaReply,
      );
      expect(
        NotificationCategoryExtension.fromString('learning_material'),
        NotificationCategory.learningMaterial,
      );
      expect(
        NotificationCategoryExtension.fromString('exam_meeting'),
        NotificationCategory.examMeeting,
      );
      expect(
        NotificationCategoryExtension.fromString('payment'),
        NotificationCategory.payment,
      );
      expect(
        NotificationCategoryExtension.fromString('announcement'),
        NotificationCategory.announcement,
      );
      expect(
        NotificationCategoryExtension.fromString('general'),
        NotificationCategory.general,
      );
    });
  });

  group('Notifications Service Logic & Unread Count Tests', () {
    test('Unread count matches unread notifications and decrements when marked read', () async {
      final service = NotificationsService();
      final userId = 'student_001';

      final unreadCountBefore = await service.getUnreadCount(userId);
      expect(unreadCountBefore > 0, true);

      final notifs = await service.getNotifications(userId: userId);
      expect(notifs.isNotEmpty, true);

      // Mark the first unread notification as read
      final unreadItem = notifs.firstWhere((n) => !n.isRead);
      final markSuccess = await service.markAsRead(unreadItem.id);
      expect(markSuccess, true);

      final unreadCountAfter = await service.getUnreadCount(userId);
      expect(unreadCountAfter, unreadCountBefore - 1);
    });

    test(
      'Filter by category returns only notifications of that category',
      () async {
        final service = NotificationsService();
        final userId = 'student_001';

        final qaNotifs = await service.getNotifications(
          userId: userId,
          category: NotificationCategory.qaReply,
        );

        for (final n in qaNotifs) {
          expect(n.category, NotificationCategory.qaReply);
        }

        final paymentNotifs = await service.getNotifications(
          userId: userId,
          category: NotificationCategory.payment,
        );

        for (final n in paymentNotifs) {
          expect(n.category, NotificationCategory.payment);
        }
      },
    );

    test('Mark all as read sets unread count to 0', () async {
      final service = NotificationsService();
      final userId = 'student_001';

      final markAllSuccess = await service.markAllAsRead(userId);
      expect(markAllSuccess, true);

      final count = await service.getUnreadCount(userId);
      expect(count, 0);
    });
  });

  group('Announcements Model & Audience Tests', () {
    test('AnnouncementModel serializes and deserializes properly', () {
      final json = {
        'id': 'anc-001',
        'title': 'Walgahii Barattootaa',
        'message': 'Walgahiin barattootaa bor sa\'a 4:00 ta\'a',
        'created_by': 'admin-01',
        'audience_type': 'academic_level',
        'audience_reference_id': 'lvl-1',
        'status': 'published',
        'created_at': DateTime(2026, 11, 5).toIso8601String(),
      };

      final model = AnnouncementModel.fromJson(json);
      expect(model.id, 'anc-001');
      expect(model.audienceType, AnnouncementAudienceType.academicLevel);
      expect(model.status, AnnouncementStatus.published);
    });

    test('admin overview counts stored announcement statuses only', () {
      AnnouncementModel record(String id, AnnouncementStatus status) =>
          AnnouncementModel(
            id: id,
            title: id,
            message: 'Message',
            createdBy: 'admin-1',
            status: status,
            createdAt: DateTime(2026, 11, 30),
          );

      final counts = AnnouncementRecordCounts.fromRecords([
        record('published-1', AnnouncementStatus.published),
        record('published-2', AnnouncementStatus.published),
        record('draft-1', AnnouncementStatus.draft),
        record('scheduled-1', AnnouncementStatus.scheduled),
        record('archived-1', AnnouncementStatus.archived),
      ]);

      expect(counts.published, 2);
      expect(counts.drafts, 1);
      expect(counts.scheduled, 1);
      expect(counts.archived, 1);
    });

    test('Audience targeting: student only receives announcements matching criteria', () async {
      final service = AnnouncementsService();

      // Student with academicLevelId 'lvl1'
      final studentAnnouncements = await service.getStudentAnnouncements(
        academicLevelId: 'lvl1',
        kebeleId: 'keb1',
      );

      expect(studentAnnouncements.isNotEmpty, true);
      for (final a in studentAnnouncements) {
        final matches =
            a.audienceType == AnnouncementAudienceType.all ||
            (a.audienceType == AnnouncementAudienceType.academicLevel &&
                a.audienceReferenceId == 'lvl1') ||
            (a.audienceType == AnnouncementAudienceType.kebele &&
                a.audienceReferenceId == 'keb1');
        expect(matches, true);
      }
    });
  });

  group('Device Token & Preferences Models Tests', () {
    test('UserDeviceTokenModel serializes correctly', () {
      final token = UserDeviceTokenModel(
        id: 't-1',
        userId: 'u-1',
        deviceToken: 'fcm-sample-token-12345',
        platform: 'android',
        isActive: true,
        createdAt: DateTime(2026, 11, 5),
      );
      final json = token.toJson();
      expect(json['user_id'], 'u-1');
      expect(json['device_token'], 'fcm-sample-token-12345');
      expect(json['platform'], 'android');
      expect(json['is_active'], true);
    });

    test('NotificationPreferenceModel serializes correctly', () {
      final pref = NotificationPreferenceModel(
        id: 'p-1',
        userId: 'u-1',
        category: 'qa_reply',
        isEnabled: true,
      );
      final json = pref.toJson();
      expect(json['user_id'], 'u-1');
      expect(json['category'], 'qa_reply');
      expect(json['is_enabled'], true);
    });
  });

  group('Complete Lifecycle, Targeting, Search & Preferences Tests', () {
    test(
      'Admin announcement CRUD, edit, unpublish, archive, restore, and delete',
      () async {
        final service = AnnouncementsService();
        final created = await service.createAnnouncement(
          title: 'Initial Draft Title',
          message: 'Initial draft message body',
          adminUserId: 'admin-001',
          audienceType: AnnouncementAudienceType.course,
          audienceReferenceId: 'course-fiqh-101',
          status: AnnouncementStatus.draft,
        );
        expect(created, isNotNull);
        expect(created!.status, AnnouncementStatus.draft);

        final updated = await service.updateAnnouncement(
          announcementId: created.id,
          title: 'Updated Title',
          message: 'Updated message body',
          audienceType: AnnouncementAudienceType.course,
          audienceReferenceId: 'course-fiqh-101',
        );
        expect(updated, isNotNull);
        expect(updated!.title, 'Updated Title');

        final published = await service.broadcastAnnouncement(created.id);
        expect(published, true);

        // Enrolled student sees course announcement; non-enrolled does not
        final enrolledList = await service.getStudentAnnouncements(
          courseIds: ['course-fiqh-101'],
        );
        expect(enrolledList.any((a) => a.id == created.id), true);

        final otherList = await service.getStudentAnnouncements(
          courseIds: ['course-other-999'],
        );
        expect(otherList.any((a) => a.id == created.id), false);

        // Read & acknowledge tracking
        await service.markAsRead(
          announcementId: created.id,
          studentId: 'stu-42',
          studentName: 'Ahmad',
        );
        await service.acknowledgeAnnouncement(
          announcementId: created.id,
          studentId: 'stu-42',
          studentName: 'Ahmad',
        );
        expect(service.isAcknowledgedByStudent(created.id, 'stu-42'), true);
        expect(service.getReadRecords(created.id).length, 1);

        // Unpublish -> Archive -> Restore -> Delete
        expect(await service.unpublishAnnouncement(created.id), true);
        final afterUnpublish = await service.getStudentAnnouncements(
          courseIds: ['course-fiqh-101'],
        );
        expect(afterUnpublish.any((a) => a.id == created.id), false);

        expect(await service.archiveAnnouncement(created.id), true);
        expect(await service.reactivateAnnouncement(created.id), true);
        expect(await service.deleteAnnouncement(created.id), true);
      },
    );

    test(
      'Notifications duplicate guard, search query, and preferences round-trip',
      () async {
        final service = NotificationsService();
        const userId = 'student_001';

        final first = await service.createNotification(
          recipientUserId: userId,
          title: 'Unique Lesson Update',
          message: 'Lesson 5 PDF uploaded',
          category: NotificationCategory.learningMaterial,
          relatedEntityType: 'lesson',
          relatedEntityId: 'lesson-unique-5',
        );
        expect(first, true);

        final beforeCount = (await service.getNotifications(
          userId: userId,
          pageSize: 50,
          searchQuery: 'Unique Lesson Update',
        )).length;

        final duplicate = await service.createNotification(
          recipientUserId: userId,
          title: 'Unique Lesson Update',
          message: 'Lesson 5 PDF uploaded',
          category: NotificationCategory.learningMaterial,
          relatedEntityType: 'lesson',
          relatedEntityId: 'lesson-unique-5',
        );
        expect(duplicate, true);

        final afterCount = (await service.getNotifications(
          userId: userId,
          pageSize: 50,
          searchQuery: 'Unique Lesson Update',
        )).length;
        expect(afterCount, beforeCount);

        final saved = await service.savePreferences(userId, {
          'qa_replies': true,
          'learning_materials': false,
          'exams_meetings': true,
          'payments': true,
          'announcements': true,
          'community': false,
        });
        expect(saved, true);

        final loaded = await service.getPreferences(userId);
        expect(loaded['learning_materials'], false);
        expect(loaded['community'], false);
        expect(loaded['payments'], true);
      },
    );
  });
}
