import 'package:flutter/foundation.dart';
import 'user_model.dart';

/// Categories for Community Posts
enum CommunityCategory {
  studentAchievements,
  motivationalMessages,
  educationalPhotos,
  educationalVideos,
  generalEducational,
}

extension CommunityCategoryExtension on CommunityCategory {
  String get value {
    switch (this) {
      case CommunityCategory.studentAchievements:
        return 'student_achievements';
      case CommunityCategory.motivationalMessages:
        return 'motivational_messages';
      case CommunityCategory.educationalPhotos:
        return 'educational_photos';
      case CommunityCategory.educationalVideos:
        return 'educational_videos';
      case CommunityCategory.generalEducational:
        return 'general_educational';
    }
  }

  static CommunityCategory fromString(String? val) {
    switch (val) {
      case 'student_achievements':
        return CommunityCategory.studentAchievements;
      case 'motivational_messages':
        return CommunityCategory.motivationalMessages;
      case 'educational_photos':
        return CommunityCategory.educationalPhotos;
      case 'educational_videos':
        return CommunityCategory.educationalVideos;
      default:
        return CommunityCategory.generalEducational;
    }
  }
}

/// Media Types supported in Posts
enum CommunityMediaType {
  textOnly,
  image,
  video,
  mixed,
}

/// Target Audience for Community Posts
enum CommunityAudienceType {
  all,
  academicLevel,
  course,
  studentGroup,
}

/// Publication status for Community Posts
enum CommunityPostStatus {
  draft,
  pendingApproval,
  scheduled,
  published,
  archived,
  rejected,
}

/// Reaction Types (Exactly 5 as specified in requirements)
enum CommunityReactionType {
  like,
  love,
  support,
  celebrate,
  inspiring,
}

extension CommunityReactionTypeExtension on CommunityReactionType {
  String get value {
    switch (this) {
      case CommunityReactionType.like:
        return 'like';
      case CommunityReactionType.love:
        return 'love';
      case CommunityReactionType.support:
        return 'support';
      case CommunityReactionType.celebrate:
        return 'celebrate';
      case CommunityReactionType.inspiring:
        return 'inspiring';
    }
  }

  String get emoji {
    switch (this) {
      case CommunityReactionType.like:
        return '👍';
      case CommunityReactionType.love:
        return '❤️';
      case CommunityReactionType.support:
        return '🤝';
      case CommunityReactionType.celebrate:
        return '🎉';
      case CommunityReactionType.inspiring:
        return '💡';
    }
  }

  static CommunityReactionType fromString(String? val) {
    switch (val) {
      case 'love':
        return CommunityReactionType.love;
      case 'support':
        return CommunityReactionType.support;
      case 'celebrate':
        return CommunityReactionType.celebrate;
      case 'inspiring':
        return CommunityReactionType.inspiring;
      default:
        return CommunityReactionType.like;
    }
  }
}

/// Achievement Display Option
enum AchievementDisplayOption {
  nameOnly,
  rankingOnly,
  scoreOnly,
  nameAndRanking,
  nameAndScore,
  all,
  anonymous,
}

/// Achievement Details Model
class CommunityAchievementDetails {
  final String studentName;
  final String? ranking;
  final double? score;
  final String badgeType; // e.g. goldCup, star, medal, ribbon
  final String? studentPhotoUrl;
  final AchievementDisplayOption displayOption;
  final bool consentObtained;

  const CommunityAchievementDetails({
    required this.studentName,
    this.ranking,
    this.score,
    this.badgeType = 'goldCup',
    this.studentPhotoUrl,
    this.displayOption = AchievementDisplayOption.all,
    this.consentObtained = true,
  });

  Map<String, dynamic> toJson() => {
        'student_name': studentName,
        'ranking': ranking,
        'score': score,
        'badge_type': badgeType,
        'student_photo_url': studentPhotoUrl,
        'display_option': displayOption.name,
        'consent_obtained': consentObtained,
      };

  factory CommunityAchievementDetails.fromJson(Map<String, dynamic> json) {
    return CommunityAchievementDetails(
      studentName: json['student_name'] as String? ?? '',
      ranking: json['ranking'] as String?,
      score: (json['score'] as num?)?.toDouble(),
      badgeType: json['badge_type'] as String? ?? 'goldCup',
      studentPhotoUrl: json['student_photo_url'] as String?,
      displayOption: AchievementDisplayOption.values.firstWhere(
        (e) => e.name == json['display_option'],
        orElse: () => AchievementDisplayOption.all,
      ),
      consentObtained: json['consent_obtained'] as bool? ?? true,
    );
  }
}

