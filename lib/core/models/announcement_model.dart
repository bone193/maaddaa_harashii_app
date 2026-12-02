enum AnnouncementAudienceType {
  all,
  academicLevel,
  course,
  kebele,
  village,
  studentGroup,
}

extension AnnouncementAudienceTypeExtension on AnnouncementAudienceType {
  String get value {
    switch (this) {
      case AnnouncementAudienceType.all:
        return 'all';
      case AnnouncementAudienceType.academicLevel:
        return 'academic_level';
      case AnnouncementAudienceType.course:
        return 'course';
      case AnnouncementAudienceType.kebele:
        return 'kebele';
      case AnnouncementAudienceType.village:
        return 'village';
      case AnnouncementAudienceType.studentGroup:
        return 'student_group';
    }
  }

  static AnnouncementAudienceType fromString(String? val) {
    switch (val) {
      case 'academic_level':
        return AnnouncementAudienceType.academicLevel;
      case 'course':
        return AnnouncementAudienceType.course;
      case 'kebele':
        return AnnouncementAudienceType.kebele;
      case 'village':
        return AnnouncementAudienceType.village;
      case 'student_group':
        return AnnouncementAudienceType.studentGroup;
      default:
        return AnnouncementAudienceType.all;
    }
  }
}

enum AnnouncementStatus { draft, published, scheduled, archived }

extension AnnouncementStatusExtension on AnnouncementStatus {
  String get value {
    switch (this) {
      case AnnouncementStatus.draft:
        return 'draft';
      case AnnouncementStatus.published:
        return 'published';
      case AnnouncementStatus.scheduled:
        return 'scheduled';
      case AnnouncementStatus.archived:
        return 'archived';
    }
  }

  static AnnouncementStatus fromString(String? val) {
    switch (val) {
      case 'published':
        return AnnouncementStatus.published;
      case 'scheduled':
        return AnnouncementStatus.scheduled;
      case 'archived':
        return AnnouncementStatus.archived;
      default:
        return AnnouncementStatus.draft;
    }
  }
}

class AnnouncementModel {
  final String id;
  final String title;
  final String message;
  final String createdBy;
  final AnnouncementAudienceType audienceType;
  final String? audienceReferenceId;
  final String? audienceReferenceName;
  final String? audienceGender;
  final String? audienceAcademicLevelId;
  final String? audienceAcademicYearId;
  final String? audienceKebeleId;
  final String? audienceVillageId;
  final List<String> recipientAccountStatuses;
  final AnnouncementStatus status;
  final DateTime? scheduledAt;
  final DateTime? publishedAt;
  final DateTime? expiresAt;
  final bool requiresAcknowledgement;
  final DateTime? acknowledgementDeadline;
  final int readCount;
  final int acknowledgedCount;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, String>? localizedTitles;
  final Map<String, String>? localizedMessages;
  final String priority;
  final String? imageUrl;
  final String? attachmentUrl;
  final String? attachmentName;
  final String? relatedCourseId;
  final String? relatedLessonId;

  bool get isImportant => priority == 'important' || priority == 'urgent';
  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  bool hasContentForLanguage(String langCode) {
    if (langCode == 'om') return true;
    return localizedTitles != null && localizedTitles!.containsKey(langCode);
  }

  String getLocalizedTitle(String langCode) {
    if (localizedTitles != null && localizedTitles!.containsKey(langCode)) {
      return localizedTitles![langCode]!;
    }
    return title;
  }

