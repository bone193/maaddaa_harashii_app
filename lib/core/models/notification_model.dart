enum NotificationCategory {
  qaReply, // Q&A replies from teachers/admins
  learningMaterial, // New lessons, courses, reading material
  examMeeting, // Exam schedules, results, meetings
  payment, // Payment verification, subscription renewals
  announcement, // General institution announcements
  community, // Community posts, reactions, comments
  general, // Other system notifications
}

extension NotificationCategoryExtension on NotificationCategory {
  String get value {
    switch (this) {
      case NotificationCategory.qaReply:
        return 'qa_reply';
      case NotificationCategory.learningMaterial:
        return 'learning_material';
      case NotificationCategory.examMeeting:
        return 'exam_meeting';
      case NotificationCategory.payment:
        return 'payment';
      case NotificationCategory.announcement:
        return 'announcement';
      case NotificationCategory.community:
        return 'community';
      case NotificationCategory.general:
        return 'general';
    }
  }

  static NotificationCategory fromString(String? val) {
    switch (val) {
      case 'qa_reply':
        return NotificationCategory.qaReply;
      case 'learning_material':
        return NotificationCategory.learningMaterial;
      case 'exam_meeting':
        return NotificationCategory.examMeeting;
      case 'payment':
        return NotificationCategory.payment;
      case 'announcement':
        return NotificationCategory.announcement;
      case 'community':
        return NotificationCategory.community;
      default:
        return NotificationCategory.general;
    }
  }
}

class NotificationModel {
  final String id;
  final String recipientUserId;
  final String title;
  final String message;
  final NotificationCategory category;
  final String? relatedEntityType; // 'question', 'course', 'exam', 'payment', etc.
  final String? relatedEntityId;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;

  const NotificationModel({
    required this.id,
    required this.recipientUserId,
    required this.title,
    required this.message,
    required this.category,
    this.relatedEntityType,
    this.relatedEntityId,
    this.isRead = false,
    required this.createdAt,
    this.readAt,
  });

  NotificationModel copyWith({
    String? id,
    String? recipientUserId,
    String? title,
    String? message,
    NotificationCategory? category,
    String? relatedEntityType,
    String? relatedEntityId,
    bool? isRead,
    DateTime? createdAt,
    DateTime? readAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      recipientUserId: recipientUserId ?? this.recipientUserId,
      title: title ?? this.title,
      message: message ?? this.message,
      category: category ?? this.category,
      relatedEntityType: relatedEntityType ?? this.relatedEntityType,
      relatedEntityId: relatedEntityId ?? this.relatedEntityId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
    );
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id']?.toString() ?? '',
      recipientUserId: json['recipient_user_id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      category: NotificationCategoryExtension.fromString(
        json['category'] as String?,
      ),
      relatedEntityType: json['related_entity_type'] as String?,
      relatedEntityId: json['related_entity_id']?.toString(),
      isRead: json['is_read'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      readAt: json['read_at'] != null
          ? DateTime.tryParse(json['read_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipient_user_id': recipientUserId,
      'title': title,
      'message': message,
      'category': category.value,
      'related_entity_type': relatedEntityType,
      'related_entity_id': relatedEntityId,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      if (readAt != null) 'read_at': readAt!.toIso8601String(),
    };
  }
}
