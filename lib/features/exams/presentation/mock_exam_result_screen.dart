import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/exam_model.dart';
import '../providers/exam_provider.dart';
import 'exam_attempts_history_screen.dart';
import 'exam_taking_screen.dart';

class MockExamResultScreen extends StatelessWidget {
  final ExamAttemptModel attempt;
  final ExamModel exam;

  const MockExamResultScreen({
    super.key,
    required this.attempt,
    required this.exam,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
    final formattedDate = dateFormat.format(attempt.submittedAt ?? attempt.startedAt);

    final isSuccess = attempt.isPassed;
    final primaryStatusColor = isSuccess ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
    final bgStatusColor = isSuccess ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Bu\'aa Qormaata Yaalii',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Yaaliiwwan Darban (Attempts History)',
            icon: const Icon(Icons.history_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ExamAttemptsHistoryScreen(
                    exam: exam,
                    studentId: attempt.studentId,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HEADER SUMMARY CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardBg(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border(context)),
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
                        color: bgStatusColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSuccess
                                ? Icons.check_circle_rounded
                                : Icons.replay_circle_filled_rounded,
                            size: 16,
                            color: primaryStatusColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            attempt.performanceLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: primaryStatusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Big Score Gauge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${attempt.score}',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: primaryStatusColor,
                          ),
                        ),
                        Text(
                          ' / ${attempt.totalPossible}',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceBg(context),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${attempt.percentage.toInt()}%',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),

                    Text(
                      exam.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      exam.courseTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context)),
                    ),
                    const SizedBox(height: 8),

                    // Student & Timestamp info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.person_outline_rounded, size: 14, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 4),
                        Text(
                          attempt.studentName,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.schedule_rounded, size: 14, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 4),
                        Text(
                          formattedDate,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 14),

                    // Quick Stats Grid
                    Row(
                      children: [
                        _buildStatBox(
                          label: 'Gaaffilee Hunda',
                          value: '${attempt.totalPossible}',
                          icon: Icons.quiz_outlined,
                          color: const Color(0xFF3B82F6),
                          bgColor: const Color(0xFFEFF6FF),
                        ),
                        const SizedBox(width: 8),
                        _buildStatBox(
                          label: 'Sirrii (Correct)',
                          value: '${attempt.correctCount}',
                          icon: Icons.check_circle_outline_rounded,
                          color: const Color(0xFF16A34A),
                          bgColor: const Color(0xFFDCFCE7),
                        ),
                        const SizedBox(width: 8),
                        _buildStatBox(
                          label: 'Dogoggora',
                          value: '${attempt.incorrectCount}',
                          icon: Icons.cancel_outlined,
                          color: const Color(0xFFDC2626),
                          bgColor: const Color(0xFFFEE2E2),
                        ),
                        const SizedBox(width: 8),
                        _buildStatBox(
                          label: 'Hafan',
                          value: '${attempt.unansweredCount}',
                          icon: Icons.help_outline_rounded,
                          color: const Color(0xFF64748B),
                          bgColor: const Color(0xFFF1F5F9),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 2. LEARNING RECOMMENDATIONS CARD
              if (attempt.learningRecommendations.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.lightbulb_rounded, color: Color(0xFFB45309), size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Gorsa Barnootaa (Recommendations)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF92400E),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...attempt.learningRecommendations.map(
                        (rec) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ', style: TextStyle(color: Color(0xFFB45309), fontWeight: FontWeight.bold)),
                              Expanded(
                                child: Text(
                                  rec,
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF78350F), height: 1.3),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // 3. ACTION BUTTONS ROW
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      label: const Text(
                        'Irra Deebi\'i (Retry)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      onPressed: () {
                        context.read<ExamProvider>().startExam(
                              exam: exam,
                              studentId: attempt.studentId,
                              studentName: attempt.studentName,
                            );
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => ExamTakingScreen(exam: exam),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF334155),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.history_rounded, size: 18),
                      label: const Text(
                        'Yaaliiwwan (Attempts)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ExamAttemptsHistoryScreen(
                              exam: exam,
                              studentId: attempt.studentId,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),

              // 4. QUESTION BY QUESTION DETAILED REVIEW
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Qorannoo Gaaffiilee (Review All Answers)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceBg(context),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${exam.questions.length} Gaaffilee',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // List of all questions with student answer vs correct answer
              ...exam.questions.asMap().entries.map((entry) {
                final index = entry.key;
                final question = entry.value;
                final studentAns = attempt.answers[question.id];
                return _buildQuestionReviewCard(index + 1, question, studentAns);
              }),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded, size: 16),
                  label: const Text(
                    'Gara Fuula Qormaataatti Deebi\'i',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatBox({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color.withOpacity(0.85)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionReviewCard(
    int number,
    ExamQuestionModel question,
    StudentAnswerModel? studentAns,
  ) {
    final isAnswered = studentAns?.isAnswered ?? false;
    final isCorrect = studentAns?.isCorrect ?? false;

    Color badgeColor;
    Color badgeBg;
    IconData badgeIcon;
    String badgeText;

    if (!isAnswered) {
      badgeColor = const Color(0xFF64748B);
      badgeBg = const Color(0xFFF1F5F9);
      badgeIcon = Icons.remove_circle_outline_rounded;
      badgeText = 'Hafteera (Unanswered)';
    } else if (isCorrect) {
      badgeColor = const Color(0xFF16A34A);
      badgeBg = const Color(0xFFDCFCE7);
      badgeIcon = Icons.check_circle_rounded;
      badgeText = 'Sirrii (+${studentAns?.marksAwarded ?? 1})';
    } else {
      badgeColor = const Color(0xFFDC2626);
      badgeBg = const Color(0xFFFEE2E2);
      badgeIcon = Icons.cancel_rounded;
      badgeText = 'Dogoggora (0)';
    }

    return Builder(
      builder: (context) => Container(
        margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCorrect
              ? const Color(0xFF86EFAC)
              : (isAnswered ? const Color(0xFFFCA5A5) : const Color(0xFFCBD5E1)),
          width: 1.2,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Question number & Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Gaaffii $number / ${exam.questions.length}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badgeIcon, size: 14, color: badgeColor),
                    const SizedBox(width: 4),
                    Text(
                      badgeText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: badgeColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),

          // Question Text
          Text(
            question.questionText,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary(context),
              height: 1.35,
            ),
          ),

          // Arabic Text if available (RTL)
          if (question.questionArabic != null && question.questionArabic!.isNotEmpty) ...[
            SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border(context)),
              ),
              child: Text(
                question.questionArabic!,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'ScheherazadeNew',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary(context),
                  height: 1.6,
                ),
              ),
            ),
          ],
          SizedBox(height: 12),

          // Options Breakdown
          ...question.options.asMap().entries.map((optEntry) {
            final optIdx = optEntry.key;
            final optText = optEntry.value;

            final isSelectedByStudent = studentAns?.selectedOptionIndex == optIdx;
            final isCorrectOption = question.correctOptionIndex == optIdx;

            Color optBorder = const Color(0xFFE2E8F0);
            Color optBg = Colors.white;
            Color optTextColor = AppColors.textPrimary(context);
            IconData? optIcon;
            Color? optIconColor;

            if (isCorrectOption) {
              optBorder = const Color(0xFF16A34A);
              optBg = const Color(0xFFDCFCE7);
              optTextColor = const Color(0xFF14532D);
              optIcon = Icons.check_circle_rounded;
              optIconColor = const Color(0xFF16A34A);
            } else if (isSelectedByStudent && !isCorrect) {
              optBorder = const Color(0xFFDC2626);
              optBg = const Color(0xFFFEE2E2);
              optTextColor = const Color(0xFF7F1D1D);
              optIcon = Icons.cancel_rounded;
              optIconColor = const Color(0xFFDC2626);
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: optBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: optBorder, width: isCorrectOption || isSelectedByStudent ? 1.5 : 1),
              ),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelectedByStudent ? optBorder : const Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      String.fromCharCode(65 + optIdx), // A, B, C, D
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isSelectedByStudent ? Colors.white : const Color(0xFF475569),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      optText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isCorrectOption || isSelectedByStudent ? FontWeight.bold : FontWeight.w500,
                        color: optTextColor,
                      ),
                    ),
                  ),
                  if (optIcon != null) ...[
                    const SizedBox(width: 6),
                    Icon(optIcon, size: 16, color: optIconColor),
                  ],
                ],
              ),
            );
          }),

          // Pedagogical Explanation Card
          if (question.explanation.isNotEmpty) ...[
            SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceBg(context),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline_rounded, size: 14, color: Color(0xFF16A34A)),
                      SizedBox(width: 6),
                      Text(
                        'Ibsa Deebii Sirrii (Explanation):',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF166534),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    question.explanation,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF14532D),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      ),
    );
  }
}
