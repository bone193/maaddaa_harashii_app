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

  /// Check if student has read the announcement
  bool isReadByStudent(String announcementId, String studentId) {
    return _readRecords.any(
      (r) => r.announcementId == announcementId && r.studentId == studentId,
    );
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
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        await client
            .from('announcements')
            .update({'status': 'published'})
            .eq('id', announcementId);
        return true;
      } catch (e) {
        debugPrint('❌ [AnnouncementsService] Reactivate error: $e');
        return false;
      }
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
    List<String> courseIds = const [],
  }) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return [];
      // Demo fixtures may simulate audience filters for local previews. Live
      // rows rely exclusively on database RLS and are never filtered in Dart.
      return _demoAnnouncements.where((announcement) {
        if (announcement.status != AnnouncementStatus.published) return false;
        return announcement.audienceType == AnnouncementAudienceType.all ||
            (announcement.audienceType ==
                    AnnouncementAudienceType.academicLevel &&
                announcement.audienceReferenceId == academicLevelId) ||
            (announcement.audienceType == AnnouncementAudienceType.course &&
                announcement.audienceReferenceId != null &&
                courseIds.contains(announcement.audienceReferenceId)) ||
            (announcement.audienceType == AnnouncementAudienceType.kebele &&
                announcement.audienceReferenceId == kebeleId) ||
            (announcement.audienceType == AnnouncementAudienceType.village &&
                announcement.audienceReferenceId == villageId);
      }).toList();
    }

    try {
      final response = await client
          .from('announcements')
          .select()
          .eq('status', 'published')
          .order('published_at', ascending: false);

      return (response as List<dynamic>)
          .map((e) => AnnouncementModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('⚠️ [AnnouncementsService] Error fetching announcements: $e');
      return [];
    }
  }

  /// True only when this service is returning the in-memory demo preview.
  /// This is exposed so administrative UI never labels fixtures as live data.
  bool get isShowingDemoPreview =>
      (!SupabaseConfig.isConfigured || _client == null) &&
      SupabaseConfig.demoDataEnabled;

  /// Admin only: Fetch all announcement records across all statuses.
  /// Errors are allowed to reach the management screen so a failed request is
  /// not presented as an empty database.
  Future<List<AnnouncementModel>> getAdminAnnouncementsForManagement() async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (SupabaseConfig.demoDataEnabled) {
        return List.unmodifiable(_demoAnnouncements);
      }
      throw StateError(
        'Supabase is not configured for announcement management.',
      );
    }

    final response = await client
        .from('announcements')
        .select()
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => AnnouncementModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Compatibility method for existing dashboard consumers.
  Future<List<AnnouncementModel>> getAdminAnnouncements() async {
    try {
      return await getAdminAnnouncementsForManagement();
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
    String? audienceGender,
    String? audienceAcademicLevelId,
    String? audienceAcademicYearId,
    String? audienceKebeleId,
    String? audienceVillageId,
    List<String> recipientAccountStatuses = const ['active'],
    AnnouncementStatus status = AnnouncementStatus.draft,
    DateTime? scheduledAt,
    String priority = 'normal',
    DateTime? expiresAt,
    String? imageUrl,
    String? attachmentUrl,
    String? attachmentName,
    String? relatedCourseId,
    String? relatedLessonId,
  }) async {
    if (status == AnnouncementStatus.scheduled) {
      throw ArgumentError(
        'Announcement scheduling is not configured. Save as a draft instead.',
      );
    }

    const allowedStatuses = {'active', 'pending', 'suspended', 'deactivated'};
    final statuses = recipientAccountStatuses.toSet().toList();
    if (statuses.isEmpty || !statuses.every(allowedStatuses.contains)) {
      throw ArgumentError(
        'Select at least one valid recipient account status.',
      );
    }
    if (audienceGender != null &&
        audienceGender != 'male' &&
        audienceGender != 'female') {
      throw ArgumentError('Audience gender must be male or female.');
    }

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
        audienceGender: audienceGender,
        audienceAcademicLevelId: audienceAcademicLevelId,
        audienceAcademicYearId: audienceAcademicYearId,
        audienceKebeleId: audienceKebeleId,
        audienceVillageId: audienceVillageId,
        recipientAccountStatuses: statuses,
        status: status,
        scheduledAt: scheduledAt,
        publishedAt: status == AnnouncementStatus.published
            ? DateTime.now()
            : null,
        expiresAt: expiresAt,
        priority: priority,
        imageUrl: imageUrl,
        attachmentUrl: attachmentUrl,
        attachmentName: attachmentName,
        relatedCourseId: relatedCourseId,
        relatedLessonId: relatedLessonId,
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
        'audience_gender': audienceGender,
        'audience_academic_level_id': audienceAcademicLevelId,
        'audience_academic_year_id': audienceAcademicYearId,
        'audience_kebele_id': audienceKebeleId,
        'audience_village_id': audienceVillageId,
        'recipient_account_statuses': statuses,
        // Publish through the server RPC after saving a protected draft. If
        // authorization/broadcasting fails, the announcement remains a draft.
        'status': status == AnnouncementStatus.published
            ? AnnouncementStatus.draft.value
            : status.value,
        if (scheduledAt != null) 'scheduled_at': scheduledAt.toIso8601String(),
      };

      final response = await client
          .from('announcements')
          .insert(data)
          .select()
          .single();

      final created = AnnouncementModel.fromJson(response);

      // The RPC is the only path that sends notifications and publishes.
      if (status == AnnouncementStatus.published) {
        final broadcasted = await broadcastAnnouncement(created.id);
        if (!broadcasted) return created;
        return created.copyWith(
          status: AnnouncementStatus.published,
          publishedAt: DateTime.now(),
        );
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

  /// Admin only: Update an existing announcement
  Future<AnnouncementModel?> updateAnnouncement({
    required String announcementId,
    required String title,
    required String message,
    AnnouncementAudienceType audienceType = AnnouncementAudienceType.all,
    String? audienceReferenceId,
    String? audienceReferenceName,
    String? audienceGender,
    String? audienceAcademicLevelId,
    String? audienceAcademicYearId,
    String? audienceKebeleId,
    String? audienceVillageId,
    List<String> recipientAccountStatuses = const ['active'],
  }) async {
    if (title.trim().isEmpty || message.trim().isEmpty) {
      throw ArgumentError('Title and message are required.');
    }
    const allowedStatuses = {'active', 'pending', 'suspended', 'deactivated'};
    final statuses = recipientAccountStatuses.toSet().toList();
    if (statuses.isEmpty || !statuses.every(allowedStatuses.contains)) {
      throw ArgumentError(
        'Select at least one valid recipient account status.',
      );
    }
    if (audienceGender != null &&
        audienceGender != 'male' &&
        audienceGender != 'female') {
      throw ArgumentError('Audience gender must be male or female.');
    }

    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return null;
      final idx = _demoAnnouncements.indexWhere((a) => a.id == announcementId);
      if (idx == -1) return null;
      final updated = _demoAnnouncements[idx].copyWith(
        title: title.trim(),
        message: message.trim(),
        audienceType: audienceType,
        audienceReferenceId: audienceReferenceId,
        audienceReferenceName: audienceReferenceName,
        audienceGender: audienceGender,
        audienceAcademicLevelId: audienceAcademicLevelId,
        audienceAcademicYearId: audienceAcademicYearId,
        audienceKebeleId: audienceKebeleId,
        audienceVillageId: audienceVillageId,
        recipientAccountStatuses: statuses,
      );
      _demoAnnouncements[idx] = updated;
      return updated;
    }

    try {
      final data = {
        'title': title.trim(),
        'message': message.trim(),
        'audience_type': audienceType.value,
        'audience_reference_id': audienceReferenceId,
        'audience_reference_name': audienceReferenceName,
        'audience_gender': audienceGender,
        'audience_academic_level_id': audienceAcademicLevelId,
        'audience_academic_year_id': audienceAcademicYearId,
        'audience_kebele_id': audienceKebeleId,
        'audience_village_id': audienceVillageId,
        'recipient_account_statuses': statuses,
      };
      final response = await client
          .from('announcements')
          .update(data)
          .eq('id', announcementId)
          .select()
          .single();
      return AnnouncementModel.fromJson(response);
    } catch (e) {
      debugPrint('❌ [AnnouncementsService] Update error: $e');
      return null;
    }
  }

  /// Admin only: Unpublish a published announcement back to draft
  Future<bool> unpublishAnnouncement(String announcementId) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      final idx = _demoAnnouncements.indexWhere((a) => a.id == announcementId);
      if (idx == -1) return false;
      _demoAnnouncements[idx] = _demoAnnouncements[idx].copyWith(
        status: AnnouncementStatus.draft,
      );
      return true;
    }

    try {
      await client
          .from('announcements')
          .update({'status': 'draft'})
          .eq('id', announcementId);
      return true;
    } catch (e) {
      debugPrint('❌ [AnnouncementsService] Unpublish error: $e');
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
