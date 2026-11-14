import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/lesson_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../subscriptions/presentation/subscription_plans_screen.dart';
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
    final isSubscribed = user?.isSubscribed ?? false;

    final groupedLessons = coursesProv.getLessonsGroupedByMonth();
    final sortedMonths = groupedLessons.keys.toList()..sort();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D3823),
        title: Text(loc.translate('monthlyArchive')),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Informative banner explaining archive access
          Container(
            padding: const EdgeInsets.all(14),
            color: const Color(0xFFE2E8F0).withOpacity(0.4),
            child: Row(
              children: [
                const Icon(
                  Icons.archive_rounded,
                  color: Color(0xFF0D3823),
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${loc.translate('monthlyArchive')} - ${coursesProv.selectedAcademicYear}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Payment required warning if unpaid
          if (!isSubscribed)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: const Color(0xFFFFF3CD),
              child: Row(
                children: [
                  const Icon(
                    Icons.lock_rounded,
                    color: Color(0xFFB78103),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      loc.translate('contentLockedAnnualPayment'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF856404),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SubscriptionPlansScreen(),
                        ),
                      );
                    },
                    child: Text(
                      loc.translate('payNowToUnlock'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D3823),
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
                        margin: const EdgeInsets.only(bottom: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        child: ExpansionTile(
                          initiallyExpanded: index == 0,
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                '$monthNum',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0D3823),
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            'Ji\'a $monthNum (Month $monthNum)',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Text(
                            '${lessons.length} ${loc.translate('lessons')}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          children: lessons.map((lesson) {
                            final matchingCourse = coursesProv.courses.firstWhere(
                              (c) => c.id == lesson.courseId,
                              orElse: () => coursesProv.courses.first,
                            );

                            return ListTile(
                              leading: Icon(
                                _getContentIcon(lesson.contentType),
                                color: const Color(0xFF0D3823),
                                size: 22,
                              ),
                              title: Text(
                                lesson.title,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${lesson.duration} • ${lesson.contentType.name.toUpperCase()}',
                                style: const TextStyle(fontSize: 11),
                              ),
                              trailing: Icon(
                                isSubscribed
                                    ? Icons.arrow_forward_ios_rounded
                                    : Icons.lock_rounded,
                                size: 16,
                                color: isSubscribed
                                    ? const Color(0xFF64748B)
                                    : const Color(0xFFE67E22),
                              ),
                              onTap: () {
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
    );
  }
}
