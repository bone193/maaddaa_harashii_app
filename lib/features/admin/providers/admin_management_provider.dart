import 'package:flutter/material.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/models/analytics_report_model.dart';
import '../../../core/models/announcement_model.dart';
import '../../../core/models/announcement_read_model.dart';
import '../../../core/models/audit_log_model.dart';
import '../../../core/models/community_post_model.dart';
import '../../../core/models/community_report_model.dart';
import '../../../core/models/staff_permission_model.dart';
import '../../../core/models/user_model.dart';
import '../../community/services/analytics_service.dart';
import '../../community/services/audit_log_service.dart';
import '../../community/services/community_service.dart';
import '../../community/services/moderation_service.dart';
import '../../community/services/staff_permission_service.dart';
import '../../notifications/services/announcements_service.dart';
import '../models/admin_overview_model.dart';
import '../services/admin_overview_service.dart';
import '../services/teacher_admin_service.dart';

class AdminManagementProvider with ChangeNotifier {
  final CommunityService _communityService = CommunityService();
  final AnnouncementsService _announcementsService = AnnouncementsService();
  final StaffPermissionService _staffService = StaffPermissionService();
  final ModerationService _moderationService = ModerationService();
  final AnalyticsService _analyticsService = AnalyticsService();
  final AuditLogService _auditLogService = AuditLogService();
  final AdminOverviewService _overviewService = AdminOverviewService();
  final TeacherAdminService _teacherAdminService = TeacherAdminService();

  bool _isLoading = false;
  AnalyticsReportModel? _analyticsReport;
  List<AnnouncementModel> _announcements = [];
  List<AuditLogModel> _auditLogs = [];
  AdminOverviewModel? _overview;
  List<StaffMemberModel>? _cloudStaff;

  bool get isLoading => _isLoading;
  AnalyticsReportModel? get analyticsReport => _analyticsReport;
  List<AnnouncementModel> get announcements => _announcements;
  List<AuditLogModel> get auditLogs => _auditLogs;
  AdminOverviewModel? get overview => _overview;

  List<CommunityPostModel> get pendingCommunityApprovals =>
      _localDataAllowed ? _communityService.getPendingApprovals() : const [];

  List<CommunityPostModel> get allCommunityPosts =>
      _localDataAllowed ? _communityService.allPosts : const [];

  bool get _localDataAllowed =>
      SupabaseConfig.demoDataEnabled || SupabaseConfig.isBackendReady;

  List<StaffMemberModel> get staffList =>
      _cloudStaff ?? (SupabaseConfig.demoDataEnabled ? _staffService.staffList : const []);

  List<CommunityReportModel> get pendingReports =>
      _localDataAllowed ? _moderationService.pendingReports : const [];

  List<CommunityReportModel> get allReports =>
      _localDataAllowed ? _moderationService.reports : const [];

  /// Load all admin data
  Future<void> loadDashboardData() async {
    _isLoading = true;
    notifyListeners();

    if (!_localDataAllowed) {
      _announcements = [];
      _overview = null;
      _cloudStaff = null;
      _analyticsReport = null;
      _auditLogs = [];
      _isLoading = false;
      notifyListeners();
      return;
    }

    _announcements = await _announcementsService.getAdminAnnouncements();
    _overview = await _overviewService.load();
    _cloudStaff = await _teacherAdminService.fetchTeachers();
    _analyticsReport = await _analyticsService.generateReport();
    _auditLogs = _auditLogService.logs;

    _isLoading = false;
    notifyListeners();
  }

  // --- 1. COMMUNITY MANAGEMENT ---

  Future<bool> approveCommunityPost({
    required String postId,
    required String adminId,
    required String adminName,
    required UserRole adminRole,
    String? notes,
  }) async {
    if (!_localDataAllowed) return false;
    final success = await _communityService.approvePost(
      postId: postId,
      approverId: adminId,
      approverName: adminName,
      approverRole: adminRole,
      notes: notes,
    );
    if (success) {
      await loadDashboardData();
    }
    return success;
  }

