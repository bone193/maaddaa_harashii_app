class AnalyticsReportModel {
  final int totalPosts;
  final int totalReactions;
  final int totalComments;
  final int totalViews;
  final int totalAnnouncements;
  final double averageReadRate;
  final int pendingApprovalsCount;
  final int openReportsCount;
  final Map<String, int> postsByCategory;
  final Map<String, int> reactionsByType;
  final Map<String, int> viewsByAcademicLevel;
  final Map<String, int> monthlyPostTrends;
  final DateTime generatedAt;

  const AnalyticsReportModel({
    required this.totalPosts,
    required this.totalReactions,
    required this.totalComments,
    required this.totalViews,
    required this.totalAnnouncements,
    required this.averageReadRate,
    required this.pendingApprovalsCount,
    required this.openReportsCount,
    required this.postsByCategory,
    required this.reactionsByType,
    required this.viewsByAcademicLevel,
    required this.monthlyPostTrends,
    required this.generatedAt,
  });

  Map<String, dynamic> toJson() => {
        'total_posts': totalPosts,
        'total_reactions': totalReactions,
        'total_comments': totalComments,
        'total_views': totalViews,
        'total_announcements': totalAnnouncements,
        'average_read_rate': averageReadRate,
        'pending_approvals_count': pendingApprovalsCount,
        'open_reports_count': openReportsCount,
        'posts_by_category': postsByCategory,
        'reactions_by_type': reactionsByType,
        'views_by_academic_level': viewsByAcademicLevel,
        'monthly_post_trends': monthlyPostTrends,
        'generated_at': generatedAt.toIso8601String(),
      };
}

class StudentPersonalActivityModel {
  final String studentId;
  final String studentName;
  final int postsViewedCount;
  final int reactionsGivenCount;
  final int commentsPostedCount;
  final int savedPostsCount;
  final int announcementsReadCount;
  final int reportsSubmittedCount;
  final List<String> recentActivityTitles;
  final DateTime generatedAt;

  const StudentPersonalActivityModel({
    required this.studentId,
    required this.studentName,
    required this.postsViewedCount,
    required this.reactionsGivenCount,
    required this.commentsPostedCount,
    required this.savedPostsCount,
    required this.announcementsReadCount,
    required this.reportsSubmittedCount,
    required this.recentActivityTitles,
    required this.generatedAt,
  });
}
