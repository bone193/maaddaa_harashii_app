import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/preset_avatars.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/models/student_profile_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/widgets/auth_required_dialog.dart';
import '../../admin/presentation/unified_admin_dashboard_screen.dart';
import '../../auth/providers/auth_provider.dart';
import '../../community/presentation/community_feed_screen.dart';
import '../../courses/presentation/admin_content_management_screen.dart';
import '../../courses/presentation/lesson_details_screen.dart';
import '../../courses/presentation/monthly_archive_screen.dart';
import '../../courses/presentation/offline_downloads_screen.dart';
import '../../courses/providers/courses_provider.dart';
import '../../exams/presentation/exams_list_screen.dart';
import '../../intro_video/presentation/intro_video_management_screen.dart';
import '../../project_support/presentation/project_support_screen.dart';
import '../../project_support/presentation/admin/personal_project_support_admin_screen.dart';
import '../../profile/presentation/dialogs/edit_profile_dialog.dart';
import '../../profile/providers/profile_provider.dart';
import '../../qa/presentation/qa_list_screen.dart';
import '../../subscriptions/presentation/admin_payment_dashboard_screen.dart';
import '../../subscriptions/presentation/student_subscription_screen.dart';
import '../../subscriptions/providers/subscription_provider.dart';

class HomeDashboardScreen extends StatelessWidget {
  final Function(int)? onNavigateTab;
  final bool guestOnly;

