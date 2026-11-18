import '../../../core/config/supabase_config.dart';
import '../../../core/models/staff_permission_model.dart';
import '../../../core/models/user_model.dart';
import 'audit_log_service.dart';

class StaffPermissionService {
  static final StaffPermissionService _instance =
      StaffPermissionService._internal();
  factory StaffPermissionService() => _instance;
  StaffPermissionService._internal() {
    if (SupabaseConfig.demoDataEnabled) _initializeDemoStaff();
  }

  final AuditLogService _auditLogService = AuditLogService();
  final List<StaffMemberModel> _staffList = [];

  List<StaffMemberModel> get staffList => List.unmodifiable(_staffList);

  void _initializeDemoStaff() {
    if (_staffList.isNotEmpty) return;
    final now = DateTime.now();
    _staffList.addAll([
      StaffMemberModel(
        id: 'admin_001',
        fullName: 'Sheikh Dawid Mohammed Shune',
        phoneNumber: '+251911223344',
        role: UserRole.admin,
        isSuperAdmin: true,
        title: "Barsiisaa Ol'aanaa & Bulchaa Appii",
        email: 'admin@maaddaaharashii.edu',
        createdAt: now.subtract(const Duration(days: 180)),
        permissions: StaffPermission.values.toSet(),
      ),
      StaffMemberModel(
        id: 'teacher_01',
        fullName: 'Ustaz Kemal Ahmed',
        phoneNumber: '+251922334455',
        role: UserRole.teacher,
        isSuperAdmin: false,
        title: 'Barsiisaa Sadarkaa 1ffaa (Aqidah & Siiraa)',
        email: 'kemal@maaddaaharashii.edu',
        createdAt: now.subtract(const Duration(days: 90)),
        permissions: {
          StaffPermission.createCommunityPosts,
          StaffPermission.publishCommunityPostsDirectly,
          StaffPermission.createAnnouncements,
          StaffPermission.moderateComments,
          StaffPermission.viewAnalytics,
        },
      ),
      StaffMemberModel(
        id: 'teacher_02',
        fullName: 'Ustaz Fuad Ibrahim',
        phoneNumber: '+251933445566',
        role: UserRole.teacher,
        isSuperAdmin: false,
        title: 'Barsiisaa Sadarkaa 2ffaa (Fiqh & Tajweed)',
        email: 'fuad@maaddaaharashii.edu',
        createdAt: now.subtract(const Duration(days: 60)),
        permissions: {
          StaffPermission.createCommunityPosts, // Requires admin approval to publish
          StaffPermission.createAnnouncements,
          StaffPermission.moderateComments,
        },
      ),
      StaffMemberModel(
        id: 'teacher_03',
        fullName: 'Ustaz Hamza Nur',
        phoneNumber: '+251944556677',
        role: UserRole.teacher,
        isSuperAdmin: false,
        status: StaffAccountStatus.suspended,
        title: 'Barsiisaa Duraanii (Suspended for Review)',
        email: 'hamza@maaddaaharashii.edu',
        createdAt: now.subtract(const Duration(days: 120)),
        deactivatedAt: now.subtract(const Duration(days: 5)),
        deactivationReason: 'Hojiin yeroof dhaabbatee ilaallamaa jira.',
        permissions: {},
      ),
    ]);
  }

  /// Check whether a user has a specific permission
  bool hasPermission(String userId, StaffPermission permission) {
    if (!SupabaseConfig.demoDataEnabled) return false;
    final staff = _staffList.firstWhere(
      (s) => s.id == userId,
      orElse: () => StaffMemberModel(
        id: userId,
        fullName: '',
        phoneNumber: '',
        role: UserRole.student,
        createdAt: DateTime.now(),
      ),
    );
    return staff.hasPermission(permission);
  }

  /// Update permissions for a teacher (RBAC)
  Future<bool> updateTeacherPermissions({
    required String adminId,
    required String adminName,
    required String teacherId,
    required Set<StaffPermission> newPermissions,
    required String reason,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) return false;
    final index = _staffList.indexWhere((s) => s.id == teacherId);
    if (index == -1) return false;

    final oldPermissions = _staffList[index].permissions.map((e) => e.key).toList();
    _staffList[index] = _staffList[index].copyWith(permissions: newPermissions);

    await _auditLogService.logEvent(
      userId: adminId,
      userName: adminName,
      userRole: UserRole.admin,
      action: 'TEACHER_PERMISSION_UPDATED',
      entityType: 'StaffMember',
      entityId: teacherId,
      previousValue: oldPermissions.toString(),
      newValue: newPermissions.map((e) => e.key).toList().toString(),
      reason: reason,
    );

    return true;
  }

  /// Staff Account Lifecycle: Deactivate / Suspend account with immediate permission revocation
  Future<bool> setAccountStatus({
    required String adminId,
    required String adminName,
    required String teacherId,
    required StaffAccountStatus newStatus,
    required String reason,
    String? reassignDraftsToTeacherId,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) return false;
    final index = _staffList.indexWhere((s) => s.id == teacherId);
    if (index == -1) return false;

    final oldStatus = _staffList[index].status;
    _staffList[index] = _staffList[index].copyWith(
      status: newStatus,
      deactivatedAt: newStatus != StaffAccountStatus.active ? DateTime.now() : null,
      deactivationReason: newStatus != StaffAccountStatus.active ? reason : null,
      // If deactivating or suspending, instantly revoke active permissions
      permissions: newStatus != StaffAccountStatus.active ? {} : _staffList[index].permissions,
    );

    await _auditLogService.logEvent(
      userId: adminId,
      userName: adminName,
      userRole: UserRole.admin,
      action: 'STAFF_STATUS_CHANGED',
      entityType: 'StaffMember',
      entityId: teacherId,
      previousValue: oldStatus.name,
      newValue: newStatus.name,
      reason: '$reason. Reassigned to: ${reassignDraftsToTeacherId ?? "None"}',
    );

    return true;
  }
}
