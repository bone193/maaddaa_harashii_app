import 'package:flutter/foundation.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/community_report_model.dart';
import '../../../core/models/user_model.dart';
import 'audit_log_service.dart';

class ModerationService {
  static final ModerationService _instance = ModerationService._internal();
  factory ModerationService() => _instance;
  ModerationService._internal() {
    if (SupabaseConfig.demoDataEnabled) _initializeDemoReports();
  }

  final AuditLogService _auditLogService = AuditLogService();
  final List<CommunityReportModel> _reports = [];

  // Track disciplinary records: userId -> list of warnings or status
  final Map<String, List<String>> _userDisciplinaryRecords = {};
  final Set<String> _suspendedUserIds = {};

  List<CommunityReportModel> get reports =>
      SupabaseConfig.demoDataEnabled ? List.unmodifiable(_reports) : const [];
  List<CommunityReportModel> get pendingReports =>
      SupabaseConfig.demoDataEnabled
      ? _reports.where((r) => r.status == ReportStatus.pending).toList()
      : const [];

  void _initializeDemoReports() {
    if (_reports.isNotEmpty) return;
    final now = DateTime.now();
    _reports.addAll([
      CommunityReportModel(
        id: 'rep_01',
        contentId: 'comm_02',
        contentType: ReportContentType.comment,
        reporterId: 'student_002',
        reporterName: 'Hamza Kassim', // Protected, never shown to reported user
        reportedUserId: 'student_999',
        reportedUserName: 'Iyyasu Badhaadhaa',
        contentPreview: 'Yaada dantaa ala ta\'e...',
        category: ReportCategory.inappropriate,
        reason: 'Qabiyyee kabaja barnoota amantii hin malle qaba.',
        status: ReportStatus.pending,
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
      CommunityReportModel(
        id: 'rep_02',
        contentId: 'post_demo_spam',
        contentType: ReportContentType.post,
        reporterId: 'student_003',
        reporterName: 'Zeyneba Mohammed',
        reportedUserId: 'student_888',
        reportedUserName: 'Abdiisaa Tulluu',
        contentPreview: 'Daldala dhuunfaa beeksisuu...',
        category: ReportCategory.spam,
        reason: 'Bakka barnoota amantaa irratti daldala beeksisa.',
        status: ReportStatus.pending,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ]);
  }

  /// Submit a report on post or comment (Reporter identity protected)
  Future<bool> submitReport({
    required String contentId,
    required ReportContentType contentType,
    required String reporterId,
    required String reporterName,
    required String reportedUserId,
    required String reportedUserName,
    required String contentPreview,
    required ReportCategory category,
    required String reason,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) return false;
    final report = CommunityReportModel(
      id: 'rep_${DateTime.now().millisecondsSinceEpoch}',
      contentId: contentId,
      contentType: contentType,
      reporterId: reporterId,
      reporterName: reporterName,
      reportedUserId: reportedUserId,
      reportedUserName: reportedUserName,
      contentPreview: contentPreview,
      category: category,
      reason: reason,
      status: ReportStatus.pending,
      createdAt: DateTime.now(),
    );

    _reports.insert(0, report);

    await _auditLogService.logEvent(
      userId: reporterId,
      userName: reporterName,
      userRole: UserRole.student,
      action: 'CONTENT_REPORTED',
      entityType: contentType.name,
      entityId: contentId,
      reason: '${category.name}: $reason',
    );

    return true;
  }

  /// Resolve a report with progressive discipline (Warning, Suspension, Content Removal)
  Future<bool> resolveReport({
    required String reportId,
    required String moderatorId,
    required String moderatorName,
    required UserRole moderatorRole,
    required ModerationActionType action,
    required String notes,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) return false;
    final index = _reports.indexWhere((r) => r.id == reportId);
    if (index == -1) return false;

    final report = _reports[index];
    final updated = report.copyWith(
      status: action == ModerationActionType.dismiss
          ? ReportStatus.dismissed
          : ReportStatus.actionTaken,
      actionTaken: action,
      moderatorNotes: notes,
      reviewedAt: DateTime.now(),
      reviewedBy: moderatorName,
    );

    _reports[index] = updated;

    // Apply disciplinary action
    if (action == ModerationActionType.issueWarning) {
      _userDisciplinaryRecords.putIfAbsent(report.reportedUserId, () => []);
      _userDisciplinaryRecords[report.reportedUserId]!.add(
        'Akeekkachiisa: $notes (${DateTime.now().toIso8601String()})',
      );
    } else if (action == ModerationActionType.temporarySuspension ||
        action == ModerationActionType.permanentSuspension) {
      _suspendedUserIds.add(report.reportedUserId);
    }

    await _auditLogService.logEvent(
      userId: moderatorId,
      userName: moderatorName,
      userRole: moderatorRole,
      action: 'REPORT_RESOLVED_${action.name.toUpperCase()}',
      entityType: 'CommunityReport',
      entityId: reportId,
      previousValue: report.status.name,
      newValue: updated.status.name,
      reason: notes,
    );

    return true;
  }

  /// Student appeal submission
  Future<bool> submitAppeal({
    required String reportId,
    required String studentId,
    required String appealReason,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) return false;
    final index = _reports.indexWhere((r) => r.id == reportId);
    if (index == -1) return false;

    _reports[index] = _reports[index].copyWith(
      appealSubmitted: true,
      appealReason: appealReason,
      appealStatus: 'pending',
    );

    await _auditLogService.logEvent(
      userId: studentId,
      userName: 'Student ($studentId)',
      userRole: UserRole.student,
      action: 'APPEAL_SUBMITTED',
      entityType: 'CommunityReport',
      entityId: reportId,
      reason: appealReason,
    );

    return true;
  }

  /// Resolve student appeal (Senior Admin authority)
  Future<bool> resolveAppeal({
    required String reportId,
    required String adminId,
    required String adminName,
    required bool approveAppeal,
    required String adminNotes,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) return false;
    final index = _reports.indexWhere((r) => r.id == reportId);
    if (index == -1) return false;

    final report = _reports[index];
    _reports[index] = report.copyWith(
      appealStatus: approveAppeal ? 'approved' : 'rejected',
    );

    if (approveAppeal) {
      _suspendedUserIds.remove(report.reportedUserId);
    }

    await _auditLogService.logEvent(
      userId: adminId,
      userName: adminName,
      userRole: UserRole.admin,
      action: approveAppeal ? 'APPEAL_APPROVED' : 'APPEAL_REJECTED',
      entityType: 'CommunityReport',
      entityId: reportId,
      reason: adminNotes,
    );

    return true;
  }

  bool isUserSuspended(String userId) =>
      SupabaseConfig.demoDataEnabled && _suspendedUserIds.contains(userId);

  List<String> getUserWarnings(String userId) => SupabaseConfig.demoDataEnabled
      ? (_userDisciplinaryRecords[userId] ?? [])
      : const [];
}
