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

enum AnnouncementStatus {
  draft,
  published,
  scheduled,
  archived,
}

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
  });

  AnnouncementModel copyWith({
    String? id,
    String? title,
    String? message,
    String? createdBy,
    AnnouncementAudienceType? audienceType,
    String? audienceReferenceId,
    String? audienceReferenceName,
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
  }) {
    return AnnouncementModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      createdBy: createdBy ?? this.createdBy,
      audienceType: audienceType ?? this.audienceType,
      audienceReferenceId: audienceReferenceId ?? this.audienceReferenceId,
      audienceReferenceName: audienceReferenceName ?? this.audienceReferenceName,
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
      status: AnnouncementStatusExtension.fromString(
        json['status'] as String?,
      ),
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
    };
  }
}
