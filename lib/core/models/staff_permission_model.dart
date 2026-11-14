import 'user_model.dart';

enum StaffPermission {
  createCommunityPosts,
  publishCommunityPostsDirectly,
  createAnnouncements,
  publishAnnouncementsDirectly,
  moderateComments,
  reviewReports,
  viewAnalytics,
  exportReports,
  manageTeacherPermissions,
  viewAuditLogs,
}

extension StaffPermissionExtension on StaffPermission {
  String get key {
    switch (this) {
      case StaffPermission.createCommunityPosts:
        return 'create_community_posts';
      case StaffPermission.publishCommunityPostsDirectly:
        return 'publish_community_posts_directly';
      case StaffPermission.createAnnouncements:
        return 'create_announcements';
      case StaffPermission.publishAnnouncementsDirectly:
        return 'publish_announcements_directly';
      case StaffPermission.moderateComments:
        return 'moderate_comments';
      case StaffPermission.reviewReports:
        return 'review_reports';
      case StaffPermission.viewAnalytics:
        return 'view_analytics';
      case StaffPermission.exportReports:
        return 'export_reports';
      case StaffPermission.manageTeacherPermissions:
        return 'manage_teacher_permissions';
      case StaffPermission.viewAuditLogs:
        return 'view_audit_logs';
    }
  }

  static StaffPermission fromString(String val) {
    return StaffPermission.values.firstWhere(
      (e) => e.key == val || e.name == val,
      orElse: () => StaffPermission.createCommunityPosts,
    );
  }
}

enum StaffAccountStatus {
  active,
  suspended,
  deactivated,
}

class StaffMemberModel {
  final String id;
  final String fullName;
  final String phoneNumber;
  final UserRole role; // teacher, admin, visitor
  final bool isSuperAdmin;
  final StaffAccountStatus status;
  final Set<StaffPermission> permissions;
  final String? email;
  final String? title;
  final DateTime createdAt;
  final DateTime? deactivatedAt;
  final String? deactivationReason;
  final String verificationStatus;

  const StaffMemberModel({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.role = UserRole.teacher,
    this.isSuperAdmin = false,
    this.status = StaffAccountStatus.active,
    this.permissions = const {},
    this.email,
    this.title,
    required this.createdAt,
    this.deactivatedAt,
    this.deactivationReason,
    this.verificationStatus = 'pending',
  });

  bool get isActive => status == StaffAccountStatus.active;

  bool hasPermission(StaffPermission perm) {
    if (!isActive) return false;
    if (isSuperAdmin || role == UserRole.admin) return true;
    return permissions.contains(perm);
  }

  StaffMemberModel copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    UserRole? role,
    bool? isSuperAdmin,
    StaffAccountStatus? status,
    Set<StaffPermission>? permissions,
    String? email,
    String? title,
    DateTime? createdAt,
    DateTime? deactivatedAt,
    String? deactivationReason,
    String? verificationStatus,
  }) {
    return StaffMemberModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      isSuperAdmin: isSuperAdmin ?? this.isSuperAdmin,
      status: status ?? this.status,
      permissions: permissions ?? this.permissions,
      email: email ?? this.email,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      deactivatedAt: deactivatedAt ?? this.deactivatedAt,
      deactivationReason: deactivationReason ?? this.deactivationReason,
      verificationStatus: verificationStatus ?? this.verificationStatus,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'phone_number': phoneNumber,
        'role': role.name,
        'is_super_admin': isSuperAdmin,
        'status': status.name,
        'permissions': permissions.map((e) => e.key).toList(),
        'email': email,
        'title': title,
        'created_at': createdAt.toIso8601String(),
        if (deactivatedAt != null)
          'deactivated_at': deactivatedAt!.toIso8601String(),
        'deactivation_reason': deactivationReason,
        'verification_status': verificationStatus,
      };

  factory StaffMemberModel.fromJson(Map<String, dynamic> json) {
    final perms = (json['permissions'] as List<dynamic>?)
            ?.map((e) => StaffPermissionExtension.fromString(e.toString()))
            .toSet() ??
        <StaffPermission>{};

    return StaffMemberModel(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => UserRole.teacher,
      ),
      isSuperAdmin: json['is_super_admin'] as bool? ?? false,
      status: StaffAccountStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => StaffAccountStatus.active,
      ),
      permissions: perms,
      email: json['email'] as String?,
      title: json['title'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      deactivatedAt: json['deactivated_at'] != null
          ? DateTime.tryParse(json['deactivated_at'] as String)
          : null,
      deactivationReason: json['deactivation_reason'] as String?,
      verificationStatus: json['verification_status'] as String? ?? 'pending',
    );
  }
}