  Future<bool> rejectCommunityPost({
    required String postId,
    required String adminId,
    required String adminName,
    required UserRole adminRole,
    required String reason,
  }) async {
    if (!_localDataAllowed) return false;
    final success = await _communityService.rejectPost(
      postId: postId,
      reviewerId: adminId,
      reviewerName: adminName,
      reviewerRole: adminRole,
      rejectionReason: reason,
    );
    if (success) {
      await loadDashboardData();
    }
    return success;
  }

  Future<bool> togglePinPost({
    required String postId,
    required String adminId,
    required String adminName,
  }) async {
    if (!_localDataAllowed) return false;
    final res = await _communityService.togglePinPost(
      postId: postId,
      adminId: adminId,
      adminName: adminName,
    );
    notifyListeners();
    return res;
  }

  Future<bool> removePost({
    required String postId,
    required String adminId,
    required String adminName,
    required String reason,
  }) async {
    if (!_localDataAllowed) return false;
    final res = await _communityService.removePost(
      postId: postId,
      adminId: adminId,
      adminName: adminName,
      reason: reason,
    );
    if (res) notifyListeners();
    return res;
  }

  // --- 2. ANNOUNCEMENT MANAGEMENT & READ TRACKING ---

  Future<AnnouncementModel?> createAnnouncement({
    required String title,
    required String message,
    required String adminUserId,
    AnnouncementAudienceType audienceType = AnnouncementAudienceType.all,
    String? audienceReferenceId,
    String? audienceReferenceName,
    AnnouncementStatus status = AnnouncementStatus.draft,
    DateTime? scheduledAt,
    DateTime? expiresAt,
    bool requiresAcknowledgement = false,
    DateTime? acknowledgementDeadline,
  }) async {
    if (!_localDataAllowed) return null;
    final result = await _announcementsService.createAnnouncement(
      title: title,
      message: message,
      adminUserId: adminUserId,
      audienceType: audienceType,
      audienceReferenceId: audienceReferenceId,
      audienceReferenceName: audienceReferenceName,
      status: status,
      scheduledAt: scheduledAt,
    );
    if (result != null) {
      await loadDashboardData();
    }
    return result;
  }

  Future<bool> archiveAnnouncement(String id) async {
    if (!_localDataAllowed) return false;
    final res = await _announcementsService.archiveAnnouncement(id);
    if (res) await loadDashboardData();
    return res;
  }

  Future<bool> reactivateAnnouncement(String id) async {
    if (!_localDataAllowed) return false;
    final res = await _announcementsService.reactivateAnnouncement(id);
    if (res) await loadDashboardData();
    return res;
  }

  List<AnnouncementReadRecord> getAnnouncementReadRecords(String announcementId) {
    if (!_localDataAllowed) return const [];
    return _announcementsService.getReadRecords(announcementId);
  }

  // --- 3. STAFF PERMISSIONS (RBAC) & LIFECYCLE ---

  Future<bool> updateTeacherPermissions({
    required String adminId,
    required String adminName,
    required String teacherId,
    required Set<StaffPermission> newPermissions,
    required String reason,
  }) async {
    if (!_localDataAllowed) return false;
    final res = _cloudStaff != null
        ? await _teacherAdminService.savePermissions(
            teacherId: teacherId,
            adminId: adminId,
            permissions: newPermissions,
          )
        : await _staffService.updateTeacherPermissions(
            adminId: adminId,
            adminName: adminName,
            teacherId: teacherId,
            newPermissions: newPermissions,
            reason: reason,
          );
    if (res) {
      if (_cloudStaff != null) _cloudStaff = await _teacherAdminService.fetchTeachers();
      notifyListeners();
    }
    return res;
  }

