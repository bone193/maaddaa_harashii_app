/// User Roles as defined in Document 1 (Section 4)
enum UserRole {
  visitor,
  student,
  teacher,
  admin,
}

/// Payment Status as defined in Document 1 & 4 & Task 3
enum SubscriptionStatus {
  none,
  pending,
  approved,
  rejected,
  expired,
}

class UserModel {
  final String id;
  final String fullName;
  final String phoneNumber;
  final UserRole role;
  final SubscriptionStatus subscriptionStatus;
  final DateTime? subscriptionExpiresAt;
  final String? profileImageUrl;
  final String studentIdNumber;
  final String? avatarPreset;

  UserModel({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.role,
    this.subscriptionStatus = SubscriptionStatus.none,
    this.subscriptionExpiresAt,
    this.profileImageUrl,
    this.studentIdNumber = 'MH-2026-0001',
    this.avatarPreset,
  });

  UserModel copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    UserRole? role,
    SubscriptionStatus? subscriptionStatus,
    DateTime? subscriptionExpiresAt,
    String? profileImageUrl,
    String? studentIdNumber,
    String? avatarPreset,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      subscriptionExpiresAt:
          subscriptionExpiresAt ?? this.subscriptionExpiresAt,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      studentIdNumber: studentIdNumber ?? this.studentIdNumber,
      avatarPreset: avatarPreset ?? this.avatarPreset,
    );
  }

  bool get isAdmin => role == UserRole.admin;
  bool get isStudent => role == UserRole.student;
  bool get isTeacher => role == UserRole.teacher;

  bool get isSubscribed {
    if (subscriptionStatus != SubscriptionStatus.approved) return false;
    if (subscriptionExpiresAt != null &&
        subscriptionExpiresAt!.isBefore(DateTime.now())) {
      return false;
    }
    return true;
  }

  bool get isPendingReview => subscriptionStatus == SubscriptionStatus.pending;
  bool get isRejected => subscriptionStatus == SubscriptionStatus.rejected;
  bool get isExpired {
    if (subscriptionStatus == SubscriptionStatus.expired) return true;
    if (subscriptionStatus == SubscriptionStatus.approved &&
        subscriptionExpiresAt != null &&
        subscriptionExpiresAt!.isBefore(DateTime.now())) {
      return true;
    }
    return false;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      role: _parseRole(json['role'] as String?),
      subscriptionStatus: parseSubStatus(json['subscriptionStatus'] as String?),
      subscriptionExpiresAt: json['subscriptionExpiresAt'] != null
          ? DateTime.tryParse(json['subscriptionExpiresAt'] as String)
          : null,
      profileImageUrl: json['profileImageUrl'] as String?,
      studentIdNumber: json['studentIdNumber'] as String? ??
          json['student_id_number'] as String? ??
          'MH-2026-0001',
      avatarPreset: json['avatarPreset'] as String? ??
          json['avatar_preset'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'role': role.name,
      'subscriptionStatus': subscriptionStatus.name,
      'subscriptionExpiresAt': subscriptionExpiresAt?.toIso8601String(),
      'profileImageUrl': profileImageUrl,
      'studentIdNumber': studentIdNumber,
      'avatarPreset': avatarPreset,
    };
  }

  static UserRole _parseRole(String? role) {
    switch (role?.toLowerCase()) {
      case 'student':
        return UserRole.student;
      case 'teacher':
        return UserRole.teacher;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.visitor;
    }
  }

  static SubscriptionStatus parseSubStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return SubscriptionStatus.pending;
      case 'approved':
        return SubscriptionStatus.approved;
      case 'rejected':
        return SubscriptionStatus.rejected;
      case 'expired':
        return SubscriptionStatus.expired;
      default:
        return SubscriptionStatus.none;
    }
  }
}
