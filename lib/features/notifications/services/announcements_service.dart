import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/announcement_model.dart';
import '../../../core/models/announcement_read_model.dart';

class AnnouncementsService {
  SupabaseClient? get _client => SupabaseConfig.client;

  // Track individual student reads & acknowledgements
  static final List<AnnouncementReadRecord> _readRecords = [
    AnnouncementReadRecord(
      id: 'read_01',
      announcementId: 'demo-anc-1',
      studentId: 'student_001',
      studentName: 'Aliyyii Ahmad',
      studentPhoneNumber: '+251911223344',
      academicLevelName: 'Sadarkaa 1ffaa',
      readAt: DateTime.now().subtract(const Duration(hours: 12)),
      isAcknowledged: true,
      acknowledgedAt: DateTime.now().subtract(const Duration(hours: 12)),
    ),
    AnnouncementReadRecord(
      id: 'read_02',
      announcementId: 'demo-anc-1',
      studentId: 'student_002',
      studentName: 'Hamza Kassim',
      studentPhoneNumber: '+251922334455',
      academicLevelName: 'Sadarkaa 1ffaa',
      readAt: DateTime.now().subtract(const Duration(hours: 10)),
      isAcknowledged: false,
    ),
    AnnouncementReadRecord(
      id: 'read_03',
      announcementId: 'demo-anc-2',
      studentId: 'student_001',
      studentName: 'Aliyyii Ahmad',
      studentPhoneNumber: '+251911223344',
      academicLevelName: 'Sadarkaa 1ffaa',
      readAt: DateTime.now().subtract(const Duration(hours: 5)),
      isAcknowledged: true,
      acknowledgedAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
  ];

  /// Mark announcement as read by student
  Future<void> markAsRead({
    required String announcementId,
    required String studentId,
    required String studentName,
    String? academicLevelName,
  }) async {
    if ((!SupabaseConfig.isConfigured || _client == null) &&
        !SupabaseConfig.demoDataEnabled) {
      return;
    }
    final alreadyRead = _readRecords.any(
      (r) => r.announcementId == announcementId && r.studentId == studentId,
    );
    if (!alreadyRead) {
      _readRecords.add(
        AnnouncementReadRecord(
          id: 'read_${DateTime.now().millisecondsSinceEpoch}',
          announcementId: announcementId,
          studentId: studentId,
          studentName: studentName,
          academicLevelName: academicLevelName,
          readAt: DateTime.now(),
        ),
      );
      final idx = _demoAnnouncements.indexWhere((a) => a.id == announcementId);
      if (idx != -1) {
        _demoAnnouncements[idx] = _demoAnnouncements[idx].copyWith(
          readCount: _demoAnnouncements[idx].readCount + 1,
        );
      }
    }
  }

  /// Acknowledge announcement ("I Have Read" / "Dubbiseera")
  Future<bool> acknowledgeAnnouncement({
    required String announcementId,
    required String studentId,
    required String studentName,
  }) async {
    if ((!SupabaseConfig.isConfigured || _client == null) &&
        !SupabaseConfig.demoDataEnabled) {
      return false;
    }
    final idx = _readRecords.indexWhere(
      (r) => r.announcementId == announcementId && r.studentId == studentId,
    );
    if (idx != -1) {
      _readRecords[idx] = AnnouncementReadRecord(
        id: _readRecords[idx].id,
        announcementId: announcementId,
        studentId: studentId,
        studentName: studentName,
        academicLevelName: _readRecords[idx].academicLevelName,
        readAt: _readRecords[idx].readAt,
        isAcknowledged: true,
        acknowledgedAt: DateTime.now(),
      );
    } else {
      _readRecords.add(
        AnnouncementReadRecord(
          id: 'read_${DateTime.now().millisecondsSinceEpoch}',
          announcementId: announcementId,
          studentId: studentId,
          studentName: studentName,
          readAt: DateTime.now(),
          isAcknowledged: true,
          acknowledgedAt: DateTime.now(),
        ),
      );
    }

    final aIdx = _demoAnnouncements.indexWhere((a) => a.id == announcementId);
    if (aIdx != -1) {
      _demoAnnouncements[aIdx] = _demoAnnouncements[aIdx].copyWith(
        acknowledgedCount: _demoAnnouncements[aIdx].acknowledgedCount + 1,
      );
    }
    return true;
  }

  /// Check if student acknowledged
  bool isAcknowledgedByStudent(String announcementId, String studentId) {
    return _readRecords.any(
      (r) =>
          r.announcementId == announcementId &&
          r.studentId == studentId &&
          r.isAcknowledged,
    );
  }

  /// Get read records for tracking by Admin / Teacher
  List<AnnouncementReadRecord> getReadRecords(String announcementId) {
    if ((!SupabaseConfig.isConfigured || _client == null) &&
        !SupabaseConfig.demoDataEnabled) {
      return [];
    }
    return _readRecords
        .where((r) => r.announcementId == announcementId)
        .toList();
  }

  /// Reactivate an expired or archived announcement
  Future<bool> reactivateAnnouncement(String announcementId) async {
    if ((!SupabaseConfig.isConfigured || _client == null) &&
        !SupabaseConfig.demoDataEnabled) {
      return false;
    }
    final idx = _demoAnnouncements.indexWhere((a) => a.id == announcementId);
    if (idx != -1) {
      _demoAnnouncements[idx] = _demoAnnouncements[idx].copyWith(
        status: AnnouncementStatus.published,
        publishedAt: DateTime.now(),
      );
      return true;
    }
    return false;
  }

  /// Fetch published announcements for student matching their audience
  Future<List<AnnouncementModel>> getStudentAnnouncements({
    String? academicLevelId,
    String? kebeleId,
    String? villageId,
  }) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return [];
      return _demoAnnouncements
          .where((a) => a.status == AnnouncementStatus.published)
          .toList();
    }