  Future<bool> setStaffAccountStatus({
    required String adminId,
    required String adminName,
    required String teacherId,
    required StaffAccountStatus newStatus,
    required String reason,
    String? reassignDraftsToTeacherId,
  }) async {
    if (!_localDataAllowed) return false;
    final res = _cloudStaff != null
        ? await _teacherAdminService.setAccountStatus(
            teacherId: teacherId,
            adminId: adminId,
            status: newStatus,
            reason: reason,
          )
        : await _staffService.setAccountStatus(
            adminId: adminId,
            adminName: adminName,
            teacherId: teacherId,
            newStatus: newStatus,
            reason: reason,
            reassignDraftsToTeacherId: reassignDraftsToTeacherId,
          );
    if (res) {
      if (_cloudStaff != null) _cloudStaff = await _teacherAdminService.fetchTeachers();
      notifyListeners();
    }
    return res;
  }

  Future<bool> setTeacherVerification({
    required String teacherId,
    required String adminId,
    required String status,
    String? reason,
  }) async {
    if (!_localDataAllowed || _cloudStaff == null) return false;
    final result = await _teacherAdminService.setVerification(
      teacherId: teacherId,
      adminId: adminId,
      status: status,
      reason: reason,
    );
    if (result) {
      _cloudStaff = await _teacherAdminService.fetchTeachers();
      notifyListeners();
    }
    return result;
  }

  Future<bool> assignTeacherToCourse({
    required String teacherId,
    required String courseId,
    required String adminId,
  }) async {
    if (!_localDataAllowed || _cloudStaff == null) return false;
    return _teacherAdminService.assignCourse(
      teacherId: teacherId,
      courseId: courseId,
      adminId: adminId,
    );
  }

  Future<List<Map<String, String>>?> fetchAssignableCourses() {
    return _teacherAdminService.fetchCourses();
  }

  // --- 4. MODERATION & REPORTS ---

  Future<bool> resolveReport({
    required String reportId,
    required String moderatorId,
    required String moderatorName,
    required UserRole moderatorRole,
    required ModerationActionType action,
    required String notes,
  }) async {
    if (!_localDataAllowed) return false;
    final res = await _moderationService.resolveReport(
      reportId: reportId,
      moderatorId: moderatorId,
      moderatorName: moderatorName,
      moderatorRole: moderatorRole,
      action: action,
      notes: notes,
    );
    if (res) {
      await loadDashboardData();
    }
    return res;
  }

  Future<bool> resolveAppeal({
    required String reportId,
    required String adminId,
    required String adminName,
    required bool approveAppeal,
    required String adminNotes,
  }) async {
    if (!_localDataAllowed) return false;
    final res = await _moderationService.resolveAppeal(
      reportId: reportId,
      adminId: adminId,
      adminName: adminName,
      approveAppeal: approveAppeal,
      adminNotes: adminNotes,
    );
    if (res) notifyListeners();
    return res;
  }

  // --- 5. ANALYTICS & EXPORTS ---

  Future<String> exportReportCsv({
    required String exporterId,
    required String exporterName,
    required UserRole exporterRole,
  }) async {
    if (!_localDataAllowed) return '';
    return _analyticsService.exportReportCsv(
      exporterId: exporterId,
      exporterName: exporterName,
      exporterRole: exporterRole,
    );
  }

  Future<String> exportReportPdf({
    required String exporterId,
    required String exporterName,
    required UserRole exporterRole,
  }) async {
    if (!_localDataAllowed) return '';
    return _analyticsService.exportReportPdf(
      exporterId: exporterId,
      exporterName: exporterName,
      exporterRole: exporterRole,
    );
  }

  Future<String> exportReportXlsx({
    required String exporterId,
    required String exporterName,
    required UserRole exporterRole,
  }) async {
    if (!_localDataAllowed) return '';
    return _analyticsService.exportReportXlsx(
      exporterId: exporterId,
      exporterName: exporterName,
      exporterRole: exporterRole,
    );
  }

  // --- 6. AUDIT LOGS ---

  void filterAuditLogs({
    String? actionFilter,
    String? entityTypeFilter,
    String? searchQuery,
  }) {
    if (!_localDataAllowed) {
      _auditLogs = [];
      notifyListeners();
      return;
    }
    _auditLogs = _auditLogService.getFilteredLogs(
      actionFilter: actionFilter,
      entityTypeFilter: entityTypeFilter,
      searchQuery: searchQuery,
    );
    notifyListeners();
  }
}
