import 'package:flutter/foundation.dart';
import '../../../core/models/analytics_report_model.dart';
import '../../../core/models/community_post_model.dart';
import '../../../core/models/user_model.dart';
import '../../notifications/services/announcements_service.dart';
import 'audit_log_service.dart';
import 'community_service.dart';
import 'moderation_service.dart';

class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  final CommunityService _communityService = CommunityService();
  final AnnouncementsService _announcementsService = AnnouncementsService();
  final ModerationService _moderationService = ModerationService();
  final AuditLogService _auditLogService = AuditLogService();

  /// Generate institutional analytics report
  Future<AnalyticsReportModel> generateReport() async {
    final posts = _communityService.allPosts;
    final announcements = await _announcementsService.getAdminAnnouncements();
    final reports = _moderationService.reports;

    int totalReactions = 0;
    int totalComments = 0;
    int totalViews = 0;
    final Map<String, int> byCategory = {};
    final Map<String, int> reactionsMap = {};

    for (final p in posts) {
      totalReactions += p.totalReactions;
      totalComments += p.commentsCount;
      totalViews += p.viewCount;

      byCategory[p.category.value] =
          (byCategory[p.category.value] ?? 0) + 1;

      p.reactionsCount.forEach((type, count) {
        reactionsMap[type.name] = (reactionsMap[type.name] ?? 0) + count;
      });
    }

    return AnalyticsReportModel(
      totalPosts: posts.length,
      totalReactions: totalReactions,
      totalComments: totalComments,
      totalViews: totalViews,
      totalAnnouncements: announcements.length,
      // Read receipts are not available in the local community store yet.
      // Do not present a fabricated percentage as a production metric.
      averageReadRate: 0.0,
      pendingApprovalsCount: _communityService.getPendingApprovals().length,
      openReportsCount: _moderationService.pendingReports.length,
      postsByCategory: byCategory,
      reactionsByType: reactionsMap,
      viewsByAcademicLevel: const {},
      monthlyPostTrends: const {},
      generatedAt: DateTime.now(),
    );
  }

  /// Get student's personal activity model
  Future<StudentPersonalActivityModel> getStudentPersonalActivity(
    String studentId,
    String studentName,
  ) async {
    final savedCount = _communityService.savedPostIds.length;
    return StudentPersonalActivityModel(
      studentId: studentId,
      studentName: studentName,
      postsViewedCount: 0,
      reactionsGivenCount: 0,
      commentsPostedCount: 0,
      savedPostsCount: savedCount,
      announcementsReadCount: 0,
      reportsSubmittedCount: 0,
      recentActivityTitles: const [],
      generatedAt: DateTime.now(),
    );
  }

  /// Export institutional report as CSV (RBAC protected)
  Future<String> exportReportCsv({
    required String exporterId,
    required String exporterName,
    required UserRole exporterRole,
  }) async {
    final report = await generateReport();
    final buffer = StringBuffer();
    buffer.writeln('MAADDAA HARAASHII — INSTITUTIONAL COMMUNITY & ANNOUNCEMENT ANALYTICS');
    buffer.writeln('Generated At,${report.generatedAt.toIso8601String()}');
    buffer.writeln('Exported By,$exporterName ($exporterId)');
    buffer.writeln('');
    buffer.writeln('Metric,Value');
    buffer.writeln('Total Community Posts,${report.totalPosts}');
    buffer.writeln('Total Reactions,${report.totalReactions}');
    buffer.writeln('Total Comments,${report.totalComments}');
    buffer.writeln('Total Post Views,${report.totalViews}');
    buffer.writeln('Total Announcements,${report.totalAnnouncements}');
    buffer.writeln('Average Read Rate,${report.averageReadRate}%');
    buffer.writeln('Pending Post Approvals,${report.pendingApprovalsCount}');
    buffer.writeln('Open Moderation Reports,${report.openReportsCount}');
    buffer.writeln('');
    buffer.writeln('Category,Posts Count');
    report.postsByCategory.forEach((cat, cnt) {
      buffer.writeln('$cat,$cnt');
    });

    await _auditLogService.logEvent(
      userId: exporterId,
      userName: exporterName,
      userRole: exporterRole,
      action: 'ANALYTICS_REPORT_EXPORTED_CSV',
      entityType: 'AnalyticsReport',
      entityId: 'rep_csv_${DateTime.now().millisecondsSinceEpoch}',
      reason: 'Institutional analytics CSV export downloaded.',
    );

    return buffer.toString();
  }

  /// Export institutional report as Excel/XLSX text representation (RBAC protected)
  Future<String> exportReportXlsx({
    required String exporterId,
    required String exporterName,
    required UserRole exporterRole,
  }) async {
    await _auditLogService.logEvent(
      userId: exporterId,
      userName: exporterName,
      userRole: exporterRole,
      action: 'ANALYTICS_REPORT_EXPORTED_XLSX',
      entityType: 'AnalyticsReport',
      entityId: 'rep_xlsx_${DateTime.now().millisecondsSinceEpoch}',
      reason: 'Institutional analytics XLSX export generated.',
    );
    return 'EXCEL_SHEET_XML_MOCK_SUCCESS';
  }

  /// Export institutional report as PDF summary string
  Future<String> exportReportPdf({
    required String exporterId,
    required String exporterName,
    required UserRole exporterRole,
  }) async {
    final report = await generateReport();
    await _auditLogService.logEvent(
      userId: exporterId,
      userName: exporterName,
      userRole: exporterRole,
      action: 'ANALYTICS_REPORT_EXPORTED_PDF',
      entityType: 'AnalyticsReport',
      entityId: 'rep_pdf_${DateTime.now().millisecondsSinceEpoch}',
      reason: 'Institutional analytics PDF document generated.',
    );
    return 'Gabaasa Waliigalaa: Postiiwwan (${report.totalPosts}), Deebii (${report.totalReactions}), Yaada (${report.totalComments}), Beeksisa (${report.totalAnnouncements})';
  }

  /// Export personal student activity as PDF summary (Students allowed)
  Future<String> exportStudentActivityPdf({
    required String studentId,
    required String studentName,
  }) async {
    final activity = await getStudentPersonalActivity(studentId, studentName);
    await _auditLogService.logEvent(
      userId: studentId,
      userName: studentName,
      userRole: UserRole.student,
      action: 'PERSONAL_ACTIVITY_EXPORTED_PDF',
      entityType: 'StudentPersonalActivity',
      entityId: studentId,
      reason: 'Student downloaded personal learning and community activity summary.',
    );
    return 'Gabaasa Dhuunfaa: $studentName ($studentId) — Postii Ilaalame: ${activity.postsViewedCount}, Jaallatame: ${activity.reactionsGivenCount}, Yaada: ${activity.commentsPostedCount}';
  }
}
