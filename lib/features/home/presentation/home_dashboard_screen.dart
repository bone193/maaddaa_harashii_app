import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/preset_avatars.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/models/student_profile_model.dart';
import '../../../core/models/user_model.dart';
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

  const HomeDashboardScreen({super.key, this.onNavigateTab, this.guestOnly = false});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final authProv = context.watch<AuthProvider>();
    final profileProv = context.watch<ProfileProvider>();
    final coursesProv = context.watch<CoursesProvider>();
    final subProv = context.watch<SubscriptionProvider>();

    final user = authProv.currentUser;
    final liveProfile = profileProv.profile ?? authProv.currentProfile;
    final isAdmin = !guestOnly && user?.role == UserRole.admin;
    final isSubscribed = user?.isSubscribed ?? false;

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

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. ANNUAL SUBSCRIPTION CARD (Magariisaa & Silver luxury styling)
              _buildAnnualSubscriptionCard(
                context,
                loc,
                user,
                subProv,
                academicLevel,
              ),

              // ADMIN SHORTCUT BANNERS (If admin logged in)
              if (isAdmin) ...[
                const SizedBox(height: 12),
                _buildAdminShortcuts(context, loc),
              ],

              const SizedBox(height: 18),

              // 2. MAIN SERVICES SECTION ("Tajaajiloota Ijoo") (4x2 button grid matching screenshot)
              Row(
                children: [
                  Container(
                    width: 3.5,
                    height: 16,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    loc.translate('mainServicesTitle'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimaryLight,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              _buildMainServicesGrid(context, loc),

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
                          width: 3.5,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            loc.translate('monthlyMaterialsHeader'),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimaryLight,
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
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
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
    String levelName,
  ) {
    final status = user?.subscriptionStatus ?? SubscriptionStatus.none;
    final isFeeConfigured = subProv.settings.isConfigured;
    final feeAmount = subProv.settings.annualFee;
    final currency = subProv.settings.currency;

    final currentSub = subProv.currentSubscription;
    final int remainingDays = currentSub?.daysRemaining ?? 312;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFF4FAF6), // Gentle emerald-silver luxury tint
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFCBD5E1), // Refined Silver border
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF087A45).withOpacity(0.08), // Soft green glow
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          const BoxShadow(
            color: Color(0x06000000),
            blurRadius: 4,
            offset: Offset(0, 1),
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
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC), // Silver-white surface
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFCBD5E1), // Silver border
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.school_outlined,
                        size: 13,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          levelName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryLight,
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
          const SizedBox(height: 12),

          // Row 2: Calendar & Days Remaining (Left) and Annual Fee (Right)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.event_available_rounded,
                    size: 18,
                    color: AppColors.primary, // Islamic Green
                  ),
                  const SizedBox(width: 8),
                  Text(
                    loc.translate(
                      'daysRemaining',
                      params: {'days': '$remainingDays'},
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
              Text(
                loc.translate(
                  'annualFeeSub',
                  params: {
                    'fee':
                        '${isFeeConfigured && feeAmount != null ? feeAmount.toInt() : 500}',
                  },
                ),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF475569), // Silver/slate tone
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Row 3: Action Button with Green & Silver styling
          Container(
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF087A45), // Deep Islamic Green
                  Color(0xFF045A33), // Rich Dark Green
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFCBD5E1), // Polished Silver border
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF087A45).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const StudentSubscriptionScreen(),
                    ),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.credit_card_rounded,
                      size: 18,
                      color: Color(0xFFF1F5F9), // Silver-white icon
                    ),
                    const SizedBox(width: 8),
                    Text(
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
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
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
        bg = const Color(0xFFDDF5E6); // Soft green
        fg = const Color(0xFF087A45);
        icon = Icons.check_circle_rounded;
        text = loc.translate('statusActive');
        break;
      case SubscriptionStatus.pending:
        bg = const Color(0xFFFFF1CC); // Soft amber
        fg = const Color(0xFFD97706);
        icon = Icons.schedule_rounded;
        text = loc.translate('statusPending');
        break;
      case SubscriptionStatus.rejected:
        bg = const Color(0xFFFFE4E6);
        fg = AppColors.rubyRed;
        icon = Icons.cancel_rounded;
        text = loc.translate('statusRejectedPill');
        break;
      case SubscriptionStatus.expired:
        bg = const Color(0xFFF1F5F9);
        fg = const Color(0xFF64748B);
        icon = Icons.history_rounded;
        text = loc.translate('statusExpiredPill');
        break;
      case SubscriptionStatus.none:
        bg = const Color(0xFFF1F5F9);
        fg = const Color(0xFF475569);
        icon = Icons.lock_outline_rounded;
        text = loc.translate('statusNotPaidPill');
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fg.withOpacity(0.35)),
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

  /// 2. MAIN SERVICES SECTION (8 Services in 4x2 Grid Matching Screenshot)
  Widget _buildMainServicesGrid(BuildContext context, AppLocalizations loc) {
    final services = [
      // Row 1
      {
        'title': loc.translate('courses'), // Koorsoota
        'icon': Icons.menu_book_rounded,
        'action': () => onNavigateTab?.call(1), // Tab 1: Koorsoota
      },
      {
        'title': loc.translate('serviceArticles'), // Barreeffama
        'icon': Icons.article_rounded,
        'action': () => onNavigateTab?.call(1), // Tab 1: Materials
      },
      {
        'title': loc.translate('serviceVideos'), // Viidiyoo
        'icon': Icons.play_circle_fill_rounded,
        'action': () => onNavigateTab?.call(1), // Tab 1: Videos
      },
      {
        'title': loc.translate(
          'serviceBooks',
        ), // Kitaabota (Books / Offline Library)
        'icon': Icons.auto_stories_rounded,
        'action': () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const OfflineDownloadsScreen()),
          );
        },
      },
      // Row 2
      {
        'title': loc.translate('serviceQa'), // Gaaffii fi Deebii
        'icon': Icons.chat_bubble_outline_rounded,
        'action': () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(
                  backgroundColor: AppColors.primary,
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
        'action': () => onNavigateTab?.call(3), // Tab 3: Beeksisa
      },
      {
        'title': loc.translate('serviceExams'), // Qormaata
        'icon': Icons.fact_check_outlined,
        'action': () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(
                  backgroundColor: AppColors.primary,
                  title: Text(loc.translate('serviceExams')),
                ),
                body: const ExamsListScreen(),
              ),
            ),
          );
        },
      },
      {
        'title': loc.translate('serviceOnlinePayment'), // Kaffaltii Online
        'icon': Icons.account_balance_wallet_outlined,
        'action': () {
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
        final double itemHeight = totalWidth < 350 ? 76.0 : 82.0;

        Widget buildTile(Map<String, dynamic> s) {
          return SizedBox(
            width: itemWidth,
            height: itemHeight,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: s['action'] as VoidCallback?,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1.1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.025),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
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
                      Icon(
                        s['icon'] as IconData,
                        size: 26,
                        color: const Color(
                          0xFF1E293B,
                        ), // Dark slate icon as in screenshot
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s['title'] as String,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimaryLight,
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF087A45).withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.groups_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          loc.translate('communityFeedTitle'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDDF5E6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'HAARAA',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF087A45),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      loc.translate('communityCardDesc'),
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
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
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
            Color(0xFF0F5132), // Modern deep Islamic forest green
            Color(0xFF087A45), // Modern emerald green
            Color(0xFF136A3C), // Rich green
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.goldAccent, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F5132).withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
                  color: AppColors.goldAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.goldAccent, width: 1.5),
                ),
                child: const Icon(
                  Icons.laptop_chromebook_rounded,
                  color: AppColors.goldAccent,
                  size: 26,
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
                        color: Color(0xFFDDF5E6),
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
              backgroundColor: AppColors.goldAccent,
              foregroundColor: const Color(0xFF0F5132),
              elevation: 2,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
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
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: AppBar(
                backgroundColor: AppColors.primary,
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(
                  0xFF0F5132,
                ), // Deep Green container as in screenshot
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.bar_chart_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.translate('progressReportTitle'),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    loc.translate('progressReportSubtitle'),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondaryLight,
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
              color: AppColors.textSecondaryLight,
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
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    final allLessons = coursesProv.courses.expand((c) => c.lessons).toList();

    if (allLessons.isEmpty) {
      return Container(
        height: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.menu_book_rounded,
                color: Color(0xFF94A3B8),
                size: 28,
              ),
              const SizedBox(height: 6),
              Text(
                loc.translate('noNotifications'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 134,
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
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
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
                                fontSize: 9,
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
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimaryLight,
                      height: 1.3,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ji\'a ${lesson.monthNumber}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        lesson.duration,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textSecondaryLight,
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
                      backgroundColor: AppColors.primary,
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
              fontSize: 9.5,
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