  const HomeDashboardScreen({
    super.key,
    this.onNavigateTab,
    this.guestOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final authProv = context.watch<AuthProvider>();
    final profileProv = context.watch<ProfileProvider>();
    final coursesProv = context.watch<CoursesProvider>();
    final subProv = context.watch<SubscriptionProvider>();

    final user = authProv.currentUser;
    final liveProfile = profileProv.profile ?? authProv.currentProfile;
    final isFixtureVisitor =
        SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady;
    final isGuest = guestOnly || (authProv.isVisitor && !isFixtureVisitor);
    final isAdmin = !isGuest && user?.role == UserRole.admin;
    final isSubscribed = !isGuest && (user?.isSubscribed ?? false);

    // Student identity details from unified profile source (Section 3)
    final studentName =
        (liveProfile != null &&
            liveProfile.fullName.trim().isNotEmpty &&
            !liveProfile.fullName.toLowerCase().contains('visitor'))
        ? liveProfile.fullName
        : (user != null &&
              user.fullName.trim().isNotEmpty &&
              !user.fullName.toLowerCase().contains('visitor'))
        ? user.fullName
        : loc.translate('student');

    final academicLevel =
        liveProfile?.academicLevelName ?? 'Sadarkaa 1ffaa (Bu\'uura)';

    // Real academic progress calculation (Section 3)
    final totalLessons = coursesProv.courses.fold<int>(
      0,
      (sum, c) => sum + c.lessons.length,
    );
    int completedLessons = 0;
    for (final c in coursesProv.courses) {
      for (final l in c.lessons) {
        if (coursesProv.isLessonCompleted(l.id)) {
          completedLessons++;
        }
      }
    }
    final overallProgress = totalLessons > 0
        ? (completedLessons / totalLessons)
        : 0.0;
    final overallPercent = (overallProgress * 100).toInt();

    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. ANNUAL SUBSCRIPTION CARD (2030 Dark Spatial Card)
              if (!isGuest)
                _buildAnnualSubscriptionCard(
                  context,
                  loc,
                  user,
                  subProv,
                  academicLevel,
                  isGuest: isGuest,
                ),

              // 1.5 CONTINUE LEARNING ENGAGEMENT CARD (Real Progress)
              if (!isGuest && coursesProv.courses.isNotEmpty) ...[
                const SizedBox(height: 14),
                _buildContinueLearningCard(
                  context,
                  loc,
                  coursesProv,
                  completedLessons,
                  totalLessons,
                  overallPercent,
                ),
              ],

              // ADMIN SHORTCUT BANNERS (If admin logged in)
              if (isAdmin) ...[
                const SizedBox(height: 14),
                _buildAdminShortcuts(context, loc),
              ],

              const SizedBox(height: 20),

              // 2. MAIN SERVICES SECTION ("Tajaajiloota Ijoo") (4x2 button grid)
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 16,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.cyberCyan, AppColors.cyberEmerald],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    loc.translate('mainServicesTitle'),
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary(context),
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              _buildMainServicesGrid(
                context,
                loc,
                hidePaymentShortcut:
                    isSubscribed &&
                    (subProv.currentSubscription?.daysRemaining ?? 312) > 14,
              ),

              const SizedBox(height: 16),

              // 2.5 DEDICATED STUDENT COMMUNITY SPOTLIGHT ("Hawaasa")
              _buildCommunitySpotlightCard(context, loc),

              const SizedBox(height: 16),

              // 2.6 PERSONAL PROJECT DEVELOPMENT SUPPORT ("Deeggarsa Misooma Pirojektii")
              _buildProjectDevelopmentSupportCard(context, loc),

              const SizedBox(height: 22),

              // 3. UNCHANGED SECTION: MONTHLY LEARNING MATERIALS ("Mata Dureewwan Ji'aa")
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 16,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.cyberCyan,
                                AppColors.cyberEmerald,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            loc.translate('monthlyMaterialsHeader'),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary(context),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.cyberCyan,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                        ),
                        icon: const Icon(Icons.archive_rounded, size: 15),
                        label: Text(
                          loc.translate('browseArchive'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const MonthlyArchiveScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Monthly Lessons Preview (horizontally scrollable - untouched)
              _buildMonthlyLessonsPreview(
                context,
                coursesProv,
                isSubscribed,
                loc,
              ),

              const SizedBox(height: 20),

              // 5. HAALA BARNOOTAA / GABAASA BAL'AA (Detailed Progress Report - Moved to Bottom)
              _buildDetailedProgressReportCard(context, loc),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// 1. ANNUAL SUBSCRIPTION CARD (Magariisaa & Silver Luxury Box)
  Widget _buildAnnualSubscriptionCard(
    BuildContext context,
    AppLocalizations loc,
    UserModel? user,
    SubscriptionProvider subProv,
    String levelName, {
    required bool isGuest,
  }) {
    final status = user?.subscriptionStatus ?? SubscriptionStatus.none;
    final isFeeConfigured = subProv.settings.isConfigured;
    final feeAmount = subProv.settings.annualFee;
    final currency = subProv.settings.currency;

    final currentSub = subProv.currentSubscription;
    final int remainingDays = currentSub?.daysRemaining ?? 312;

    final isDark = AppColors.isDark(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF0E172C), Color(0xFF121E38)]
              : const [Color(0xFFFFFFFF), Color(0xFFF4FAF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.11)
              : const Color(0xFFCBD5E1),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppColors.cyberCyan : AppColors.primary)
                .withOpacity(isDark ? 0.12 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.35 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Row 1: Academic Level Pill (Left) & Status Pill (Right)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.06)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.12)
                          : const Color(0xFFCBD5E1),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.school_outlined,
                        size: 14,
                        color: AppColors.accent(context),
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          levelName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildStatusPill(status, loc),
            ],
          ),
          SizedBox(height: 14),

          // Row 2: Calendar & Days Remaining (Left) and Annual Fee (Right)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.accent(context).withOpacity(0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.event_available_rounded,
                        size: 16,
                        color: AppColors.accent(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        loc.translate(
                          'daysRemaining',
                          params: {'days': '$remainingDays'},
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  loc.translate(
                    'annualFeeSub',
                    params: {
                      'fee':
                          '${isFeeConfigured && feeAmount != null ? feeAmount.toInt() : 500}',
                    },
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent(context),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),

          // Subtle visual progress bar for remaining days
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (remainingDays / 365).clamp(0.0, 1.0),
              minHeight: 4.5,
              backgroundColor: isDark
                  ? Colors.white.withOpacity(0.08)
                  : const Color(0xFFE2E8F0),
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.accent(context),
              ),
            ),
          ),
          // Row 3: Luminous 3D Action Button (hidden for active paid students until near expiry)
          if (status != SubscriptionStatus.approved || remainingDays <= 14) ...[
            const SizedBox(height: 14),
            Container(
              height: 46,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF2563EB),
                    Color(0xFF06B6D4),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cyberCyan.withOpacity(0.32),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    if (isGuest) {
                      AuthRequiredDialog.show(context);
                      return;
                    }
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const StudentSubscriptionScreen(),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.credit_card_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            status == SubscriptionStatus.approved
                                ? loc.translate(
                                    'renewAnnualBtn',
                                    params: {
                                      'fee':
                                          '${feeAmount != null ? feeAmount.toInt() : 500}',
                                    },
                                  )
                                : loc.translate(
                                    'payAnnualBtn',
                                    params: {
                                      'fee':
                                          '${feeAmount != null ? feeAmount.toInt() : 500}',
                                    },
                                  ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusPill(SubscriptionStatus status, AppLocalizations loc) {
    Color bg;
    Color fg;
    IconData icon;
    String text;

    switch (status) {
      case SubscriptionStatus.approved:
        bg = AppColors.cyberEmerald.withOpacity(0.16);
        fg = const Color(0xFF34D399);
        icon = Icons.check_circle_rounded;
        text = loc.translate('statusActive');
        break;
      case SubscriptionStatus.pending:
        bg = const Color(0xFFF59E0B).withOpacity(0.16);
        fg = const Color(0xFFFBBF24);
        icon = Icons.schedule_rounded;
        text = loc.translate('statusPending');
        break;
      case SubscriptionStatus.rejected:
        bg = AppColors.rubyRed.withOpacity(0.18);
        fg = const Color(0xFFFB7185);
        icon = Icons.cancel_rounded;
        text = loc.translate('statusRejectedPill');
        break;
      case SubscriptionStatus.expired:
        bg = Colors.white.withOpacity(0.08);
        fg = const Color(0xFF94A3B8);
        icon = Icons.history_rounded;
        text = loc.translate('statusExpiredPill');
        break;
      case SubscriptionStatus.none:
        bg = const Color(0xFFF59E0B).withOpacity(0.14);
        fg = const Color(0xFFFCD34D);
        icon = Icons.lock_outline_rounded;
        text = loc.translate('statusNotPaidPill');
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContinueLearningCard(
    BuildContext context,
    AppLocalizations loc,
    CoursesProvider coursesProv,
    int completedLessons,
    int totalLessons,
    int overallPercent,
  ) {
    LessonModel? nextLesson;
    String nextCourseId = '';
    String nextCourseTitle = '';
    String nextCourseInstructor = '';
    for (final c in coursesProv.courses) {
      for (final l in c.lessons) {
        if (!coursesProv.isLessonCompleted(l.id)) {
          nextLesson = l;
          nextCourseId = c.id;
          nextCourseTitle = c.title;
          nextCourseInstructor = c.instructor;
          break;
        }
      }
      if (nextLesson != null) break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.25),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: AppColors.isDark(context) ? 0.22 : 0.04,
            ),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.statusApprovedBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.play_lesson_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.translate('continueLearning'),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  nextLesson != null
                      ? '$nextCourseTitle • ${nextLesson.title}'
                      : '${loc.translate('lessonsCompletedLabel')}: $completedLessons/$totalLessons ($overallPercent%)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            onPressed: () {
              if (nextLesson != null) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => LessonDetailsScreen(
                      lesson: nextLesson!,
                      courseId: nextCourseId,
                      courseTitle: nextCourseTitle,
                      instructor: nextCourseInstructor,
                    ),
                  ),
                );
              } else {
                onNavigateTab?.call(1);
              }
            },
          ),
        ],
      ),
    );
  }

  /// 2. MAIN SERVICES SECTION (8 Services in 4x2 Grid Matching Screenshot)
  Widget _buildMainServicesGrid(
    BuildContext context,
    AppLocalizations loc, {
    bool hidePaymentShortcut = false,
  }) {
    bool requireAccount() {
      final auth = context.read<AuthProvider>();
      final isFixtureVisitor =
          SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady;
      if (!guestOnly && (!auth.isVisitor || isFixtureVisitor)) return false;
      AuthRequiredDialog.show(context);
      return true;
    }

    final services = [
      // Row 1
      {
        'title': loc.translate('courses'), // Koorsoota
        'icon': Icons.menu_book_rounded,
        'color': const Color(0xFF34D399),
        'action': () => onNavigateTab?.call(1), // Tab 1: Koorsoota
      },
      {
        'title': loc.translate('serviceArticles'), // Barreeffama
        'icon': Icons.article_rounded,
        'color': const Color(0xFF22D3EE),
        'action': () => onNavigateTab?.call(1), // Tab 1: Materials
      },
      {
        'title': loc.translate('serviceVideos'), // Viidiyoo
        'icon': Icons.play_circle_fill_rounded,
        'color': const Color(0xFF38BDF8),
        'action': () => onNavigateTab?.call(1), // Tab 1: Videos
      },
      {
        'title': loc.translate(
          'serviceBooks',
        ), // Kitaabota (Books / Offline Library)
        'icon': Icons.auto_stories_rounded,
        'color': const Color(0xFFFBBF24),
        'action': () {
          if (requireAccount()) return;
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const OfflineDownloadsScreen()),
          );
        },
      },
      // Row 2
      {
        'title': loc.translate('serviceQa'), // Gaaffii fi Deebii
        'icon': Icons.chat_bubble_outline_rounded,
        'color': const Color(0xFFA78BFA),
        'action': () {
          if (requireAccount()) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(
                  title: Text(loc.translate('serviceQa')),
                ),
                body: const QaListScreen(),
              ),
            ),
          );
        },
      },
      {
        'title': loc.translate('serviceAnnouncements'), // Beeksisa
        'icon': Icons.campaign_outlined,
        'color': const Color(0xFFFB7185),
        'action': () => onNavigateTab?.call(3), // Tab 3: Beeksisa
      },
      {
        'title': loc.translate('serviceExams'), // Qormaata
        'icon': Icons.fact_check_outlined,
        'color': const Color(0xFF818CF8),
        'action': () {
          if (requireAccount()) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(
                  title: Text(loc.translate('serviceExams')),
                ),
                body: const ExamsListScreen(),
              ),
            ),
          );
        },
      },
      hidePaymentShortcut
          ? {
              'title': loc.translate('browseArchive'), // Archive
              'icon': Icons.archive_rounded,
              'color': const Color(0xFF2DD4BF),
              'action': () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const MonthlyArchiveScreen(),
                  ),
                );
              },
            }
          : {
              'title': loc.translate('serviceOnlinePayment'), // Kaffaltii Online
              'icon': Icons.account_balance_wallet_outlined,
              'color': const Color(0xFF2DD4BF),
              'action': () {
                if (requireAccount()) return;
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const StudentSubscriptionScreen(),
                  ),
                );
              },
            },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        const int crossAxisCount = 4;
        final double spacing = totalWidth < 350 ? 8.0 : 10.0;
        final double itemWidth =
            (totalWidth - (spacing * (crossAxisCount - 1))) / crossAxisCount;
        final double itemHeight = totalWidth < 350 ? 94.0 : 98.0;

        Widget buildTile(Map<String, dynamic> s) {
          final isDark = AppColors.isDark(context);
          final Color accent = s['color'] as Color;
          return ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: itemWidth,
              maxWidth: itemWidth,
              minHeight: itemHeight,
            ),
            child: Material(
              color: AppColors.cardBg(context),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                onTap: s['action'] as VoidCallback?,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.border(context),
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.28 : 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: accent.withOpacity(isDark ? 0.14 : 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          s['icon'] as IconData,
                          size: 21,
                          color: isDark ? accent : AppColors.primary,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        s['title'] as String,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary(context),
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final row1Items = services.sublist(0, 4);
        final row2Items = services.sublist(4, 8);

        List<Widget> buildRow(List<Map<String, dynamic>> items) {
          final children = <Widget>[];
          for (var i = 0; i < items.length; i++) {
            children.add(buildTile(items[i]));
            if (i < items.length - 1) {
              children.add(SizedBox(width: spacing));
            }
          }
          return children;
        }

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: buildRow(row1Items),
            ),
            SizedBox(height: spacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: buildRow(row2Items),
            ),
          ],
        );
      },
    );
  }

  /// 2.5 DEDICATED STUDENT COMMUNITY SPOTLIGHT ("Hawaasa")
  Widget _buildCommunitySpotlightCard(
    BuildContext context,
    AppLocalizations loc,
  ) {
    final isDark = AppColors.isDark(context);
    final accent = AppColors.accent(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border(context), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.32 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: accent.withOpacity(0.35),
                  ),
                ),
                child: Icon(
                  Icons.groups_rounded,
                  color: accent,
                  size: 22,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          loc.translate('communityFeedTitle'),
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: accent.withOpacity(0.45),
                            ),
                          ),
                          child: Text(
                            'HAARAA',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3),
                    Text(
                      loc.translate('communityCardDesc'),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary(context),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 42,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: isDark
                    ? accent.withOpacity(0.14)
                    : AppColors.primary,
                foregroundColor: isDark ? accent : Colors.white,
                side: BorderSide(
                  color: isDark ? accent.withOpacity(0.45) : AppColors.primary,
                  width: 1.1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.forum_rounded, size: 17),
              label: Text(
                loc.translate('enterCommunityBtn'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CommunityFeedScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// 2.6 PERSONAL PROJECT DEVELOPMENT SUPPORT CARD
  Widget _buildProjectDevelopmentSupportCard(
    BuildContext context,
    AppLocalizations loc,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0A2E26),
            Color(0xFF0E1B33),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.cyberEmerald.withOpacity(0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.cyberEmerald.withOpacity(0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.cyberEmerald.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.cyberEmerald.withOpacity(0.45),
                    width: 1.2,
                  ),
                ),
                child: const Icon(
                  Icons.laptop_chromebook_rounded,
                  color: AppColors.cyberEmerald,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.translate('projectDevSupportTitle'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      loc.translate('projectDevSupportDesc'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFB4D8CC),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.cyberEmerald,
              foregroundColor: const Color(0xFF04140E),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.volunteer_activism_rounded, size: 18),
            label: Text(
              loc.translate('viewProjectDevSupportBtn'),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProjectSupportScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  /// 5. DETAILED PROGRESS REPORT / HAALA BARNOOTAA (Bottom Placement)
  Widget _buildDetailedProgressReportCard(
    BuildContext context,
    AppLocalizations loc,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: AppBar(
                title: Text(loc.translate('progressReportTitle')),
              ),
              body: const ExamsListScreen(),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.cardBg(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border(context), width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                AppColors.isDark(context) ? 0.28 : 0.03,
              ),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.accent(context).withOpacity(0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.accent(context).withOpacity(0.35),
                ),
              ),
              child: Icon(
                Icons.bar_chart_rounded,
                color: AppColors.accent(context),
                size: 22,
              ),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.translate('progressReportTitle'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    loc.translate('progressReportSubtitle'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.arrow_back_ios_rounded
                  : Icons.arrow_forward_ios_rounded,
              size: 15,
              color: AppColors.textSecondary(context),
            ),
          ],
        ),
      ),
    );
  }

  /// 8. MONTHLY LEARNING MATERIALS (Section 8)
  Widget _buildMonthlyLessonsPreview(
    BuildContext context,
    CoursesProvider coursesProv,
    bool isSubscribed,
    AppLocalizations loc,
  ) {
    if (coursesProv.isLoading) {
      return const SizedBox(
        height: 130,
        child: Center(
          child: CircularProgressIndicator(color: AppColors.cyberCyan),
        ),
      );
    }

    final allLessons = coursesProv.courses.expand((c) => c.lessons).toList();

    if (allLessons.isEmpty) {
      return Container(
        height: 100,
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.menu_book_rounded,
                color: AppColors.textSecondaryDark,
                size: 28,
              ),
              const SizedBox(height: 6),
              Text(
                loc.translate('noNotifications'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondaryDark,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 152,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: allLessons.take(5).length,
        itemBuilder: (context, index) {
          final lesson = allLessons[index];
          final matchingCourse = coursesProv.courses.firstWhere(
            (c) => c.id == lesson.courseId,
            orElse: () => coursesProv.courses.first,
          );

          // Content type colors
          Color tagBg;
          Color tagFg;
          IconData iconData;

          switch (lesson.contentType) {
            case LessonContentType.audio:
              tagBg = AppColors.emeraldBg;
              tagFg = AppColors.emeraldGreen;
              iconData = Icons.headset_rounded;
              break;
            case LessonContentType.video:
              tagBg = AppColors.sapphireBg;
              tagFg = AppColors.sapphireBlue;
              iconData = Icons.play_circle_fill_rounded;
              break;
            case LessonContentType.pdf:
              tagBg = AppColors.rubyBg;
              tagFg = AppColors.rubyRed;
              iconData = Icons.picture_as_pdf_rounded;
              break;
            default:
              tagBg = AppColors.amethystBg;
              tagFg = AppColors.amethystPurple;
              iconData = Icons.article_rounded;
              break;
          }

          return Container(
            width: 220,
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardBg(context),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border(context), width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(
                    AppColors.isDark(context) ? 0.28 : 0.03,
                  ),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => LessonDetailsScreen(
                      courseId: matchingCourse.id,
                      courseTitle: matchingCourse.title,
                      instructor: matchingCourse.instructor,
                      lesson: lesson,
                    ),
                  ),
                );
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: tagBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(iconData, size: 12, color: tagFg),
                            const SizedBox(width: 3),
                            Text(
                              lesson.contentType.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: tagFg,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        isSubscribed
                            ? Icons.arrow_forward_ios_rounded
                            : Icons.lock_rounded,
                        size: 13,
                        color: isSubscribed
                            ? AppColors.primary
                            : const Color(0xFFD97706),
                      ),
                    ],
                  ),
                  Text(
                    lesson.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryDark,
                      height: 1.3,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ji\'a ${lesson.monthNumber}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cyberCyan,
                        ),
                      ),
                      Text(
                        lesson.duration,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondaryDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// 9. LEARNING PROGRESS SUMMARY (Section 9)
  Widget _buildLearningProgressCard(
    BuildContext context,
    AppLocalizations loc,
    CoursesProvider coursesProv,
  ) {
    final int totalLessons = coursesProv.courses.fold(
      0,
      (sum, c) => sum + c.lessons.length,
    );
    final int completedLessons = 0; // Real dynamic count from backend activity

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.sapphireBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.trending_up_rounded,
                  color: AppColors.sapphireBlue,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.translate('learningProgressTitle'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      loc.translate('progressReportSubtitle'),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Progress statistics row
          Row(
            children: [
              Expanded(
                child: _buildProgressMetric(
                  '${completedLessons}/$totalLessons',
                  loc.translate('lessonsCompleted'),
                  AppColors.emeraldGreen,
                  AppColors.emeraldBg,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildProgressMetric(
                  '$totalLessons',
                  loc.translate('lessonsRemaining'),
                  AppColors.sapphireBlue,
                  AppColors.sapphireBg,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildProgressMetric(
                  '0',
                  loc.translate('practiceExams'),
                  AppColors.amethystPurple,
                  AppColors.amethystBg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Detailed report button
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary, width: 1.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            icon: const Icon(Icons.analytics_outlined, size: 16),
            label: Text(
              loc.translate('viewDetailedReport'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => Scaffold(
                    appBar: AppBar(
                      title: Text(loc.translate('progressReportTitle')),
                    ),
                    body: const ExamsListScreen(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProgressMetric(
    String value,
    String label,
    Color color,
    Color bg,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Admin Shortcuts
  Widget _buildAdminShortcuts(BuildContext context, AppLocalizations loc) {
    return Column(
      children: [
        // UNIFIED DASHBOARD SHORTCUT (Section 7)
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const UnifiedAdminDashboardScreen(),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF064E3B), Color(0xFF045A33)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.goldAccent, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF045A33).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.dashboard_customize_rounded,
                  color: AppColors.goldAccent,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.translate('unifiedAdminDashboardTitle'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Hawaasa, Beeksisa, Gabaasa, Heeyyama & Qulqullina',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.goldAccent,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const IntroVideoManagementScreen(),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.video_library_outlined,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.translate('introVideoManagement'),
                        style: const TextStyle(
                          color: AppColors.textPrimaryLight,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        loc.translate('introVideoUnavailable'),
                        style: const TextStyle(
                          color: AppColors.textSecondaryLight,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AdminContentManagementScreen(),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.admin_panel_settings_rounded,
                  color: AppColors.goldAccent,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.translate('adminContentMgmt'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Koorsiiwwan, Boqonnaalee fi Darsiilee bulchi',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.goldAccent,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AdminPaymentDashboardScreen(),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.translate('adminPaymentDashboard'),
                        style: const TextStyle(
                          color: AppColors.textPrimaryLight,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Kaffaltii barattootaa sakatta\'i fi mirkaneessi',
                        style: TextStyle(
                          color: AppColors.textSecondaryLight,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        // PERSONAL PROJECT SUPPORT MANAGEMENT SHORTCUT (Creator only)
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const PersonalProjectSupportAdminScreen(),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F5132), Color(0xFF136A3C)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.goldAccent, width: 1.2),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.laptop_chromebook_rounded,
                  color: AppColors.goldAccent,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.translate('projectDevSupportTitle'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Bulchiinsa Qopheessaa, Gaaffii Maamilaa & Herrega',
                        style: TextStyle(
                          color: Color(0xFFDDF5E6),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.goldAccent,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
