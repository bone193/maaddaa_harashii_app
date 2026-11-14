class UserDeviceTokenModel {
  final String id;
  final String userId;
  final String deviceToken;
  final String platform;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const UserDeviceTokenModel({
    required this.id,
    required this.userId,
    required this.deviceToken,
    required this.platform,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  factory UserDeviceTokenModel.fromJson(Map<String, dynamic> json) {
    return UserDeviceTokenModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      deviceToken: json['device_token'] as String? ?? '',
      platform: json['platform'] as String? ?? 'android',
      isActive: json['is_active'] as bool? ?? true,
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
      'user_id': userId,
      'device_token': deviceToken,
      'platform': platform,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }
}
