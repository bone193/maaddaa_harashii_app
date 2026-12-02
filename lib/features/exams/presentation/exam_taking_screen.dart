import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/exam_model.dart';
import '../providers/exam_provider.dart';
import 'mock_exam_result_screen.dart';

class ExamTakingScreen extends StatelessWidget {
  final ExamModel exam;

  const ExamTakingScreen({
    super.key,
    required this.exam,
  });

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _showQuestionPalette(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final examProv = context.watch<ExamProvider>();
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tarree Gaaffiilee (Questions Palette)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Legend
              Row(
                children: [
                  _buildLegendItem(const Color(0xFF16A34A), 'Deebifameera'),
                  const SizedBox(width: 12),
                  _buildLegendItem(const Color(0xFFD97706), 'Mallatteeffameera'),
                  const SizedBox(width: 12),
                  _buildLegendItem(const Color(0xFFCBD5E1), 'Kan Hin Deebifamin'),
                ],
              ),
              const SizedBox(height: 16),

              // Grid of questions
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(exam.questions.length, (idx) {
                  final q = exam.questions[idx];
                  final ans = examProv.currentAnswers[q.id];
                  final isAnswered = ans?.isAnswered ?? false;
                  final isFlagged = ans?.flaggedForReview ?? false;
                  final isCurrent = examProv.currentQuestionIndex == idx;

                  Color bg = const Color(0xFFF1F5F9);
                  Color textCol = const Color(0xFF475569);
                  Border? border;

                  if (isFlagged) {
                    bg = const Color(0xFFFEF3C7);
                    textCol = const Color(0xFFB45309);
                  } else if (isAnswered) {
                    bg = const Color(0xFFDCFCE7);
                    textCol = const Color(0xFF16A34A);
                  }

                  if (isCurrent) {
                    border = Border.all(color: AppColors.primary, width: 2);
                  }

                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      examProv.goToQuestion(idx);
                      Navigator.of(ctx).pop();
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(10),
                        border: border,
                      ),
                      child: Text(
                        '${idx + 1}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: textCol,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
      ],
    );
  }

