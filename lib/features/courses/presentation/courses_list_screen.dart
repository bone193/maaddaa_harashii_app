import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/course_model.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../subscriptions/presentation/student_subscription_screen.dart';
import '../providers/courses_provider.dart';
import 'lesson_details_screen.dart';
import 'monthly_archive_screen.dart';
import 'monthly_curriculum_screen.dart';

class CoursesListScreen extends StatefulWidget {
  final bool guestOnly;

  const CoursesListScreen({super.key, this.guestOnly = false});

  @override
  State<CoursesListScreen> createState() => _CoursesListScreenState();
}

class _CoursesListScreenState extends State<CoursesListScreen> {
  String? _lastLoadScope;

  @override
  void initState() {
    super.initState();
  }

  void _ensureCoursesLoaded(AuthProvider authProv) {
    final isFixtureVisitor =
        SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady;
    final isGuestView =
        widget.guestOnly || (authProv.isVisitor && !isFixtureVisitor);
    final user = authProv.currentUser;
    final profile = authProv.currentProfile;
    final scopeKey = [
      widget.guestOnly,
      isGuestView,
      user?.id,
      user?.role,
      profile?.academicLevelId,
      profile?.academicYearId,
      profile?.academicYearName,
    ].join('|');

    if (_lastLoadScope == scopeKey) return;
    _lastLoadScope = scopeKey;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CoursesProvider>().loadAcademicData(
        academicLevelId: profile?.academicLevelId,
        academicYearId: profile?.academicYearId,
        academicYearName: profile?.academicYearName,
        requireAcademicYear:
            !isGuestView && user?.role == UserRole.student,
        publicOnly: isGuestView,
        isAdmin: !isGuestView && user?.role == UserRole.admin,
      );
    });
  }

  Color _getContentColor(LessonContentType type) {
    switch (type) {
      case LessonContentType.pdf:
        return AppColors.rubyRed;
      case LessonContentType.audio:
        return AppColors.emeraldGreen;
      case LessonContentType.video:
        return AppColors.sapphireBlue;
      case LessonContentType.text:
        return AppColors.amethystPurple;
      case LessonContentType.image:
        return AppColors.amberGold;
      case LessonContentType.externalLink:
        return AppColors.tealMint;
    }
  }

  Color _getContentBgColor(LessonContentType type) {
    switch (type) {
      case LessonContentType.pdf:
        return AppColors.rubyBg;
      case LessonContentType.audio:
        return AppColors.emeraldBg;
      case LessonContentType.video:
        return AppColors.sapphireBg;
      case LessonContentType.text:
        return AppColors.amethystBg;
      case LessonContentType.image:
        return AppColors.amberBg;
      case LessonContentType.externalLink:
        return AppColors.tealBg;
    }
  }

  IconData _getContentIcon(LessonContentType type) {
    switch (type) {
      case LessonContentType.pdf:
        return Icons.picture_as_pdf_rounded;
      case LessonContentType.text:
        return Icons.article_rounded;
      case LessonContentType.image:
        return Icons.image_rounded;
      case LessonContentType.audio:
        return Icons.headset_rounded;
      case LessonContentType.video:
        return Icons.play_circle_fill_rounded;
      case LessonContentType.externalLink:
        return Icons.link_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final coursesProv = context.watch<CoursesProvider>();
    final authProv = context.watch<AuthProvider>();
    final user = authProv.currentUser;
    final isFixtureVisitor =
        SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady;
    final isGuestView =
        widget.guestOnly || (authProv.isVisitor && !isFixtureVisitor);
    final isSubscribed = !isGuestView && (user?.isSubscribed ?? false);

    _ensureCoursesLoaded(authProv);

    // Filter courses for currently selected month
    final courses = coursesProv.coursesForSelectedMonth;

    final isDark = AppColors.isDark(context);
    final accent = AppColors.accent(context);

    return Container(
      color: AppColors.scaffoldBg(context),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              // Top Bar: Month Selector & Archive Button
              Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBg(context),
                  border: Border(
                    bottom: BorderSide(color: AppColors.border(context)),
                  ),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(6, (index) {
                            final monthNum = index + 1;
                            final isSelected =
                                coursesProv.selectedMonth == monthNum;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () => coursesProv.setSelectedMonth(monthNum),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? accent
                                        : (isDark
                                            ? Colors.white.withOpacity(0.05)
                                            : Colors.white),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isSelected
                                          ? accent
                                          : AppColors.border(context),
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: accent.withOpacity(0.25),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.calendar_month_rounded,
                                    size: 14,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.primary,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Ji\'a $monthNum',
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textPrimary(context),
                                      fontWeight: isSelected
                                          ? FontWeight.w900
                                          : FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Monthly Archive Button with vibrant badge
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.emeraldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.emeraldBorder),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.archive_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    tooltip: loc.translate('monthlyArchive'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MonthlyArchiveScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Vibrant Locked Banner if not subscribed
          if (!isSubscribed && !isGuestView)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF59E0B), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.amber.withOpacity(0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDE68A),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.lock_rounded,
                      color: Color(0xFFB45309),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Darsiin Kaffaltii Waggaa Barbaada',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF78350F),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          loc.translate('contentLockedAnnualPayment'),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB45309),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const StudentSubscriptionScreen(),
                        ),
                      );
                    },
                    child: Text(
                      loc.translate('payNowToUnlock'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Courses List
          Expanded(
            child: coursesProv.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : courses.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.emeraldBg,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.emeraldBorder),
                          ),
                          child: Icon(
                            Icons.menu_book_rounded,
                            size: 40,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Ji\'a ${coursesProv.selectedMonth} keessatti darsiin hin jiru.',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Ji\'oota biroo filachuun darsiilee ilaalaa.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                    itemCount: courses.length,
                    itemBuilder: (context, index) {
                      final course = courses[index];
                      return _buildCourseCard(
                        context,
                        course,
                        isSubscribed,
                        isGuestView,
                        loc,
                        index,
                      );
                    },
                  ),
          ),
        ],
      ),
      ),
      ),
    );
  }

  Widget _buildCourseCard(
    BuildContext context,
    CourseModel course,
    bool isSubscribed,
    bool isGuestView,
    AppLocalizations loc,
    int index,
  ) {
    // Generate harmonious decorative colors for course headers
    final List<Map<String, Color>> palette = [
      {
        'icon': AppColors.emeraldGreen,
        'bg': AppColors.emeraldBg,
        'border': AppColors.emeraldBorder,
      },
      {
        'icon': AppColors.sapphireBlue,
        'bg': AppColors.sapphireBg,
        'border': AppColors.sapphireBorder,
      },
      {
        'icon': AppColors.amberGold,
        'bg': AppColors.amberBg,
        'border': AppColors.amberBorder,
      },
      {
        'icon': AppColors.amethystPurple,
        'bg': AppColors.amethystBg,
        'border': AppColors.amethystBorder,
      },
    ];
    final colorScheme = palette[index % palette.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: true,
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colorScheme['bg'],
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colorScheme['border']!, width: 1.2),
              ),
              child: Icon(
                Icons.auto_stories_rounded,
                color: colorScheme['icon'],
                size: 26,
              ),
            ),
            title: Text(
              course.title,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 15,
                color: AppColors.textPrimary(context),
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 5),
                // Instructor badge with warm gold/amber styling
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.amberBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.amberBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.person_pin_rounded,
                            size: 13,
                            color: AppColors.amberGold,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            course.instructor,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.amberGold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    // Lessons count pill in sapphire blue
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sapphireBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.sapphireBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.menu_book_rounded,
                            size: 11,
                            color: AppColors.sapphireBlue,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${course.lessons.length} ${loc.translate('lessons')}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.sapphireBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isSubscribed) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.rubyBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.rubyBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(
                              Icons.lock_rounded,
                              size: 11,
                              color: AppColors.rubyRed,
                            ),
                            SizedBox(width: 3),
                            Text(
                              'Cufamaa (Locked)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.rubyRed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceBg(context),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.description,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: AppColors.textSecondary(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Course progress
                          Builder(
                            builder: (ctx) {
                              final prov = ctx.watch<CoursesProvider>();
                              final progress = prov.getCourseProgress(
                                course.id,
                              );
                              final percent = (progress * 100).toInt();
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Guddina Koorsii (Progress):',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textSecondary(context),
                                        ),
                                      ),
                                      Text(
                                        '$percent%',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      minHeight: 5,
                                      backgroundColor: const Color(0xFFCBD5E1),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                            AppColors.primary,
                                          ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Button to open full Monthly Curriculum Screen
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MonthlyCurriculumScreen(
                                course: course,
                                guestOnly: isGuestView,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.calendar_month_rounded,
                          size: 18,
                        ),
                        label: const Text(
                          'Sagantaa Barnootaa Ji\'aa (Monthly Curriculum)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              ...course.lessons.map((lesson) {
                final iconColor = _getContentColor(lesson.contentType);
                final bgColor = _getContentBgColor(lesson.contentType);

                return Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      dense: true,
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          _getContentIcon(lesson.contentType),
                          color: iconColor,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        lesson.title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                      subtitle: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1.5,
                            ),
                            margin: const EdgeInsets.only(top: 3),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              lesson.contentType.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: iconColor,
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              '⏱ ${lesson.duration}',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary(context),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      trailing: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isSubscribed
                              ? AppColors.emeraldBg
                              : AppColors.amberBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isSubscribed
                              ? Icons.play_arrow_rounded
                              : Icons.lock_rounded,
                          size: 18,
                          color: isSubscribed
                              ? AppColors.emeraldGreen
                              : AppColors.amberGold,
                        ),
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => LessonDetailsScreen(
                              courseId: course.id,
                              courseTitle: course.title,
                              instructor: course.instructor,
                              lesson: lesson,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
