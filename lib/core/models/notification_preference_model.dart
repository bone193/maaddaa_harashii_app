class NotificationPreferenceModel {
  final String id;
  final String userId;
  final String category;
  final bool isEnabled;
  final DateTime? updatedAt;

  const NotificationPreferenceModel({
    required this.id,
    required this.userId,
    required this.category,
    this.isEnabled = true,
    this.updatedAt,
  });

  factory NotificationPreferenceModel.fromJson(Map<String, dynamic> json) {
    return NotificationPreferenceModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      category: json['category'] as String? ?? 'general',
      isEnabled: json['is_enabled'] as bool? ?? true,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'category': category,
      'is_enabled': isEnabled,
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }
}