  String getLocalizedMessage(String langCode) {
    if (localizedMessages != null && localizedMessages!.containsKey(langCode)) {
      return localizedMessages![langCode]!;
    }
    return message;
  }

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.message,
    required this.createdBy,
    this.audienceType = AnnouncementAudienceType.all,
    this.audienceReferenceId,
    this.audienceReferenceName,
    this.audienceGender,
    this.audienceAcademicLevelId,
    this.audienceAcademicYearId,
    this.audienceKebeleId,
    this.audienceVillageId,
    this.recipientAccountStatuses = const [
      'active',
      'pending',
      'suspended',
      'deactivated',
    ],
    this.status = AnnouncementStatus.draft,
    this.scheduledAt,
    this.publishedAt,
    this.expiresAt,
    this.requiresAcknowledgement = false,
    this.acknowledgementDeadline,
    this.readCount = 0,
    this.acknowledgedCount = 0,
    required this.createdAt,
    this.updatedAt,
    this.localizedTitles,
    this.localizedMessages,
    this.priority = 'normal',
    this.imageUrl,
    this.attachmentUrl,
    this.attachmentName,
    this.relatedCourseId,
    this.relatedLessonId,
  });

  AnnouncementModel copyWith({
    String? id,
    String? title,
    String? message,
    String? createdBy,
    AnnouncementAudienceType? audienceType,
    String? audienceReferenceId,
    String? audienceReferenceName,
    String? audienceGender,
    String? audienceAcademicLevelId,
    String? audienceAcademicYearId,
    String? audienceKebeleId,
    String? audienceVillageId,
    List<String>? recipientAccountStatuses,
    AnnouncementStatus? status,
    DateTime? scheduledAt,
    DateTime? publishedAt,
    DateTime? expiresAt,
    bool? requiresAcknowledgement,
    DateTime? acknowledgementDeadline,
    int? readCount,
    int? acknowledgedCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? priority,
    String? imageUrl,
    String? attachmentUrl,
    String? attachmentName,
    String? relatedCourseId,
    String? relatedLessonId,
  }) {
    return AnnouncementModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      createdBy: createdBy ?? this.createdBy,
      audienceType: audienceType ?? this.audienceType,
      audienceReferenceId: audienceReferenceId ?? this.audienceReferenceId,
      audienceReferenceName:
          audienceReferenceName ?? this.audienceReferenceName,
      audienceGender: audienceGender ?? this.audienceGender,
      audienceAcademicLevelId:
          audienceAcademicLevelId ?? this.audienceAcademicLevelId,
      audienceAcademicYearId:
          audienceAcademicYearId ?? this.audienceAcademicYearId,
      audienceKebeleId: audienceKebeleId ?? this.audienceKebeleId,
      audienceVillageId: audienceVillageId ?? this.audienceVillageId,
      recipientAccountStatuses:
          recipientAccountStatuses ?? this.recipientAccountStatuses,
      status: status ?? this.status,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      publishedAt: publishedAt ?? this.publishedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      requiresAcknowledgement:
          requiresAcknowledgement ?? this.requiresAcknowledgement,
      acknowledgementDeadline:
          acknowledgementDeadline ?? this.acknowledgementDeadline,
      readCount: readCount ?? this.readCount,
      acknowledgedCount: acknowledgedCount ?? this.acknowledgedCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      localizedTitles: localizedTitles ?? this.localizedTitles,
      localizedMessages: localizedMessages ?? this.localizedMessages,
      priority: priority ?? this.priority,
      imageUrl: imageUrl ?? this.imageUrl,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      attachmentName: attachmentName ?? this.attachmentName,
      relatedCourseId: relatedCourseId ?? this.relatedCourseId,
      relatedLessonId: relatedLessonId ?? this.relatedLessonId,
    );
  }

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      createdBy: json['created_by']?.toString() ?? '',
      audienceType: AnnouncementAudienceTypeExtension.fromString(
        json['audience_type'] as String?,
      ),
      audienceReferenceId: json['audience_reference_id']?.toString(),
      audienceReferenceName: json['audience_reference_name'] as String?,
      audienceGender: json['audience_gender'] as String?,
      audienceAcademicLevelId: json['audience_academic_level_id']?.toString(),
      audienceAcademicYearId: json['audience_academic_year_id']?.toString(),
      audienceKebeleId: json['audience_kebele_id']?.toString(),
      audienceVillageId: json['audience_village_id']?.toString(),
      recipientAccountStatuses:
          (json['recipient_account_statuses'] as List<dynamic>?)
              ?.map((status) => status.toString())
              .toList() ??
          const ['active', 'pending', 'suspended', 'deactivated'],
      status: AnnouncementStatusExtension.fromString(json['status'] as String?),
      scheduledAt: json['scheduled_at'] != null
          ? DateTime.tryParse(json['scheduled_at'] as String)
          : null,
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'] as String)
          : null,
      expiresAt: json['expires_at'] != null
          ? DateTime.tryParse(json['expires_at'] as String)
          : null,
      requiresAcknowledgement:
          json['requires_acknowledgement'] as bool? ?? false,
      acknowledgementDeadline: json['acknowledgement_deadline'] != null
          ? DateTime.tryParse(json['acknowledgement_deadline'] as String)
          : null,
      readCount: (json['read_count'] as num?)?.toInt() ?? 0,
      acknowledgedCount: (json['acknowledged_count'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      priority: json['priority'] as String? ?? 'normal',
      imageUrl: json['image_url'] as String?,
      attachmentUrl: json['attachment_url'] as String?,
      attachmentName: json['attachment_name'] as String?,
      relatedCourseId: json['related_course_id']?.toString(),
      relatedLessonId: json['related_lesson_id']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'created_by': createdBy,
      'audience_type': audienceType.value,
      'audience_reference_id': audienceReferenceId,
      'audience_gender': audienceGender,
      'audience_academic_level_id': audienceAcademicLevelId,
      'audience_academic_year_id': audienceAcademicYearId,
      'audience_kebele_id': audienceKebeleId,
      'audience_village_id': audienceVillageId,
      'recipient_account_statuses': recipientAccountStatuses,
      'status': status.value,
      if (scheduledAt != null) 'scheduled_at': scheduledAt!.toIso8601String(),
      if (publishedAt != null) 'published_at': publishedAt!.toIso8601String(),
      if (expiresAt != null) 'expires_at': expiresAt!.toIso8601String(),
      'requires_acknowledgement': requiresAcknowledgement,
      if (acknowledgementDeadline != null)
        'acknowledgement_deadline': acknowledgementDeadline!.toIso8601String(),
      'read_count': readCount,
      'acknowledged_count': acknowledgedCount,
      'created_at': createdAt.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      'priority': priority,
      if (imageUrl != null) 'image_url': imageUrl,
      if (attachmentUrl != null) 'attachment_url': attachmentUrl,
      if (attachmentName != null) 'attachment_name': attachmentName,
      if (relatedCourseId != null) 'related_course_id': relatedCourseId,
      if (relatedLessonId != null) 'related_lesson_id': relatedLessonId,
    };
  }
}

/// Counts announcement records by stored lifecycle status.
/// These are record counts, not recipient, delivery, or read metrics.
class AnnouncementRecordCounts {
  final int published;
  final int drafts;
  final int scheduled;
  final int archived;

  const AnnouncementRecordCounts({
    required this.published,
    required this.drafts,
    required this.scheduled,
    required this.archived,
  });

  factory AnnouncementRecordCounts.fromRecords(
    Iterable<AnnouncementModel> records,
  ) {
    var published = 0;
    var drafts = 0;
    var scheduled = 0;
    var archived = 0;
    for (final record in records) {
      switch (record.status) {
        case AnnouncementStatus.published:
          published++;
        case AnnouncementStatus.draft:
          drafts++;
        case AnnouncementStatus.scheduled:
          scheduled++;
        case AnnouncementStatus.archived:
          archived++;
      }
    }
    return AnnouncementRecordCounts(
      published: published,
      drafts: drafts,
      scheduled: scheduled,
      archived: archived,
    );
  }
}