    try {
      final response = await client
          .from('announcements')
          .select()
          .eq('status', 'published')
          .order('published_at', ascending: false);

      final list = (response as List<dynamic>)
          .map((e) => AnnouncementModel.fromJson(e as Map<String, dynamic>))
          .toList();

      // Filter in Dart if audience-specific logic applies
      return list.where((a) {
        if (a.audienceType == AnnouncementAudienceType.all) return true;
        if (a.audienceType == AnnouncementAudienceType.academicLevel &&
            a.audienceReferenceId == academicLevelId) {
          return true;
        }
        if (a.audienceType == AnnouncementAudienceType.kebele &&
            a.audienceReferenceId == kebeleId) {
          return true;
        }
        if (a.audienceType == AnnouncementAudienceType.village &&
            a.audienceReferenceId == villageId) {
          return true;
        }
        return false;
      }).toList();
    } catch (e) {
      debugPrint('⚠️ [AnnouncementsService] Error fetching announcements: $e');
      return [];
    }
  }

  /// Admin only: Fetch all announcements across all statuses
  Future<List<AnnouncementModel>> getAdminAnnouncements() async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return [];
      return _demoAnnouncements;
    }

    try {
      final response = await client
          .from('announcements')
          .select()
          .order('created_at', ascending: false);

      return (response as List<dynamic>)
          .map((e) => AnnouncementModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('⚠️ [AnnouncementsService] Admin fetch error: $e');
      return [];
    }
  }

  /// Admin only: Create new announcement
  Future<AnnouncementModel?> createAnnouncement({
    required String title,
    required String message,
    required String adminUserId,
    AnnouncementAudienceType audienceType = AnnouncementAudienceType.all,
    String? audienceReferenceId,
    String? audienceReferenceName,
    AnnouncementStatus status = AnnouncementStatus.draft,
    DateTime? scheduledAt,
  }) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return null;
      final model = AnnouncementModel(
        id: 'announcement-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        message: message,
        createdBy: adminUserId,
        audienceType: audienceType,
        audienceReferenceId: audienceReferenceId,
        audienceReferenceName: audienceReferenceName,
        status: status,
        scheduledAt: scheduledAt,
        publishedAt: status == AnnouncementStatus.published
            ? DateTime.now()
            : null,
        createdAt: DateTime.now(),
      );
      _demoAnnouncements.insert(0, model);
      return model;
    }

    try {
      final data = {
        'title': title,
        'message': message,
        'created_by': adminUserId,
        'audience_type': audienceType.value,
        'audience_reference_id': audienceReferenceId,
        'status': status.value,
        if (scheduledAt != null) 'scheduled_at': scheduledAt.toIso8601String(),
        if (status == AnnouncementStatus.published)
          'published_at': DateTime.now().toIso8601String(),
      };

      final response = await client
          .from('announcements')
          .insert(data)
          .select()
          .single();

      final created = AnnouncementModel.fromJson(response);

      // If published immediately, broadcast notifications to target audience
      if (status == AnnouncementStatus.published) {
        await broadcastAnnouncement(created.id);
      }

      return created;
    } catch (e) {
      debugPrint('❌ [AnnouncementsService] Create announcement error: $e');
      return null;
    }
  }

  /// Admin only: Broadcast announcement to target audience using database function
  Future<bool> broadcastAnnouncement(String announcementId) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      final idx = _demoAnnouncements.indexWhere((a) => a.id == announcementId);
      if (idx != -1) {
        _demoAnnouncements[idx] = _demoAnnouncements[idx].copyWith(
          status: AnnouncementStatus.published,
          publishedAt: DateTime.now(),
        );
      }
      return true;
    }

    try {
      // Call PostgreSQL function `public.broadcast_announcement`
      await client.rpc(
        'broadcast_announcement',
        params: {'p_announcement_id': announcementId},
      );
      return true;
    } catch (e) {
      debugPrint('❌ [AnnouncementsService] Broadcast error: $e');
      // Publication must remain server-authoritative; do not bypass the RPC
      // with a direct client update after an authorization failure.
      return false;
    }
  }

  /// Admin only: Archive announcement
  Future<bool> archiveAnnouncement(String announcementId) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      final idx = _demoAnnouncements.indexWhere((a) => a.id == announcementId);
      if (idx != -1) {
        _demoAnnouncements[idx] = _demoAnnouncements[idx].copyWith(
          status: AnnouncementStatus.archived,
        );
      }
      return true;
    }

    try {
      await client
          .from('announcements')
          .update({'status': 'archived'})
          .eq('id', announcementId);
      return true;
    } catch (e) {
      debugPrint('❌ [AnnouncementsService] Archive error: $e');
      return false;
    }
  }

  /// Admin only: Delete announcement
  Future<bool> deleteAnnouncement(String announcementId) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      _demoAnnouncements.removeWhere((a) => a.id == announcementId);
      return true;
    }

    try {
      await client.from('announcements').delete().eq('id', announcementId);
      return true;
    } catch (e) {
      debugPrint('❌ [AnnouncementsService] Delete error: $e');
      return false;
    }
  }

  // --- Demo Starter Announcements ---
  static final List<AnnouncementModel> _demoAnnouncements = [
    AnnouncementModel(
      id: 'demo-anc-1',
      title: 'Baga Ganna Haaraa Ittiin Isin Gahe!',
      message: 'Darsiin Aqiidaa fi Fiqhii ji\'a haaraa barattoota kaffaltii mirkaneeffatan hundaaf banameera. Qophii gahaa godhaa.',
      createdBy: 'admin-001',
      audienceType: AnnouncementAudienceType.all,
      status: AnnouncementStatus.published,
      publishedAt: DateTime.now().subtract(const Duration(days: 1)),
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    AnnouncementModel(
      id: 'demo-anc-2',
      title: 'Qormaata Semisteera 1ffaa',
      message: 'Qormaanni Sadarkaa 1ffaa fi 2ffaa torban dhufu eegala. Qabxii fi darsiiwwan hordofaa.',
      createdBy: 'admin-001',
      audienceType: AnnouncementAudienceType.academicLevel,
      audienceReferenceId: 'lvl1',
      audienceReferenceName: 'Sadarkaa 1ffaa (Bu\'uura)',
      status: AnnouncementStatus.published,
      publishedAt: DateTime.now().subtract(const Duration(days: 3)),
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    AnnouncementModel(
      id: 'demo-anc-3',
      title: 'Sagantaa Deebii Gaaffilee Barsiisaa',
      message: 'Sheekh Daawud Mohammed Shune gaaffilee barattoonni ergan hundaaf deebii kennaniiru.',
      createdBy: 'admin-001',
      audienceType: AnnouncementAudienceType.all,
      status: AnnouncementStatus.published,
      publishedAt: DateTime.now().subtract(const Duration(days: 5)),
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];
}
