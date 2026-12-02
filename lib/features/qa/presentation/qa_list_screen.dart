import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/course_model.dart';
import '../../../core/models/qa_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/auth_required_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../../courses/providers/courses_provider.dart';
import '../providers/qa_provider.dart';
import 'ask_question_screen.dart';
import 'qa_admin_dashboard_screen.dart';
import 'qa_drafts_screen.dart';
import 'qa_knowledge_library_screen.dart';
import 'qa_question_detail_screen.dart';

class QaListScreen extends StatefulWidget {
  const QaListScreen({super.key, this.initialQuestionId});

  final String? initialQuestionId;

  @override
  State<QaListScreen> createState() => _QaListScreenState();
}

class _QaListScreenState extends State<QaListScreen> {
  final _searchController = TextEditingController();
  int _selectedTab = 0;
  String? _selectedSubjectId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      if (auth.isVisitor &&
          !(SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady)) {
        return;
      }
      context.read<QaProvider>().load(
        studentId: auth.isAuthenticated ? auth.currentUser?.id : null,
        isTeacher: auth.currentUser?.role == UserRole.teacher,
        isAdmin: auth.currentUser?.role == UserRole.admin,
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showAskQuestionSheet() async {
    final auth = context.read<AuthProvider>();
    final loc = AppLocalizations.of(context);
    final user = auth.currentUser;

    if (user == null || user.role != UserRole.student) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.translate('qaSignInRequired'))),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AskQuestionScreen()),
    );
  }

  Future<void> _search() => context.read<QaProvider>().searchPublicQuestions(
    query: _searchController.text,
    subjectId: _selectedSubjectId,
  );

  Future<void> _showAnswerSheet(QuestionModel question) async {
    final provider = context.read<QaProvider>();
    final loc = AppLocalizations.of(context);
    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AnswerQuestionSheet(
        loc: loc,
        requiresVerification: question.requiresVerification,
        onSubmit: (answerText) => provider.submitAnswer(
          questionId: question.id,
          answerText: answerText,
          requiresVerification: question.requiresVerification,
        ),
      ),
    );
    if (submitted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            loc.translate(
              question.requiresVerification
                  ? 'qaAnswerAwaitingVerification'
                  : 'qaAnswerPublished',
            ),
          ),
        ),
      );
    } else if (mounted && provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.translate('qaActionFailed'))));
    }
  }

  Future<void> _showAssignTeacherDialog(QuestionModel question) async {
    final provider = context.read<QaProvider>();
    final loc = AppLocalizations.of(context);
    final subjectId = question.subjectId;
    if (subjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.translate('qaSubjectRequiredForAssignment')),
        ),
      );
      return;
    }

    try {
      final teachers = await provider.getQualifiedTeachers(subjectId);
      if (!mounted) return;
      if (teachers.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.translate('qaNoQualifiedTeacher'))),
        );
        return;
      }

      String? selectedTeacherId;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(loc.translate('qaAssignTeacher')),
            content: DropdownButtonFormField<String>(
              initialValue: selectedTeacherId,
              decoration: InputDecoration(
                labelText: loc.translate('qaSelectTeacher'),
              ),
              items: teachers
                  .map(
                    (teacher) => DropdownMenuItem(
                      value: teacher.id,
                      child: Text(teacher.fullName),
                    ),
                  )
                  .toList(),
              onChanged: (value) =>
                  setDialogState(() => selectedTeacherId = value),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(loc.translate('cancel')),
              ),
              FilledButton(
                onPressed: selectedTeacherId == null
                    ? null
                    : () => Navigator.of(dialogContext).pop(true),
                child: Text(loc.translate('submit')),
              ),
            ],
          ),
        ),
      );

      if (confirmed == true && selectedTeacherId != null) {
        final assigned = await provider.assignQuestion(
          questionId: question.id,
          teacherId: selectedTeacherId!,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              loc.translate(assigned ? 'qaAssignmentSaved' : 'qaActionFailed'),
            ),
          ),
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Loading qualified Q&A teachers failed: $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.translate('qaActionFailed'))),
        );
      }
    }
  }

  Future<void> _showPublicReviewDialog(QuestionModel question) async {
    final provider = context.read<QaProvider>();
    final loc = AppLocalizations.of(context);
    final controller = TextEditingController(text: question.questionText);
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(loc.translate('qaReviewPublicQuestion')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(loc.translate('qaReviewInstruction')),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              minLines: 3,
              maxLines: 6,
              maxLength: 6000,
              decoration: InputDecoration(
                labelText: loc.translate('qaPublicQuestionText'),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(loc.translate('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(loc.translate('qaApprovePublic')),
          ),
        ],
      ),
    );
    if (approved == true) {
      final succeeded = await provider.approvePublicQuestion(
        questionId: question.id,
        sanitizedText: controller.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              loc.translate(
                succeeded ? 'qaPublicApprovalSaved' : 'qaActionFailed',
              ),
            ),
          ),
        );
      }
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    if (auth.isVisitor &&
        !(SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady)) {
      return const AuthRequiredPage();
    }
    final provider = context.watch<QaProvider>();
    final user = auth.currentUser;
    final isTeacher = user?.role == UserRole.teacher;
    final isAdmin = user?.role == UserRole.admin;

    return Theme(
      data: AppTheme.lightTheme,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg(context),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SegmentedButton<int>(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? AppColors.primary
                        : Colors.white,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? Colors.white
                        : AppColors.textPrimary(context),
                  ),
                  side: WidgetStateProperty.all(
                    BorderSide(color: AppColors.border(context)),
                  ),
                ),
                segments: [
                  ButtonSegment(
                    value: 0,
                    label: Text(
                      loc.translate(
                        isAdmin
                            ? 'qaAdminInbox'
                            : isTeacher
                            ? 'qaAssignedQuestions'
                            : 'qaMyQuestions',
                      ),
                    ),
                    icon: const Icon(Icons.person_outline_rounded),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text(loc.translate('qaPublicQuestions')),
                    icon: const Icon(Icons.public_rounded),
                  ),
                ],
                selected: {_selectedTab},
                onSelectionChanged: (selection) =>
                    setState(() => _selectedTab = selection.first),
              ),
            ),
            if (_selectedTab == 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      style: TextStyle(color: AppColors.textPrimary(context)),
                      onSubmitted: (_) => _search(),
                      decoration: InputDecoration(
                        hintText: loc.translate('qaSearchHint'),
                        hintStyle: const TextStyle(color: Colors.black54),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.primary,
                        ),
                        suffixIcon: IconButton(
                          tooltip: loc.translate('search'),
                          onPressed: _search,
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedSubjectId ?? '',
                      decoration: InputDecoration(
                        labelText: loc.translate('qaFilterBySubject'),
                        border: const OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: '',
                          child: Text(loc.translate('all')),
                        ),
                        ...provider.subjects.map(
                          (subject) => DropdownMenuItem(
                            value: subject.id,
                            child: Text(subject.name),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        _selectedSubjectId = value == null || value.isEmpty
                            ? null
                            : value;
                        _search();
                      },
                    ),
                  ],
                ),
              ),
            if (provider.errorMessage != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE7B86A)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.primaryDark,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        loc.translate('qaBackendUnavailable'),
                        style: TextStyle(
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        final auth = context.read<AuthProvider>();
                        provider.load(
                          studentId: auth.isAuthenticated
                              ? auth.currentUser?.id
                              : null,
                          isTeacher: auth.currentUser?.role == UserRole.teacher,
                          isAdmin: auth.currentUser?.role == UserRole.admin,
                        );
                      },
                      child: Text(loc.translate('retry')),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: provider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : _buildQuestions(context, loc, provider),
            ),
          ],
        ),
        floatingActionButton: user?.role == UserRole.student
            ? FloatingActionButton.extended(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.help_outline_rounded),
                label: Text(loc.translate('askQuestion')),
                onPressed: _showAskQuestionSheet,
              )
            : isAdmin
            ? FloatingActionButton(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                child: const Icon(Icons.dashboard_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const QaAdminDashboardScreen(),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildQuestions(
    BuildContext context,
    AppLocalizations loc,
    QaProvider provider,
  ) {
    final isTeacher =
        context.read<AuthProvider>().currentUser?.role == UserRole.teacher;
    final isAdmin =
        context.read<AuthProvider>().currentUser?.role == UserRole.admin;
    final visibleQuestions = _selectedTab == 0
        ? (isAdmin
              ? provider.adminQuestions
              : isTeacher
              ? provider.assignedQuestions
              : provider.myQuestions)
        : provider.publicQuestions;
    final questions = widget.initialQuestionId == null
        ? visibleQuestions
        : visibleQuestions
              .where((question) => question.id == widget.initialQuestionId)
              .toList();
    if (questions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _selectedTab == 0
                    ? Icons.question_answer_outlined
                    : Icons.public_off_rounded,
                size: 44,
                color: AppColors.primary.withValues(alpha: 0.55),
              ),
              const SizedBox(height: 12),
              Text(
                _selectedTab == 0
                    ? loc.translate(
                        isAdmin
                            ? 'qaNoAdminQuestions'
                            : isTeacher
                            ? 'qaNoAssignedQuestions'
                            : 'qaNoQuestions',
                      )
                    : loc.translate('qaNoPublicQuestions'),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () {
        final auth = context.read<AuthProvider>();
        return provider.load(
          studentId: auth.isAuthenticated ? auth.currentUser?.id : null,
          isTeacher: auth.currentUser?.role == UserRole.teacher,
          isAdmin: auth.currentUser?.role == UserRole.admin,
        );
      },
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: questions.length,
        itemBuilder: (context, index) => _QuestionCard(
          question: questions[index],
          loc: loc,
          isPublic: _selectedTab == 1,
          onAnswer: isTeacher ? () => _showAnswerSheet(questions[index]) : null,
          onAssign: isAdmin
              ? () => _showAssignTeacherDialog(questions[index])
              : null,
          onReview:
              isAdmin && questions[index].visibilityStatus == 'pending_review'
              ? () => _showPublicReviewDialog(questions[index])
              : null,
        ),
      ),
    );
  }
}