  void _showSubmitConfirmationDialog(BuildContext context, ExamProvider examProv) {
    final unanswered = examProv.unansweredCountInSession;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.send_rounded, color: AppColors.primary, size: 22),
            SizedBox(width: 8),
            Text(
              'Qormaata Xumuruu?',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Deebii keessan erguuf qophiidhaa? Erga ergitee booda deebitanii sirreessuu hin dandeessan.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary(context)),
            ),
            if (unanswered > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Color(0xFFB45309), size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Hubachiisa: Gaaffileen $unanswered osoo hin deebisamin hafan jiru!',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Dhiisi (Cancel)'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final result = await examProv.submitCurrentExam();
              if (result != null && context.mounted) {
                if (exam.isMock) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => MockExamResultScreen(
                        attempt: result,
                        exam: exam,
                      ),
                    ),
                  );
                } else {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Qormaanni Idilee milkaa\'inaan ergamerra!'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                }
              }
            },
            child: const Text('Eeyyee, Ergi', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final examProv = context.watch<ExamProvider>();
    final currentIndex = examProv.currentQuestionIndex;
    final totalQuestions = exam.questions.length;

    if (totalQuestions == 0) {
      return const Scaffold(
        body: Center(child: Text('Gaaffileen hin jiran.')),
      );
    }

    final question = exam.questions[currentIndex];
    final answer = examProv.currentAnswers[question.id];
    final isFlagged = answer?.flaggedForReview ?? false;

    final progressRatio = (currentIndex + 1) / totalQuestions;
    final secondsRemaining = examProv.secondsRemaining;
    final isLowTime = secondsRemaining <= 180 && secondsRemaining > 0; // <= 3 mins

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Qormaata Keessaa Ba\'uu?'),
            content: const Text(
              'Yoo baatan deebiin keessan ni bada. Ba\'uu barbaadduu?',
              style: TextStyle(fontSize: 13),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Itti Fufi'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.rubyRed),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Ba\'i', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
        if (shouldExit == true && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.textPrimary(context),
          elevation: 0.5,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              final navigator = Navigator.of(context);
              final canPop = await Navigator.of(context).maybePop();
              if (!canPop) navigator.pop();
            },
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                exam.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              Text(
                exam.courseTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
            ],
          ),
          actions: [
            // Timer Badge
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isLowTime ? const Color(0xFFFEE2E2) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
                border: isLowTime ? Border.all(color: const Color(0xFFF87171)) : null,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 15,
                    color: isLowTime ? const Color(0xFFDC2626) : const Color(0xFF475569),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatTime(secondsRemaining),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: isLowTime ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),

            // Palette Sheet Trigger
            IconButton(
              tooltip: 'Questions Palette',
              icon: const Icon(Icons.grid_view_rounded, size: 20),
              onPressed: () => _showQuestionPalette(context),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Linear Progress Bar
              LinearProgressIndicator(
                value: progressRatio,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 4,
              ),

              // Main Question Content Area
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Question Counter & Flag
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Gaaffii ${currentIndex + 1} / $totalQuestions',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => examProv.toggleFlagQuestion(question.id),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: isFlagged ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                                border: isFlagged ? Border.all(color: const Color(0xFFF59E0B)) : null,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isFlagged ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                    size: 15,
                                    color: isFlagged ? const Color(0xFFB45309) : const Color(0xFF64748B),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isFlagged ? 'Mallatteeffame' : 'Mallatteessi',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isFlagged ? const Color(0xFFB45309) : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),

                      // Question Text
                      Text(
                        question.questionText,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary(context),
                          height: 1.4,
                        ),
                      ),

                      // Arabic Text (RTL)
                      if (question.questionArabic != null && question.questionArabic!.isNotEmpty) ...[
                        SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.cardBg(context),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border(context)),
                          ),
                          child: Text(
                            question.questionArabic!,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: 'ScheherazadeNew',
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary(context),
                              height: 1.7,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),

                      // Question Type Answer Interface
                      if (question.questionType == QuestionType.multipleChoice ||
                          question.questionType == QuestionType.trueFalse) ...[
                        ...question.options.asMap().entries.map((optEntry) {
                          final optIdx = optEntry.key;
                          final optText = optEntry.value;
                          final isSelected = answer?.selectedOptionIndex == optIdx;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => examProv.selectOption(question.id, optIdx),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFFDCFCE7) : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? AppColors.primary : const Color(0xFFE2E8F0),
                                    width: isSelected ? 2 : 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.02),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: isSelected ? AppColors.primary : const Color(0xFFF1F5F9),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        String.fromCharCode(65 + optIdx),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected ? Colors.white : const Color(0xFF475569),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        optText,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                                          color: isSelected ? const Color(0xFF14532D) : AppColors.textPrimary(context),
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: AppColors.primary,
                                        size: 20,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ] else ...[
                        // Short Answer / Essay Field
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.cardBg(context),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: TextField(
                            maxLines: 5,
                            decoration: const InputDecoration(
                              hintText: 'Deebii keessan asitti barreessaa...',
                              border: InputBorder.none,
                            ),
                            controller: TextEditingController(text: answer?.textAnswer ?? '')
                              ..selection = TextSelection.collapsed(offset: (answer?.textAnswer ?? '').length),
                            onChanged: (text) => examProv.setTextAnswer(question.id, text),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Bottom Navigation Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.cardBg(context),
                  border: Border(top: BorderSide(color: AppColors.border(context))),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Previous Button
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF475569),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: currentIndex > 0 ? () => examProv.previousQuestion() : null,
                      icon: const Icon(Icons.arrow_back_rounded, size: 16),
                      label: const Text('Duraa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                    const Spacer(),

                    // Next / Submit Button
                    if (currentIndex < totalQuestions - 1) ...[
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => examProv.nextQuestion(),
                        label: const Text('Itti Fufi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                      ),
                    ] else ...[
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => _showSubmitConfirmationDialog(context, examProv),
                        icon: const Icon(Icons.check_rounded, size: 16),
                        label: const Text(
                          'Xumuri fi Ergi',
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
