import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/exam_model.dart';

class OfficialExamResultsScreen extends StatelessWidget {
  final ExamAttemptModel attempt;
  final ExamModel exam;

  const OfficialExamResultsScreen({
    super.key,
    required this.attempt,
    required this.exam,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
    final formattedDate = dateFormat.format(attempt.submittedAt ?? attempt.startedAt);

    final isAwaitingGrading = attempt.status == AttemptStatus.awaitingTeacherGrading;
    final isPassed = attempt.isPassed;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Bu\'aa Qormaata Idilee',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main Official Result Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isAwaitingGrading
                            ? const Color(0xFFFEF3C7)
                            : (isPassed ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isAwaitingGrading
                                ? Icons.pending_actions_rounded
                                : (isPassed ? Icons.verified_rounded : Icons.info_outline_rounded),
                            size: 16,
                            color: isAwaitingGrading
                                ? const Color(0xFFB45309)
                                : (isPassed ? const Color(0xFF16A34A) : const Color(0xFFDC2626)),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isAwaitingGrading
                                ? 'Barsiisaan Madaalaa Jira (Under Review)'
                                : (isPassed ? 'Darbee Jira (Passed)' : 'Kufaa (Failed)'),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isAwaitingGrading
                                  ? const Color(0xFF92400E)
                                  : (isPassed ? const Color(0xFF16A34A) : const Color(0xFFDC2626)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Big Score Display
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${attempt.score}',
                          style: TextStyle(
                            fontSize: 50,
                            fontWeight: FontWeight.w900,
                            color: isAwaitingGrading ? const Color(0xFFB45309) : (isPassed ? const Color(0xFF16A34A) : const Color(0xFFDC2626)),
                          ),
                        ),
                        Text(
                          ' / ${attempt.totalPossible}',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    Text(
                      exam.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimaryLight),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exam.courseTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      'Guyyaa Qormaataa: $formattedDate',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Teacher Feedback Section
              if (attempt.teacherFeedback != null && attempt.teacherFeedback!.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.rate_review_rounded, color: Color(0xFF1D4ED8), size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Yaada Barsiisaa (Teacher Feedback):',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E40AF),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        attempt.teacherFeedback!,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF1E3A8A), height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Notice if awaiting review
              if (isAwaitingGrading) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.hourglass_top_rounded, color: Color(0xFFB45309), size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Gaaffiileen deebii barreeffamaa barsiisaan ilaalamaa jiru. Erga madaalamee booda bu\'aan xumuraa fi sadarkaan keessan asitti mul\'ata.',
                          style: TextStyle(fontSize: 11, color: Color(0xFF78350F), height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Return Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Gara Fuula Qormaataatti Deebi\'i', style: TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
