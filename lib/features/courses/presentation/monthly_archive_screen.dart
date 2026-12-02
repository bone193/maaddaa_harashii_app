import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/widgets/auth_required_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../../subscriptions/presentation/student_subscription_screen.dart';
import '../providers/courses_provider.dart';
import 'lesson_player_screen.dart';

class MonthlyArchiveScreen extends StatelessWidget {
  const MonthlyArchiveScreen({super.key});

  IconData _getContentIcon(LessonContentType type) {
    switch (type) {
      case LessonContentType.pdf:
        return Icons.picture_as_pdf_rounded;
      case LessonContentType.text:
        return Icons.article_rounded;
      case LessonContentType.image:
        return Icons.image_rounded;
      case LessonContentType.audio:
        return Icons.audiotrack_rounded;
      case LessonContentType.video:
        return Icons.videocam_rounded;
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
    final isVisitor = authProv.isVisitor;
    final isSubscribed = !isVisitor && (user?.isSubscribed ?? false);

    final groupedLessons = coursesProv.getLessonsGroupedByMonth();
    final sortedMonths = groupedLessons.keys.toList()..sort();

    final isDark = AppColors.isDark(context);
    final accent = AppColors.accent(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(loc.translate('monthlyArchive')),
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              // Informative banner explaining archive access
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardBg(context),
                  border: Border(
                    bottom: BorderSide(color: AppColors.border(context)),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.archive_rounded,
                      color: accent,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${loc.translate('monthlyArchive')} - ${coursesProv.selectedAcademicYear}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Payment required warning if unpaid
              if (!isSubscribed)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFFF59E0B).withOpacity(0.14)
                        : const Color(0xFFFFF3CD),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFFF59E0B).withOpacity(0.35)
                          : const Color(0xFFFDE68A),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lock_rounded,
                        color: isDark
                            ? const Color(0xFFFBBF24)
                            : const Color(0xFFB78103),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          loc.translate('contentLockedAnnualPayment'),
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? const Color(0xFFFDE68A)
                                : const Color(0xFF856404),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: accent.withOpacity(0.16),
                          foregroundColor: accent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          if (isVisitor) {
                            AuthRequiredDialog.show(context);
                            return;
                          }
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const StudentSubscriptionScreen(),
                            ),
                          );
                        },
                        child: Text(
                          isVisitor
                              ? loc.translate('login')
                              : loc.translate('payNowToUnlock'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

          Expanded(
            child: sortedMonths.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.folder_open_rounded,
                          size: 48,
                          color: Color(0xFF94A3B8),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          loc.translate('noNotifications'),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: sortedMonths.length,
                    itemBuilder: (context, index) {
                      final monthNum = sortedMonths[index];
                      final lessons = groupedLessons[monthNum] ?? [];

                      return Card(
                        color: AppColors.cardBg(context),
                        margin: const EdgeInsets.only(bottom: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(color: AppColors.border(context)),
                        ),
                        child: ExpansionTile(
                          initiallyExpanded: index == 0,
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: accent.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                '$monthNum',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: accent,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            'Ji\'a $monthNum (Month $monthNum)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppColors.textPrimary(context),
                            ),
                          ),
                          subtitle: Text(
                            '${lessons.length} ${loc.translate('lessons')}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary(context),
                            ),
                          ),
                          children: lessons.map((lesson) {
                            final matchingCourse = coursesProv.courses
                                .firstWhere(
                                  (c) => c.id == lesson.courseId,
                                  orElse: () => coursesProv.courses.first,
                                );
                            final isLockedForCurrentUser =
                                lesson.accessLevel !=
                                    LessonAccessLevel.publicFree &&
                                !isSubscribed;

                            return ListTile(
                              leading: Icon(
                                _getContentIcon(lesson.contentType),
                                color: accent,
                                size: 22,
                              ),
                              title: Text(
                                lesson.title,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary(context),
                                ),
                              ),
                              subtitle: Text(
                                '${lesson.duration} • ${lesson.contentType.name.toUpperCase()}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary(context),
                                ),
                              ),
                              trailing: Icon(
                                isLockedForCurrentUser
                                    ? Icons.lock_rounded
                                    : Icons.arrow_forward_ios_rounded,
                                size: 16,
                                color: isLockedForCurrentUser
                                    ? const Color(0xFFF59E0B)
                                    : AppColors.textSecondary(context),
                              ),
                              onTap: () {
                                if (isLockedForCurrentUser) {
                                  if (isVisitor) {
                                    AuthRequiredDialog.show(context);
                                    return;
                                  }
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const StudentSubscriptionScreen(),
                                    ),
                                  );
                                  return;
                                }
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => LessonPlayerScreen(
                                      course: matchingCourse,
                                      lesson: lesson,
                                    ),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        ),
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
}
