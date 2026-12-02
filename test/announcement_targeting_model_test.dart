import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/models/announcement_model.dart';
import 'package:maaddaa_harashii_app/features/notifications/services/announcements_service.dart';

void main() {
  group('AnnouncementModel recipient targeting', () {
    test('round-trips demographic and account-status targeting fields', () {
      final announcement = AnnouncementModel(
        id: 'announcement-1',
        title: 'Meeting',
        message: 'Meeting notice',
        createdBy: 'admin-1',
        audienceType: AnnouncementAudienceType.studentGroup,
        audienceGender: 'female',
        audienceAcademicLevelId: 'level-1',
        audienceAcademicYearId: 'year-1',
        audienceKebeleId: 'kebele-1',
        audienceVillageId: 'village-1',
        recipientAccountStatuses: const ['active', 'pending'],
        createdAt: DateTime.utc(2026, 11, 28),
      );

      final restored = AnnouncementModel.fromJson(announcement.toJson());

      expect(restored.audienceType, AnnouncementAudienceType.studentGroup);
      expect(restored.audienceGender, 'female');
      expect(restored.audienceAcademicLevelId, 'level-1');
      expect(restored.audienceAcademicYearId, 'year-1');
      expect(restored.audienceKebeleId, 'kebele-1');
      expect(restored.audienceVillageId, 'village-1');
      expect(restored.recipientAccountStatuses, ['active', 'pending']);
    });

    test('legacy rows retain all historical account statuses', () {
      final restored = AnnouncementModel.fromJson({
        'id': 'legacy-announcement',
        'title': 'Old notice',
        'message': 'Legacy row',
        'created_by': 'admin-1',
        'audience_type': 'all',
        'status': 'published',
        'created_at': DateTime.utc(2026, 11, 1).toIso8601String(),
      });

      expect(restored.recipientAccountStatuses, [
        'active',
        'pending',
        'suspended',
        'deactivated',
      ]);
    });

    test('service rejects an empty recipient-status selection', () async {
      final service = AnnouncementsService();

      await expectLater(
        service.createAnnouncement(
          title: 'Meeting',
          message: 'Meeting notice',
          adminUserId: 'admin-1',
          recipientAccountStatuses: const [],
        ),
        throwsArgumentError,
      );
    });

    test('service rejects scheduling until a scheduler exists', () async {
      final service = AnnouncementsService();

      await expectLater(
        service.createAnnouncement(
          title: 'Meeting',
          message: 'Meeting notice',
          adminUserId: 'admin-1',
          status: AnnouncementStatus.scheduled,
          scheduledAt: DateTime.utc(2026, 12, 1),
        ),
        throwsArgumentError,
      );
    });
  });
}