/// Edit History Record for Audit Trail
class CommunityEditRecord {
  final String editorId;
  final String editorName;
  final DateTime timestamp;
  final String changeSummary;

  const CommunityEditRecord({
    required this.editorId,
    required this.editorName,
    required this.timestamp,
    required this.changeSummary,
  });

  Map<String, dynamic> toJson() => {
        'editor_id': editorId,
        'editor_name': editorName,
        'timestamp': timestamp.toIso8601String(),
        'change_summary': changeSummary,
      };

  factory CommunityEditRecord.fromJson(Map<String, dynamic> json) {
    return CommunityEditRecord(
      editorId: json['editor_id'] as String? ?? '',
      editorName: json['editor_name'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
      changeSummary: json['change_summary'] as String? ?? '',
    );
  }
}

/// Community Post Model
class CommunityPostModel {
  final String id;
  final String title;
  final String description;
  final List<String> mediaUrls;
  final CommunityMediaType mediaType;
  final String authorId;
  final String authorName;
  final UserRole authorRole;
  final String? authorAvatarUrl;
  final CommunityCategory category;
  final CommunityAudienceType audienceType;
  final String? audienceReferenceId;
  final String? audienceReferenceName;
  final String language; // om, am, ar, en
  final DateTime createdAt;
  final DateTime? publishedAt;
  final DateTime? scheduledAt;
  final CommunityPostStatus status;
  final String? rejectionReason;
  final bool isPinned;
  final int viewCount;
  final Map<CommunityReactionType, int> reactionsCount;
  final CommunityReactionType? userReaction;
  final int commentsCount;
  final bool isSaved;
  final CommunityAchievementDetails? achievement;
  final List<CommunityEditRecord> editHistory;
  final bool isDemo;

  const CommunityPostModel({
    required this.id,
    required this.title,
    required this.description,
    this.mediaUrls = const [],
    this.mediaType = CommunityMediaType.textOnly,
    required this.authorId,
    required this.authorName,
    this.authorRole = UserRole.teacher,
    this.authorAvatarUrl,
    required this.category,
    this.audienceType = CommunityAudienceType.all,
    this.audienceReferenceId,
    this.audienceReferenceName,
    this.language = 'om',
    required this.createdAt,
    this.publishedAt,
    this.scheduledAt,
    this.status = CommunityPostStatus.published,
    this.rejectionReason,
    this.isPinned = false,
    this.viewCount = 0,
    this.reactionsCount = const {
      CommunityReactionType.like: 0,
      CommunityReactionType.love: 0,
      CommunityReactionType.support: 0,
      CommunityReactionType.celebrate: 0,
      CommunityReactionType.inspiring: 0,
    },
    this.userReaction,
    this.commentsCount = 0,
    this.isSaved = false,
    this.achievement,
    this.editHistory = const [],
    this.isDemo = true,
  });

  int get totalReactions =>
      reactionsCount.values.fold<int>(0, (sum, count) => sum + count);