typedef _QuestionSubmit = Future<bool> Function({
  required String questionText,
  String? subjectId,
  String? topic,
  String? courseId,
  required bool requestPublicReview,
});

class _AskQuestionSheet extends StatefulWidget {
  const _AskQuestionSheet({
    required this.loc,
    required this.subjects,
    required this.courses,
    required this.onSubmit,
  });

  final AppLocalizations loc;
  final List<QaSubject> subjects;
  final List<CourseModel> courses;
  final _QuestionSubmit onSubmit;

  @override
  State<_AskQuestionSheet> createState() => _AskQuestionSheetState();
}

class _AskQuestionSheetState extends State<_AskQuestionSheet> {
  final _questionController = TextEditingController();
  final _topicController = TextEditingController();
  String? _subjectId;
  String? _courseId;
  bool _requestPublicReview = false;
  bool _isSubmitting = false;
  bool _hasError = false;

  @override
  void dispose() {
    _questionController.dispose();
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _questionController.text.trim();
    if (text.length < 10) {
      setState(() => _hasError = true);
      return;
    }
    setState(() {
      _isSubmitting = true;
      _hasError = false;
    });
    final succeeded = await widget.onSubmit(
      questionText: text,
      subjectId: _subjectId,
      topic: _topicController.text.trim().isEmpty
          ? null
          : _topicController.text.trim(),
      courseId: _courseId,
      requestPublicReview: _requestPublicReview,
    );
    if (!mounted) return;
    if (succeeded) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _isSubmitting = false;
        _hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.loc;
    final mediaQuery = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: mediaQuery.size.height * 0.88),
        decoration: BoxDecoration(
          color: AppColors.cardBg(context),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                loc.translate('askQuestion'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String?>(
                initialValue: _subjectId,
                decoration: InputDecoration(
                  labelText: loc.translate('qaSubject'),
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(loc.translate('qaNoSubject')),
                  ),
                  ...widget.subjects.map(
                    (subject) => DropdownMenuItem<String?>(
                      value: subject.id,
                      child: Text(subject.name),
                    ),
                  ),
                ],
                onChanged: _isSubmitting
                    ? null
                    : (value) => setState(() => _subjectId = value),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: _courseId,
                decoration: InputDecoration(
                  labelText: loc.translate('courses'),
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(loc.translate('qaNoCourse')),
                  ),
                  ...widget.courses.map(
                    (course) => DropdownMenuItem<String?>(
                      value: course.id,
                      child: Text(course.title),
                    ),
                  ),
                ],
                onChanged: _isSubmitting
                    ? null
                    : (value) => setState(() => _courseId = value),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _topicController,
                enabled: !_isSubmitting,
                decoration: InputDecoration(
                  labelText: loc.translate('qaTopicOptional'),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _questionController,
                enabled: !_isSubmitting,
                minLines: 4,
                maxLines: 7,
                maxLength: 6000,
                decoration: InputDecoration(
                  labelText: loc.translate('qaQuestionText'),
                  hintText: loc.translate('qaQuestionHint'),
                  border: const OutlineInputBorder(),
                  errorText: _hasError
                      ? loc.translate('qaQuestionError')
                      : null,
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _requestPublicReview,
                onChanged: _isSubmitting
                    ? null
                    : (value) =>
                          setState(() => _requestPublicReview = value ?? false),
                title: Text(loc.translate('qaPublicReviewRequest')),
                subtitle: Text(loc.translate('qaPublicReviewNote')),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              if (_hasError && _questionController.text.trim().length >= 10)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    loc.translate('qaActionFailed'),
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(loc.translate('submit')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.loc,
    required this.isPublic,
    this.onAnswer,
    this.onAssign,
    this.onReview,
  });

  final QuestionModel question;
  final AppLocalizations loc;
  final bool isPublic;
  final VoidCallback? onAnswer;
  final VoidCallback? onAssign;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context)
        .formatShortDate(question.createdAt);
    final course = question.courseId == null
        ? question.courseTitle
        : context
              .read<CoursesProvider>()
              .getCourseById(question.courseId!)
              ?.title;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A202C);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      color: cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => QaQuestionDetailScreen(question: question),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (question.subjectName != null)
                    _Tag(label: question.subjectName!),
                  if (course != null) _Tag(label: course),
                  _Tag(
                    label: loc.translate(
                      _statusTranslationKey(question.status),
                    ),
                    color: AppColors.primaryContainer,
                  ),
                  if (question.visibilityStatus == 'pending_review' &&
                      !isPublic)
                    _Tag(label: loc.translate('qaPublicReviewPending')),
                  if (question.visibilityStatus == 'approved' && !isPublic)
                    _Tag(label: loc.translate('qaPublicReviewApproved')),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                question.questionText,
                style: TextStyle(fontSize: 15, height: 1.45, color: textColor),
              ),
              if (question.topic != null && question.topic!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '${loc.translate('qaTopic')}: ${question.topic}',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                date,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              if (question.isAnswered) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.translate('qaAnswer'),
                        style: const TextStyle(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        question.answerText!,
                        style: const TextStyle(height: 1.45),
                      ),
                    ],
                  ),
                ),
              ],
              if (onAnswer != null && question.answerStatus == null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: onAnswer,
                    icon: const Icon(Icons.reply_rounded),
                    label: Text(loc.translate('qaWriteAnswer')),
                  ),
                ),
              ],
              if (onAnswer != null &&
                  question.answerStatus == 'pending_verification') ...[
                const SizedBox(height: 8),
                Text(
                  loc.translate('qaAnswerAwaitingVerification'),
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (onAssign != null || onReview != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    if (onAssign != null)
                      OutlinedButton.icon(
                        onPressed: onAssign,
                        icon: const Icon(Icons.assignment_ind_outlined),
                        label: Text(loc.translate('qaAssignTeacher')),
                      ),
                    if (onReview != null)
                      FilledButton.tonalIcon(
                        onPressed: onReview,
                        icon: const Icon(Icons.visibility_outlined),
                        label: Text(loc.translate('qaReviewPublicQuestion')),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _statusTranslationKey(QuestionStatus status) => switch (status) {
    QuestionStatus.sent => 'qaStatusSent',
    QuestionStatus.pending => 'qaStatusPending',
    QuestionStatus.assigned => 'qaStatusAssigned',
    QuestionStatus.inProgress => 'qaStatusInProgress',
    QuestionStatus.pendingVerification => 'qaStatusPendingVerification',
    QuestionStatus.answered => 'qaStatusAnswered',
    QuestionStatus.rejected => 'qaStatusRejected',
    QuestionStatus.returnedForClarification =>
      'qaStatusReturnedForClarification',
    QuestionStatus.closed => 'qaStatusClosed',
  };
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, this.color = const Color(0xFFF2F4F2)});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        color: AppColors.primaryDark,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

typedef _AnswerSubmit = Future<bool> Function(String answerText);

class _AnswerQuestionSheet extends StatefulWidget {
  const _AnswerQuestionSheet({
    required this.loc,
    required this.requiresVerification,
    required this.onSubmit,
  });

  final AppLocalizations loc;
  final bool requiresVerification;
  final _AnswerSubmit onSubmit;

  @override
  State<_AnswerQuestionSheet> createState() => _AnswerQuestionSheetState();
}

class _AnswerQuestionSheetState extends State<_AnswerQuestionSheet> {
  final _answerController = TextEditingController();
  bool _isSubmitting = false;
  bool _hasError = false;

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _answerController.text.trim();
    if (text.isEmpty) {
      setState(() => _hasError = true);
      return;
    }
    setState(() {
      _isSubmitting = true;
      _hasError = false;
    });
    final succeeded = await widget.onSubmit(text);
    if (!mounted) return;
    if (succeeded) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _isSubmitting = false;
        _hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.loc;
    final mediaQuery = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg(context),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                loc.translate('qaWriteAnswer'),
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (widget.requiresVerification) ...[
                const SizedBox(height: 8),
                Text(loc.translate('qaVerificationRequired')),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _answerController,
                enabled: !_isSubmitting,
                minLines: 5,
                maxLines: 9,
                maxLength: 12000,
                decoration: InputDecoration(
                  hintText: loc.translate('qaAnswerHint'),
                  errorText: _hasError ? loc.translate('qaActionFailed') : null,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(loc.translate('submit')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
