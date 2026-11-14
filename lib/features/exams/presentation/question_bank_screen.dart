import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/exam_model.dart';
import '../../../core/models/question_bank_model.dart';
import '../providers/exam_provider.dart';

class QuestionBankScreen extends StatefulWidget {
  const QuestionBankScreen({super.key});

  @override
  State<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends State<QuestionBankScreen> {
  final TextEditingController _searchController = TextEditingController();
  QuestionType? _selectedTypeFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().loadQuestionBank();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCreateQuestionDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final questionTextCtrl = TextEditingController();
    final arabicTextCtrl = TextEditingController();
    final topicCtrl = TextEditingController(text: 'Usuul As-Salaasah');
    final chapterCtrl = TextEditingController(text: 'Darsii 1');
    final explanationCtrl = TextEditingController();
    int marks = 1;

    QuestionType qType = QuestionType.multipleChoice;
    DifficultyLevel difficulty = DifficultyLevel.medium;

    final opt1Ctrl = TextEditingController();
    final opt2Ctrl = TextEditingController();
    final opt3Ctrl = TextEditingController();
    final opt4Ctrl = TextEditingController();
    int correctIndex = 0;
    bool trueFalseAnswer = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final mediaQuery = MediaQuery.of(ctx);
          return Padding(
            padding: EdgeInsets.only(
              bottom: mediaQuery.viewInsets.bottom,
              left: 20,
              right: 20,
              top: 16,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Gaaffii Haaraa Dabali (Add Question)',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Topic & Chapter
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: topicCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Mata duree (Topic)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            validator: (v) => v == null || v.isEmpty ? 'Dirqama' : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: chapterCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Darsii (Lesson)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Question Type & Difficulty
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<QuestionType>(
                            value: qType,
                            decoration: const InputDecoration(
                              labelText: 'Gosa Gaaffii',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            items: const [
                              DropdownMenuItem(value: QuestionType.multipleChoice, child: Text('Multiple Choice')),
                              DropdownMenuItem(value: QuestionType.trueFalse, child: Text('True / False')),
                              DropdownMenuItem(value: QuestionType.shortAnswer, child: Text('Short Answer')),
                            ],
                            onChanged: (val) {
                              if (val != null) setDialogState(() => qType = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<DifficultyLevel>(
                            value: difficulty,
                            decoration: const InputDecoration(
                              labelText: 'Sadarkaa (Difficulty)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            items: const [
                              DropdownMenuItem(value: DifficultyLevel.easy, child: Text('Salphaa (Easy)')),
                              DropdownMenuItem(value: DifficultyLevel.medium, child: Text('Giddu-galeessa')),
                              DropdownMenuItem(value: DifficultyLevel.hard, child: Text('Cimaa (Hard)')),
                            ],
                            onChanged: (val) {
                              if (val != null) setDialogState(() => difficulty = val);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Question Text (Afaan Oromoo)
                    TextFormField(
                      controller: questionTextCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Gaaffii (Afaan Oromoo)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Gaaffiin dirqama' : null,
                    ),
                    const SizedBox(height: 10),

                    // Question Text (Arabic optional)
                    TextFormField(
                      controller: arabicTextCtrl,
                      textDirection: TextDirection.rtl,
                      decoration: const InputDecoration(
                        labelText: 'نص السؤال بالعربية (Optional)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Options depending on Type
                    if (qType == QuestionType.multipleChoice) ...[
                      const Text('Filannoowwan (Options):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(height: 6),
                      _buildOptionInput('A', opt1Ctrl, 0, correctIndex, (i) => setDialogState(() => correctIndex = i)),
                      const SizedBox(height: 6),
                      _buildOptionInput('B', opt2Ctrl, 1, correctIndex, (i) => setDialogState(() => correctIndex = i)),
                      const SizedBox(height: 6),
                      _buildOptionInput('C', opt3Ctrl, 2, correctIndex, (i) => setDialogState(() => correctIndex = i)),
                      const SizedBox(height: 6),
                      _buildOptionInput('D', opt4Ctrl, 3, correctIndex, (i) => setDialogState(() => correctIndex = i)),
                    ] else if (qType == QuestionType.trueFalse) ...[
                      Row(
                        children: [
                          const Text('Deebii Sirrii:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(width: 14),
                          ChoiceChip(
                            label: const Text('Dhugaa (True)'),
                            selected: trueFalseAnswer == true,
                            onSelected: (_) => setDialogState(() => trueFalseAnswer = true),
                          ),
                          const SizedBox(width: 10),
                          ChoiceChip(
                            label: const Text('Soba (False)'),
                            selected: trueFalseAnswer == false,
                            onSelected: (_) => setDialogState(() => trueFalseAnswer = false),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 10),

                    // Explanation field
                    TextFormField(
                      controller: explanationCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Ibsa Deebii Sirrii (Explanation)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () async {
                          if (formKey.currentState?.validate() ?? false) {
                            List<String> options = [];
                            if (qType == QuestionType.multipleChoice) {
                              options = [
                                opt1Ctrl.text.trim().isEmpty ? 'Filannoo A' : opt1Ctrl.text.trim(),
                                opt2Ctrl.text.trim().isEmpty ? 'Filannoo B' : opt2Ctrl.text.trim(),
                                if (opt3Ctrl.text.trim().isNotEmpty) opt3Ctrl.text.trim(),
                                if (opt4Ctrl.text.trim().isNotEmpty) opt4Ctrl.text.trim(),
                              ];
                            } else if (qType == QuestionType.trueFalse) {
                              options = ['Dhugaa (True)', 'Soba (False)'];
                            }

                            final newQuestion = QuestionBankItemModel(
                              id: 'qb_${DateTime.now().millisecondsSinceEpoch}',
                              courseId: 'c_01',
                              courseTitle: 'Aqiidaa: Usuul Al-Thalaatha',
                              subjectTopic: topicCtrl.text.trim(),
                              chapterOrLesson: chapterCtrl.text.trim(),
                              questionText: questionTextCtrl.text.trim(),
                              questionArabic: arabicTextCtrl.text.trim().isEmpty ? null : arabicTextCtrl.text.trim(),
                              questionType: qType,
                              difficulty: difficulty,
                              marks: marks,
                              options: options,
                              correctOptionIndex: qType == QuestionType.multipleChoice ? correctIndex : (trueFalseAnswer ? 0 : 1),
                              correctBooleanAnswer: qType == QuestionType.trueFalse ? trueFalseAnswer : null,
                              explanation: explanationCtrl.text.trim(),
                              createdAt: DateTime.now(),
                            );

                            await context.read<ExamProvider>().addQuestionToBank(newQuestion);
                            if (mounted) {
                              Navigator.of(ctx).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Gaaffiin kuusaa keessatti milkaa\'inaan kuufameera!'),
                                  backgroundColor: AppColors.primary,
                                ),
                              );
                            }
                          }
                        },
                        child: const Text('Kuusaa Keessatti Olkaa\'i', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOptionInput(
    String letter,
    TextEditingController controller,
    int index,
    int selectedIndex,
    ValueChanged<int> onSelected,
  ) {
    final isCorrect = selectedIndex == index;
    return Row(
      children: [
        IconButton(
          icon: Icon(
            isCorrect ? Icons.radio_button_checked : Icons.radio_button_off,
            color: isCorrect ? AppColors.primary : Colors.grey,
            size: 20,
          ),
          onPressed: () => onSelected(index),
        ),
        Expanded(
          child: TextFormField(
            controller: controller,
            decoration: InputDecoration(
              labelText: 'Filannoo $letter',
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }

  void _showPreviewDialog(BuildContext context, QuestionBankItemModel question) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.visibility_rounded, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              question.subjectTopic,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question.questionText,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            if (question.questionArabic != null) ...[
              const SizedBox(height: 8),
              Text(
                question.questionArabic!,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontFamily: 'ScheherazadeNew', fontSize: 16),
              ),
            ],
            const SizedBox(height: 12),
            ...question.options.asMap().entries.map((entry) {
              final isCorrect = question.correctOptionIndex == entry.key;
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isCorrect ? const Color(0xFFDCFCE7) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: isCorrect ? const Color(0xFF16A34A) : const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Text(
                      String.fromCharCode(65 + entry.key),
                      style: TextStyle(fontWeight: FontWeight.bold, color: isCorrect ? const Color(0xFF16A34A) : Colors.black),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(entry.value, style: TextStyle(color: isCorrect ? const Color(0xFF14532D) : Colors.black)),
                    ),
                    if (isCorrect) const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF16A34A)),
                  ],
                ),
              );
            }),
            if (question.explanation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Ibsa: ${question.explanation}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF15803D), fontStyle: FontStyle.italic),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cufi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final examProv = context.watch<ExamProvider>();
    final bankQuestions = examProv.questionBank;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Kuusaa Gaaffiilee (Question Bank)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Gaaffii Dabali', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => _showCreateQuestionDialog(context),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search & Filter header
            Container(
              padding: const EdgeInsets.all(14),
              color: Colors.white,
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Gaaffii barbaadaa...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      isDense: true,
                    ),
                    onChanged: (val) {
                      examProv.loadQuestionBank(query: val);
                    },
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('Hunda'),
                          selected: _selectedTypeFilter == null,
                          onSelected: (_) {
                            setState(() => _selectedTypeFilter = null);
                            examProv.loadQuestionBank();
                          },
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: const Text('Multiple Choice'),
                          selected: _selectedTypeFilter == QuestionType.multipleChoice,
                          onSelected: (_) {
                            setState(() => _selectedTypeFilter = QuestionType.multipleChoice);
                            examProv.loadQuestionBank(type: QuestionType.multipleChoice);
                          },
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: const Text('True / False'),
                          selected: _selectedTypeFilter == QuestionType.trueFalse,
                          onSelected: (_) {
                            setState(() => _selectedTypeFilter = QuestionType.trueFalse);
                            examProv.loadQuestionBank(type: QuestionType.trueFalse);
                          },
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: const Text('Short Answer'),
                          selected: _selectedTypeFilter == QuestionType.shortAnswer,
                          onSelected: (_) {
                            setState(() => _selectedTypeFilter = QuestionType.shortAnswer);
                            examProv.loadQuestionBank(type: QuestionType.shortAnswer);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // List of Questions
            Expanded(
              child: bankQuestions.isEmpty
                  ? const Center(child: Text('Gaaffileen hin argamne.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: bankQuestions.length,
                      itemBuilder: (ctx, idx) {
                        final q = bankQuestions[idx];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryContainer,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      q.chapterOrLesson,
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      q.questionType.name,
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(Icons.visibility_outlined, size: 18, color: AppColors.primary),
                                    onPressed: () => _showPreviewDialog(context, q),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.rubyRed),
                                    onPressed: () => examProv.deleteQuestionFromBank(q.id),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                q.questionText,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimaryLight),
                              ),
                              if (q.questionArabic != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  q.questionArabic!,
                                  textDirection: TextDirection.rtl,
                                  style: const TextStyle(fontSize: 14, fontFamily: 'ScheherazadeNew'),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Text(
                                'Filannoowwan: ${q.options.length} | Qabxii: ${q.marks}',
                                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