  CommunityPostModel copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? mediaUrls,
    CommunityMediaType? mediaType,
    String? authorId,
    String? authorName,
    UserRole? authorRole,
    String? authorAvatarUrl,
    CommunityCategory? category,
    CommunityAudienceType? audienceType,
    String? audienceReferenceId,
    String? audienceReferenceName,
    String? language,
    DateTime? createdAt,
    DateTime? publishedAt,
    DateTime? scheduledAt,
    CommunityPostStatus? status,
    String? rejectionReason,
    bool? isPinned,
    int? viewCount,
    Map<CommunityReactionType, int>? reactionsCount,
    CommunityReactionType? userReaction,
    bool clearUserReaction = false,
    int? commentsCount,
    bool? isSaved,
    CommunityAchievementDetails? achievement,
    List<CommunityEditRecord>? editHistory,
    bool? isDemo,
  }) {
    return CommunityPostModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      mediaType: mediaType ?? this.mediaType,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorRole: authorRole ?? this.authorRole,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      category: category ?? this.category,
      audienceType: audienceType ?? this.audienceType,
      audienceReferenceId: audienceReferenceId ?? this.audienceReferenceId,
      audienceReferenceName: audienceReferenceName ?? this.audienceReferenceName,
      language: language ?? this.language,
      createdAt: createdAt ?? this.createdAt,
      publishedAt: publishedAt ?? this.publishedAt,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      isPinned: isPinned ?? this.isPinned,
      viewCount: viewCount ?? this.viewCount,
      reactionsCount: reactionsCount ?? this.reactionsCount,
      userReaction: clearUserReaction ? null : (userReaction ?? this.userReaction),
      commentsCount: commentsCount ?? this.commentsCount,
      isSaved: isSaved ?? this.isSaved,
      achievement: achievement ?? this.achievement,
      editHistory: editHistory ?? this.editHistory,
      isDemo: isDemo ?? this.isDemo,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'media_urls': mediaUrls,
        'media_type': mediaType.name,
        'author_id': authorId,
        'author_name': authorName,
        'author_role': authorRole.name,
        'author_avatar_url': authorAvatarUrl,
        'category': category.value,
        'audience_type': audienceType.name,
        'audience_reference_id': audienceReferenceId,
        'audience_reference_name': audienceReferenceName,
        'language': language,
        'created_at': createdAt.toIso8601String(),
        if (publishedAt != null) 'published_at': publishedAt!.toIso8601String(),
        if (scheduledAt != null) 'scheduled_at': scheduledAt!.toIso8601String(),
        'status': status.name,
        'rejection_reason': rejectionReason,
        'is_pinned': isPinned,
        'view_count': viewCount,
        'comments_count': commentsCount,
        'is_saved': isSaved,
        'achievement': achievement?.toJson(),
        'edit_history': editHistory.map((e) => e.toJson()).toList(),
        'is_demo': isDemo,
      };

  factory CommunityPostModel.fromJson(Map<String, dynamic> json) {
    final Map<CommunityReactionType, int> counts = {
      CommunityReactionType.like: 0,
      CommunityReactionType.love: 0,
      CommunityReactionType.support: 0,
      CommunityReactionType.celebrate: 0,
      CommunityReactionType.inspiring: 0,
    };
    if (json['reactions_count'] is Map) {
      final map = json['reactions_count'] as Map;
      map.forEach((k, v) {
        final r = CommunityReactionTypeExtension.fromString(k.toString());
        counts[r] = (v as num?)?.toInt() ?? 0;
      });
    }

    return CommunityPostModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      mediaUrls: (json['media_urls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      mediaType: CommunityMediaType.values.firstWhere(
        (e) => e.name == json['media_type'],
        orElse: () => CommunityMediaType.textOnly,
      ),
      authorId: json['author_id']?.toString() ?? '',
      authorName: json['author_name'] as String? ?? '',
      authorRole: UserRole.values.firstWhere(
        (e) => e.name == json['author_role'],
        orElse: () => UserRole.teacher,
      ),
      authorAvatarUrl: json['author_avatar_url'] as String?,
      category: CommunityCategoryExtension.fromString(json['category'] as String?),
      audienceType: CommunityAudienceType.values.firstWhere(
        (e) => e.name == json['audience_type'],
        orElse: () => CommunityAudienceType.all,
      ),
      audienceReferenceId: json['audience_reference_id']?.toString(),
      audienceReferenceName: json['audience_reference_name'] as String?,
      language: json['language'] as String? ?? 'om',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'] as String)
          : null,
      scheduledAt: json['scheduled_at'] != null
          ? DateTime.tryParse(json['scheduled_at'] as String)
          : null,
      status: CommunityPostStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => CommunityPostStatus.published,
      ),
      rejectionReason: json['rejection_reason'] as String?,
      isPinned: json['is_pinned'] as bool? ?? false,
      viewCount: (json['view_count'] as num?)?.toInt() ?? 0,
      reactionsCount: counts,
      userReaction: json['user_reaction'] != null
          ? CommunityReactionTypeExtension.fromString(json['user_reaction'] as String)
          : null,
      commentsCount: (json['comments_count'] as num?)?.toInt() ?? 0,
      isSaved: json['is_saved'] as bool? ?? false,
      achievement: json['achievement'] != null
          ? CommunityAchievementDetails.fromJson(
              json['achievement'] as Map<String, dynamic>,
            )
          : null,
      editHistory: (json['edit_history'] as List<dynamic>?)
              ?.map((e) => CommunityEditRecord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      isDemo: json['is_demo'] as bool? ?? true,
    );
  }
}
