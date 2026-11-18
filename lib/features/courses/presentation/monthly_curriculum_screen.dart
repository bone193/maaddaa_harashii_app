import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/course_model.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/widgets/auth_required_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../../subscriptions/presentation/student_subscription_screen.dart';
import '../providers/courses_provider.dart';
import 'lesson_details_screen.dart';

class MonthlyCurriculumScreen extends StatefulWidget {
  final CourseModel course;
  final bool guestOnly;

  const MonthlyCurriculumScreen({
    super.key,
    required this.course,
    this.guestOnly = false,
  });

  @override
  State<MonthlyCurriculumScreen> createState() =>
      _MonthlyCurriculumScreenState();
}

class _MonthlyCurriculumScreenState extends State<MonthlyCurriculumScreen> {
  int _selectedMonth = 1;

  @override
  void initState() {
    super.initState();
    // Default to course monthIndex or first available month
    if (widget.course.availableMonths.isNotEmpty) {
      _selectedMonth = widget.course.availableMonths.first;
    } else {
      _selectedMonth = widget.course.monthIndex;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
      context.read<CoursesProvider>().loadStudentProgress(
        studentId,
        widget.course.id,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final coursesProv = context.watch<CoursesProvider>();
    final authProv = context.watch<AuthProvider>();
    final isVisitor = widget.guestOnly || authProv.isVisitor;
    final isSubscribed =
        !isVisitor && (authProv.currentUser?.isSubscribed ?? false);
    final isAdmin = !isVisitor && (authProv.currentUser?.isAdmin ?? false);

    // Get up-to-date course instance from provider if available
    final liveCourse =
        coursesProv.getCourseById(widget.course.id) ?? widget.course;
    final courseProgress = coursesProv.getCourseProgress(liveCourse.id);
    final monthProgress = coursesProv.getMonthProgress(
      liveCourse.id,
      _selectedMonth,
    );

    // Lessons filtered for currently selected month
    final monthLessons =
        liveCourse.lessons
            .where((l) => l.monthNumber == _selectedMonth)
            .toList()
          ..sort((a, b) => a.lessonNumber.compareTo(b.lessonNumber));

    final totalMonthsCount = liveCourse.totalMonths > 0
        ? liveCourse.totalMonths
        : 10;
    final List<int> monthList = List.generate(totalMonthsCount, (i) => i + 1);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimaryLight,
        elevation: 0.5,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              liveCourse.title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryLight,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Sagantaa Barnootaa Ji\'aa (Monthly Curriculum)',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Course Header Card with Progress Bar
            _buildCourseHeaderCard(liveCourse, courseProgress),

            // Horizontal Month Selector
            _buildMonthSelector(monthList, coursesProv, liveCourse),

            // Month Progress Indicator & Counter
            _buildMonthSubheader(monthLessons.length, monthProgress),

            // Monthly Lessons List
            Expanded(
              child: monthLessons.isEmpty
                  ? _buildEmptyMonthState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      itemCount: monthLessons.length,
                      itemBuilder: (context, index) {
                        final lesson = monthLessons[index];
                        final isCompleted = coursesProv.isLessonCompleted(
                          lesson.id,
                        );
                        final isPaidLesson =
                            lesson.accessLevel ==
                            LessonAccessLevel.subscriptionRequired;
                        final isLocked =
                            !isAdmin &&
                            (isVisitor
                                ? lesson.accessLevel !=
                                      LessonAccessLevel.publicFree
                                : isPaidLesson && !isSubscribed);

                        return _buildLessonCard(
                          context: context,
                          course: liveCourse,
                          lesson: lesson,
                          isCompleted: isCompleted,
                          isLocked: isLocked,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseHeaderCard(CourseModel course, double progress) {
    final percent = (progress * 100).toInt();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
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
                      course.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimaryLight,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_pin_rounded,
                          size: 13,
                          color: AppColors.accentGold,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          course.instructor,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Overall Course Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Sadarkaa Xumura Koorsii (Overall Progress):',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondaryLight,
                ),
              ),
              Text(
                '$percent%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector(
    List<int> months,
    CoursesProvider prov,
    CourseModel course,
  ) {
    return Container(
      height: 48,
      margin: const EdgeInsets.only(bottom: 6),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: months.length,
        itemBuilder: (context, index) {
          final monthNum = months[index];
          final isSelected = _selectedMonth == monthNum;
          final isAvailable =
              course.availableMonths.isEmpty ||
              course.availableMonths.contains(monthNum);

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedMonth = monthNum;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : isAvailable
                    ? Colors.white
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : isAvailable
                      ? const Color(0xFFCBD5E1)
                      : const Color(0xFFE2E8F0),
                  width: isSelected ? 1.5 : 1.0,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Ji\'a $monthNum',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : isAvailable
                            ? AppColors.textPrimaryLight
                            : Colors.grey.shade400,
                      ),
                    ),
                    if (!isAvailable) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 12,
                        color: Colors.grey.shade400,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMonthSubheader(int lessonCount, double monthProgress) {
    final percent = (monthProgress * 100).toInt();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Darsiilee Ji\'a $_selectedMonth ($lessonCount)',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryLight,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: percent == 100
                  ? const Color(0xFFDCFCE7)
                  : const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$percent% xumurame',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: percent == 100
                    ? const Color(0xFF16A34A)
                    : const Color(0xFF0284C7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonCard({
    required BuildContext context,
    required CourseModel course,
    required LessonModel lesson,
    required bool isCompleted,
    required bool isLocked,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isLocked
              ? const Color(0xFFFED7AA)
              : isCompleted
              ? const Color(0xFFBBF7D0)
              : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (isLocked) {
              _showLockedDialog(context);
            } else {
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
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Lesson Number Box
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? const Color(0xFFDCFCE7)
                        : isLocked
                        ? const Color(0xFFFEF3C7)
                        : AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF16A34A),
                            size: 20,
                          )
                        : isLocked
                        ? const Icon(
                            Icons.lock_rounded,
                            color: Color(0xFFD97706),
                            size: 18,
                          )
                        : Text(
                            '${lesson.lessonNumber}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                              fontSize: 14,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12),

                // Lesson Info & Format Badges
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lesson.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isLocked
                              ? Colors.grey.shade700
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 13,
                            color: AppColors.textSecondaryLight,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            lesson.duration,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Format indicators row: ONLY DISPLAY AVAILABLE ONES!
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (lesson.hasText)
                            _buildFormatPill(
                              icon: Icons.article_rounded,
                              label: 'Text',
                              color: AppColors.amethystPurple,
                              bgColor: AppColors.amethystBg,
                            ),
                          if (lesson.hasPdf)
                            _buildFormatPill(
                              icon: Icons.picture_as_pdf_rounded,
                              label: 'PDF',
                              color: AppColors.rubyRed,
                              bgColor: AppColors.rubyBg,
                            ),
                          if (lesson.hasAudio)
                            _buildFormatPill(
                              icon: Icons.headset_rounded,
                              label: 'Audio',
                              color: AppColors.emeraldGreen,
                              bgColor: AppColors.emeraldBg,
                            ),
                          if (lesson.hasVideo)
                            _buildFormatPill(
                              icon: Icons.play_circle_fill_rounded,
                              label: 'Video',
                              color: AppColors.sapphireBlue,
                              bgColor: AppColors.sapphireBg,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Arrow or Lock
                Icon(
                  isLocked
                      ? Icons.lock_outline_rounded
                      : Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  color: isLocked
                      ? const Color(0xFFD97706)
                      : Colors.grey.shade400,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormatPill({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyMonthState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.calendar_month_rounded,
                size: 48,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Ji\'a $_selectedMonth keessa darsiin hin jiru',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Darsiin ji\'a kanaa yeroo barnootni ga\'u kan gad-dhiifamu ta\'a.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showLockedDialog(BuildContext context) async {
    if (widget.guestOnly || context.read<AuthProvider>().isVisitor) {
      await AuthRequiredDialog.show(context);
      return;
    }

    final loc = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.lock_rounded, color: Color(0xFFB45309)),
            const SizedBox(width: 8),
            Text(
              loc.translate('annualSubscriptionTitle'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          loc.translate('contentLockedAnnualPayment'),
          style: const TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('cancelBtn')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const StudentSubscriptionScreen(),
                ),
              );
            },
            child: Text(loc.translate('payNowToUnlock')),
          ),
        ],
      ),
    );
  }
}
