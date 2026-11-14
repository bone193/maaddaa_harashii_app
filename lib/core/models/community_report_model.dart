enum ReportContentType {
  post,
  comment,
}

enum ReportCategory {
  inappropriate,
  misinformation,
  harassment,
  spam,
  religiousMisguidance,
  other,
}

extension ReportCategoryExtension on ReportCategory {
  String get value {
    switch (this) {
      case ReportCategory.inappropriate:
        return 'inappropriate';
      case ReportCategory.misinformation:
        return 'misinformation';
      case ReportCategory.harassment:
        return 'harassment';
      case ReportCategory.spam:
        return 'spam';
      case ReportCategory.religiousMisguidance:
        return 'religious_misguidance';
      case ReportCategory.other:
        return 'other';
    }
  }

  static ReportCategory fromString(String? val) {
    switch (val) {
      case 'inappropriate':
        return ReportCategory.inappropriate;
      case 'misinformation':
        return ReportCategory.misinformation;
      case 'harassment':
        return ReportCategory.harassment;
      case 'spam':
        return ReportCategory.spam;
      case 'religious_misguidance':
        return ReportCategory.religiousMisguidance;
      default:
        return ReportCategory.other;
    }
  }
}

enum ReportStatus {
  pending,
  reviewed,
  actionTaken,
  dismissed,
}

enum ModerationActionType {
  dismiss,
  removeContent,
  issueWarning,
  temporarySuspension,
  permanentSuspension,
}

class CommunityReportModel {
  final String id;
  final String contentId;
  final ReportContentType contentType;
  final String reporterId;
  final String reporterName; // Protected - not visible to reported user
  final String reportedUserId;
  final String reportedUserName;
  final String contentPreview;
  final ReportCategory category;
  final String reason;
  final ReportStatus status;
  final ModerationActionType? actionTaken;
  final String? moderatorNotes;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;
  final bool appealSubmitted;
  final String? appealReason;
  final String? appealStatus; // pending, approved, rejected

  const CommunityReportModel({
    required this.id,
    required this.contentId,
    required this.contentType,
    required this.reporterId,
    required this.reporterName,
    required this.reportedUserId,
    required this.reportedUserName,
    required this.contentPreview,
    required this.category,
    required this.reason,
    this.status = ReportStatus.pending,
    this.actionTaken,
    this.moderatorNotes,
    required this.createdAt,
    this.reviewedAt,
    this.reviewedBy,
    this.appealSubmitted = false,
    this.appealReason,
    this.appealStatus,
  });

  CommunityReportModel copyWith({
    String? id,
    String? contentId,
    ReportContentType? contentType,
    String? reporterId,
    String? reporterName,
    String? reportedUserId,
    String? reportedUserName,
    String? contentPreview,
    ReportCategory? category,
    String? reason,
    ReportStatus? status,
    ModerationActionType? actionTaken,
    String? moderatorNotes,
    DateTime? createdAt,
    DateTime? reviewedAt,
    String? reviewedBy,
    bool? appealSubmitted,
    String? appealReason,
    String? appealStatus,
  }) {
    return CommunityReportModel(
      id: id ?? this.id,
      contentId: contentId ?? this.contentId,
      contentType: contentType ?? this.contentType,
      reporterId: reporterId ?? this.reporterId,
      reporterName: reporterName ?? this.reporterName,
      reportedUserId: reportedUserId ?? this.reportedUserId,
      reportedUserName: reportedUserName ?? this.reportedUserName,
      contentPreview: contentPreview ?? this.contentPreview,
      category: category ?? this.category,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      actionTaken: actionTaken ?? this.actionTaken,
      moderatorNotes: moderatorNotes ?? this.moderatorNotes,
      createdAt: createdAt ?? this.createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      appealSubmitted: appealSubmitted ?? this.appealSubmitted,
      appealReason: appealReason ?? this.appealReason,
      appealStatus: appealStatus ?? this.appealStatus,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'content_id': contentId,
        'content_type': contentType.name,
        'reporter_id': reporterId,
        'reporter_name': reporterName,
        'reported_user_id': reportedUserId,
        'reported_user_name': reportedUserName,
        'content_preview': contentPreview,
        'category': category.value,
        'reason': reason,
        'status': status.name,
        'action_taken': actionTaken?.name,
        'moderator_notes': moderatorNotes,
        'created_at': createdAt.toIso8601String(),
        if (reviewedAt != null) 'reviewed_at': reviewedAt!.toIso8601String(),
        'reviewed_by': reviewedBy,
        'appeal_submitted': appealSubmitted,
        'appeal_reason': appealReason,
        'appeal_status': appealStatus,
      };

  factory CommunityReportModel.fromJson(Map<String, dynamic> json) {
    return CommunityReportModel(
      id: json['id']?.toString() ?? '',
      contentId: json['content_id']?.toString() ?? '',
      contentType: ReportContentType.values.firstWhere(
        (e) => e.name == json['content_type'],
        orElse: () => ReportContentType.post,
      ),
      reporterId: json['reporter_id']?.toString() ?? '',
      reporterName: json['reporter_name'] as String? ?? '',
      reportedUserId: json['reported_user_id']?.toString() ?? '',
      reportedUserName: json['reported_user_name'] as String? ?? '',
      contentPreview: json['content_preview'] as String? ?? '',
      category: ReportCategoryExtension.fromString(json['category'] as String?),
      reason: json['reason'] as String? ?? '',
      status: ReportStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ReportStatus.pending,
      ),
      actionTaken: json['action_taken'] != null
          ? ModerationActionType.values.firstWhere(
              (e) => e.name == json['action_taken'],
              orElse: () => ModerationActionType.dismiss,
            )
          : null,
      moderatorNotes: json['moderator_notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.tryParse(json['reviewed_at'] as String)
          : null,
      reviewedBy: json['reviewed_by'] as String?,
      appealSubmitted: json['appeal_submitted'] as bool? ?? false,
      appealReason: json['appeal_reason'] as String?,
      appealStatus: json['appeal_status'] as String?,
    );
  }
}
