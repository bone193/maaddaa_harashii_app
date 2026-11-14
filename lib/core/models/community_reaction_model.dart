import 'community_post_model.dart';

class CommunityReactionModel {
  final String id;
  final String postId;
  final String userId;
  final CommunityReactionType reactionType;
  final DateTime createdAt;

  const CommunityReactionModel({
    required this.id,
    required this.postId,
    required this.userId,
    required this.reactionType,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'post_id': postId,
        'user_id': userId,
        'reaction_type': reactionType.value,
        'created_at': createdAt.toIso8601String(),
      };

  factory CommunityReactionModel.fromJson(Map<String, dynamic> json) {
    return CommunityReactionModel(
      id: json['id']?.toString() ?? '',
      postId: json['post_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      reactionType: CommunityReactionTypeExtension.fromString(
        json['reaction_type'] as String?,
      ),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
