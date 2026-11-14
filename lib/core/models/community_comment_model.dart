import 'user_model.dart';

class CommunityCommentModel {
  final String id;
  final String postId;
  final String userId;
  final String userName;
  final UserRole userRole;
  final String? userAvatarUrl;
  final String content;
  final DateTime createdAt;
  final bool isEdited;
  final DateTime? editedAt;
  final bool isDeleted;
  final bool isModerated;

  const CommunityCommentModel({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    this.userRole = UserRole.student,
    this.userAvatarUrl,
    required this.content,
    required this.createdAt,
    this.isEdited = false,
    this.editedAt,
    this.isDeleted = false,
    this.isModerated = false,
  });

  CommunityCommentModel copyWith({
    String? id,
    String? postId,
    String? userId,
    String? userName,
    UserRole? userRole,
    String? userAvatarUrl,
    String? content,
    DateTime? createdAt,
    bool? isEdited,
    DateTime? editedAt,
    bool? isDeleted,
    bool? isModerated,
  }) {
    return CommunityCommentModel(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userRole: userRole ?? this.userRole,
      userAvatarUrl: userAvatarUrl ?? this.userAvatarUrl,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      isEdited: isEdited ?? this.isEdited,
      editedAt: editedAt ?? this.editedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      isModerated: isModerated ?? this.isModerated,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'post_id': postId,
        'user_id': userId,
        'user_name': userName,
        'user_role': userRole.name,
        'user_avatar_url': userAvatarUrl,
        'content': content,
        'created_at': createdAt.toIso8601String(),
        'is_edited': isEdited,
        if (editedAt != null) 'edited_at': editedAt!.toIso8601String(),
        'is_deleted': isDeleted,
        'is_moderated': isModerated,
      };

  factory CommunityCommentModel.fromJson(Map<String, dynamic> json) {
    return CommunityCommentModel(
      id: json['id']?.toString() ?? '',
      postId: json['post_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      userName: json['user_name'] as String? ?? '',
      userRole: UserRole.values.firstWhere(
        (e) => e.name == json['user_role'],
        orElse: () => UserRole.student,
      ),
      userAvatarUrl: json['user_avatar_url'] as String?,
      content: json['content'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      isEdited: json['is_edited'] as bool? ?? false,
      editedAt: json['edited_at'] != null
          ? DateTime.tryParse(json['edited_at'] as String)
          : null,
      isDeleted: json['is_deleted'] as bool? ?? false,
      isModerated: json['is_moderated'] as bool? ?? false,
    );
  }
}
