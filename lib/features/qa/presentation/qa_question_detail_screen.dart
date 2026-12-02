import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/models/qa_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/qa_provider.dart';

class QaQuestionDetailScreen extends StatefulWidget {
  const QaQuestionDetailScreen({super.key, required this.question});

  final QuestionModel question;

  @override
  State<QaQuestionDetailScreen> createState() =>
      _QaQuestionDetailScreenState();
}

class _QaQuestionDetailScreenState extends State<QaQuestionDetailScreen> {
  late QuestionModel _question;
  List<QaFollowUp> _followUps = [];
  bool _loadingFollowUps = false;

  bool _showFollowUpInput = false;
  final _followUpController = TextEditingController();
  bool _submittingFollowUp = false;

  bool _showAnswerForm = false;
  final _answerController = TextEditingController();
  bool _requiresVerification = false;
  bool _submittingAnswer = false;

  @override
  void initState() {
    super.initState();
    _question = widget.question;
    _loadFollowUps();
  }

  Future<void> _loadFollowUps() async {
    setState(() => _loadingFollowUps = true);
    final followUps =
        await context.read<QaProvider>().getFollowUps(_question.id);
    if (mounted) setState(() {
      _followUps = followUps;
      _loadingFollowUps = false;
    });
  }

  Future<void> _submitFollowUp() async {
    final text = _followUpController.text.trim();
    if (text.isEmpty) return;
    setState(() => _submittingFollowUp = true);
    final ok = await context.read<QaProvider>().submitFollowUp(
          _question.id,
          text,
        );
    if (!mounted) return;
    setState(() => _submittingFollowUp = false);
    if (ok) {
      _followUpController.clear();
      setState(() => _showFollowUpInput = false);
      await _loadFollowUps();
    }
  }

  Future<void> _submitAnswer() async {
    if (_answerController.text.trim().isEmpty) return;
    setState(() => _submittingAnswer = true);
    final ok = await context.read<QaProvider>().submitAnswerWithVersion(
          _question.id,
          _answerController.text.trim(),
          _requiresVerification,
        );
    if (!mounted) return;
    setState(() {
      _submittingAnswer = false;
      _showAnswerForm = false;
    });
    if (ok) {
      final loc = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.translate('qaAnswerPublished'))),
      );
      // Refresh question
      setState(() {
        _question = _question.copyWith(
          status: _requiresVerification
              ? QuestionStatus.pendingVerification
              : QuestionStatus.answered,
          answerText: _answerController.text.trim(),
        );
      });
    }
  }

  Future<void> _acceptAssignment() async {
    final ok = await context.read<QaProvider>().acceptAssignment(_question.id);
    if (mounted && ok) {
      setState(() =>
          _question = _question.copyWith(status: QuestionStatus.inProgress));
    }
  }

  Future<void> _declineAssignment() async {
    final loc = AppLocalizations.of(context);
    final reason = await _showReasonDialog(
        loc.translate('qaDeclineAssignment'),
        loc.translate('qaDeclineReason'));
    if (reason == null || reason.isEmpty) return;
    final ok = await context
        .read<QaProvider>()
        .declineAssignment(_question.id, reason);
    if (mounted && ok) Navigator.pop(context);
  }

  Future<void> _escalate() async {
    final loc = AppLocalizations.of(context);
    final reason = await _showReasonDialog(
        loc.translate('qaEscalate'), 'Reason for escalation');
    if (reason == null || reason.isEmpty) return;
    await context.read<QaProvider>().escalate(_question.id, reason);
    if (mounted) {
      setState(() =>
          _question = _question.copyWith(isEscalated: true));
    }
  }

  Future<void> _verifyAnswer() async {
    final ok = await context.read<QaProvider>().verifyAnswer(_question.id);
    if (mounted && ok) {
      setState(() => _question = _question.copyWith(
            status: QuestionStatus.answered,
            verificationStatus: 'verified',
          ));
    }
  }

  Future<void> _showComplaintDialog() async {
    final loc = AppLocalizations.of(context);
    final reasonCtrl = TextEditingController();
    final detailCtrl = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A202C);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: dialogBg,
        title: Text(loc.translate('qaReportAnswer'),
            style: TextStyle(color: textColor)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: reasonCtrl,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                labelText: loc.translate('qaComplaintReason'),
                labelStyle: TextStyle(color: textColor.withOpacity(0.7)),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: detailCtrl,
              maxLines: 3,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                labelText: 'Details',
                labelStyle: TextStyle(color: textColor.withOpacity(0.7)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(loc.translate('cancel'))),
          ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(loc.translate('submit'),
                  style: const TextStyle(color: Colors.white))),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final ok = await context.read<QaProvider>().submitComplaint(
            _question.id,
            reasonCtrl.text.trim(),
            detailCtrl.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ok
                ? loc.translate('qaComplaintSubmitted')
                : loc.translate('qaActionFailed')),
          ),
        );
      }
    }
  }

  Future<String?> _showReasonDialog(String title, String hint) async {
    final ctrl = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A202C);

    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: dialogBg,
        title: Text(title, style: TextStyle(color: textColor)),
        content: TextField(
          controller: ctrl,
          style: TextStyle(color: textColor),
          maxLines: 3,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: textColor.withOpacity(0.5)),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppLocalizations.of(context).translate('cancelBtn'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen),
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(AppLocalizations.of(context).translate('submit'),
                style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Color _statusColor(QuestionStatus s) => switch (s) {
    QuestionStatus.answered => Colors.green,
    QuestionStatus.inProgress => Colors.blue,
    QuestionStatus.assigned => Colors.orange,
    QuestionStatus.pendingVerification => Colors.purple,
    QuestionStatus.rejected => Colors.red,
    QuestionStatus.returnedForClarification => Colors.deepOrange,
    QuestionStatus.closed => Colors.grey,
    _ => Colors.grey,
  };

  String _statusLabel(QuestionStatus s, AppLocalizations loc) => switch (s) {
    QuestionStatus.sent => loc.translate('qaStatusSent'),
    QuestionStatus.pending => loc.translate('qaStatusPending'),
    QuestionStatus.assigned => loc.translate('qaStatusAssigned'),
    QuestionStatus.inProgress => loc.translate('qaStatusInProgress'),
    QuestionStatus.pendingVerification =>
      loc.translate('qaStatusPendingVerification'),
    QuestionStatus.answered => loc.translate('qaStatusAnswered'),
    QuestionStatus.rejected => loc.translate('qaStatusRejected'),
    QuestionStatus.returnedForClarification =>
      loc.translate('qaStatusReturnedForClarification'),
    QuestionStatus.closed => loc.translate('qaStatusClosed'),
  };

  @override
  void dispose() {
    _followUpController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _showEditPendingQuestionDialog(
    BuildContext context,
    String studentId,
    AppLocalizations loc,
  ) async {
    final textCtrl = TextEditingController(text: _question.questionText);
    final topicCtrl = TextEditingController(text: _question.topic ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('qaEditQuestion')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: topicCtrl,
              decoration: InputDecoration(
                labelText: loc.translate('qaTopic'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: textCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: loc.translate('qaQuestionText'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(loc.translate('cancelBtn')),
          ),
          ElevatedButton(
            onPressed: () {
              if (textCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: Text(loc.translate('submit')),
          ),
        ],
      ),
    );
    if (saved == true && mounted) {
      final ok = await context.read<QaProvider>().updatePendingQuestion(
        questionId: _question.id,
        studentId: studentId,
        questionText: textCtrl.text.trim(),
        topic: topicCtrl.text.trim(),
      );
      if (mounted && ok) {
        setState(() {
          _question = _question.copyWith(
            questionText: textCtrl.text.trim(),
            topic: topicCtrl.text.trim().isEmpty ? null : topicCtrl.text.trim(),
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.translate('qaQuestionUpdated'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final langProv = context.watch<LanguageProvider>();
    final auth = context.watch<AuthProvider>();
    final qa = context.watch<QaProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A202C);
    final mutedColor = isDark ? Colors.white60 : Colors.black54;
    final borderColor = isDark ? Colors.white12 : Colors.grey.shade200;
    final inputBg = isDark ? const Color(0xFF273549) : Colors.white;

    final user = auth.currentUser;
    final isTeacher = user?.role == UserRole.teacher;
    final isAdmin = user?.role == UserRole.admin;
    final isStudent = user?.role == UserRole.student;
    final isMyAssigned = isTeacher &&
        _question.assignedTeacherId == user?.id;
    final canEditOwnPending = isStudent &&
        _question.studentId == user?.id &&
        (_question.status == QuestionStatus.pending ||
            _question.status == QuestionStatus.sent);

    return Directionality(
      textDirection: langProv.textDirection,
      child: Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        title: Text(
          loc.translate('qaDetailTitle'),
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (canEditOwnPending)
            IconButton(
              icon: const Icon(Icons.edit_rounded, color: Colors.white),
              tooltip: loc.translate('qaEditQuestion'),
              onPressed: () =>
                  _showEditPendingQuestionDialog(context, user!.id, loc),
            ),
          IconButton(
            icon: Icon(
              _question.bookmarked
                  ? Icons.bookmark
                  : Icons.bookmark_outline,
              color: Colors.white,
            ),
            onPressed: () async {
              await qa.toggleBookmark(
                  _question.id, _question.bookmarked);
              if (mounted) {
                setState(() => _question = _question.copyWith(
                    bookmarked: !_question.bookmarked));
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Question Card ──────────────────────────────────────
            _buildCard(
              cardBg: cardBg,
              borderColor: borderColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _statusColor(_question.status)
                              .withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: _statusColor(_question.status)
                                  .withOpacity(0.4)),
                        ),
                        child: Text(
                          _statusLabel(_question.status, loc),
                          style: TextStyle(
                            color: _statusColor(_question.status),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (_question.isEscalated) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.warning_amber,
                                  size: 12, color: Colors.red),
                              const SizedBox(width: 4),
                              Text(
                                loc.translate('qaEscalate'),
                                style: const TextStyle(
                                    color: Colors.red, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Subject / topic chips
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (_question.subjectName != null)
                        _chip(_question.subjectName!, textColor),
                      if (_question.topic != null)
                        _chip(_question.topic!, mutedColor),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _question.questionText,
                    style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        height: 1.5),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _question.createdAt.toLocal().toString().substring(0, 16),
                    style: TextStyle(color: mutedColor, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── Answer Section ─────────────────────────────────────
            if (_question.isAnswered) ...[
              _buildCard(
                cardBg: _question.verificationStatus == 'verified'
                    ? const Color(0xFF064E3B).withOpacity(isDark ? 0.6 : 0.08)
                    : _question.answerStatus == 'pending_verification'
                        ? Colors.orange.withOpacity(0.08)
                        : cardBg,
                borderColor: _question.verificationStatus == 'verified'
                    ? Colors.green.withOpacity(0.4)
                    : _question.answerStatus == 'pending_verification'
                        ? Colors.orange.withOpacity(0.4)
                        : borderColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.question_answer,
                            color: AppColors.primaryGreen, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          loc.translate('qaAnswer'),
                          style: const TextStyle(
                            color: AppColors.primaryGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const Spacer(),
                        if (_question.verificationStatus == 'verified')
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.verified,
                                    size: 12, color: Colors.green),
                                const SizedBox(width: 4),
                                Text(
                                  loc.translate('qaAnswerVerified'),
                                  style: const TextStyle(
                                      color: Colors.green, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    if (_question.answerStatus == 'pending_verification' &&
                        _question.verificationStatus != 'verified')
                      Padding(
                        padding: const EdgeInsets.only(top: 6, bottom: 2),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: Colors.orange.withOpacity(0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.hourglass_top,
                                  size: 14, color: Colors.orange),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  loc.translate('qaAnswerPendingVerification'),
                                  style: const TextStyle(
                                      color: Colors.orange, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      _question.answerText ?? '',
                      style: TextStyle(
                          color: textColor, fontSize: 15, height: 1.6),
                    ),
                    if (_question.answeredAt != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _question.answeredAt!
                            .toLocal()
                            .toString()
                            .substring(0, 16),
                        style: TextStyle(color: mutedColor, fontSize: 12),
                      ),
                    ],
                    if (isStudent) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          _feedbackButton(
                            loc.translate('qaIUnderstand'),
                            Icons.thumb_up_outlined,
                            Colors.green,
                            () => _showFeedbackSnack('qaIUnderstand'),
                          ),
                          _feedbackButton(
                            loc.translate('qaNeedMoreExplanation'),
                            Icons.help_outline,
                            Colors.orange,
                            () => _showFeedbackSnack('qaNeedMoreExplanation'),
                          ),
                          _feedbackButton(
                            loc.translate('qaAnswerSeemIncorrect'),
                            Icons.thumb_down_outlined,
                            Colors.red,
                            () => _showFeedbackSnack('qaAnswerSeemIncorrect'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ] else ...[
              _buildCard(
                cardBg: cardBg,
                borderColor: borderColor,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      loc.translate('qaNoAnswer'),
                      style: TextStyle(color: mutedColor, fontSize: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // ── Teacher Actions ────────────────────────────────────
            if (isMyAssigned) ...[
              if (_question.status == QuestionStatus.assigned) ...[
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.check),
                        label: Text(loc.translate('qaAcceptAssignment')),
                        onPressed: _acceptAssignment,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.close),
                        label: Text(loc.translate('qaDeclineAssignment')),
                        onPressed: _declineAssignment,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
              if (_question.status == QuestionStatus.inProgress) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _showAnswerForm
                          ? Colors.grey
                          : AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: Icon(
                        _showAnswerForm ? Icons.close : Icons.edit_note),
                    label: Text(_showAnswerForm
                        ? loc.translate('cancel')
                        : loc.translate('qaWriteAnswer')),
                    onPressed: () =>
                        setState(() => _showAnswerForm = !_showAnswerForm),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (_showAnswerForm) ...[
                _buildCard(
                  cardBg: cardBg,
                  borderColor: borderColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.translate('qaWriteAnswer'),
                        style: TextStyle(
                            color: textColor, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _answerController,
                        maxLines: 6,
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          hintText: loc.translate('qaAnswerHint'),
                          hintStyle: TextStyle(color: mutedColor),
                          filled: true,
                          fillColor: inputBg,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  BorderSide(color: borderColor)),
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                  color: AppColors.primaryGreen, width: 2)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SwitchListTile(
                        value: _requiresVerification,
                        onChanged: (v) =>
                            setState(() => _requiresVerification = v),
                        activeColor: AppColors.primaryGreen,
                        title: Text(
                          loc.translate('qaVerificationRequired'),
                          style: TextStyle(color: textColor, fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: _submittingAnswer ? null : _submitAnswer,
                          child: _submittingAnswer
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2),
                                )
                              : Text(loc.translate('submit')),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ],

            // ── Admin Actions ──────────────────────────────────────
            if (isAdmin) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_question.status == QuestionStatus.pendingVerification)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.verified, size: 16),
                      label: Text(loc.translate('qaVerifiedAnswer')),
                      onPressed: _verifyAnswer,
                    ),
                  if (!_question.isEscalated)
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.orange,
                        side: const BorderSide(color: Colors.orange),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.warning_amber, size: 16),
                      label: Text(loc.translate('qaEscalate')),
                      onPressed: _escalate,
                    ),
                ],
              ),
              const SizedBox(height: 14),
            ],

            // ── Follow-ups ─────────────────────────────────────────
            _buildCard(
              cardBg: cardBg,
              borderColor: borderColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        loc.translate('qaFollowUps'),
                        style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                      ),
                      if (_followUps.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_followUps.length}',
                            style: const TextStyle(
                                color: AppColors.primaryGreen,
                                fontSize: 12,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_loadingFollowUps)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                            color: AppColors.primaryGreen),
                      ),
                    )
                  else if (_followUps.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          loc.translate('qaNoFollowUps'),
                          style:
                              TextStyle(color: mutedColor, fontSize: 13),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _followUps.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final f = _followUps[i];
                        return Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: f.isFromTeacher
                                ? AppColors.primaryGreen.withOpacity(0.07)
                                : (isDark
                                    ? Colors.white.withOpacity(0.04)
                                    : Colors.grey.shade50),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: f.isFromTeacher
                                  ? AppColors.primaryGreen.withOpacity(0.2)
                                  : borderColor,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    f.isFromTeacher
                                        ? Icons.school
                                        : Icons.person,
                                    size: 14,
                                    color: f.isFromTeacher
                                        ? AppColors.primaryGreen
                                        : mutedColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    f.authorRole,
                                    style: TextStyle(
                                        color: f.isFromTeacher
                                            ? AppColors.primaryGreen
                                            : mutedColor,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  const Spacer(),
                                  Text(
                                    f.createdAt
                                        .toLocal()
                                        .toString()
                                        .substring(0, 16),
                                    style: TextStyle(
                                        color: mutedColor, fontSize: 11),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(f.text,
                                  style: TextStyle(
                                      color: textColor, fontSize: 14)),
                            ],
                          ),
                        );
                      },
                    ),
                  if (isStudent &&
                      _question.status != QuestionStatus.closed &&
                      _question.status != QuestionStatus.rejected) ...[
                    const SizedBox(height: 10),
                    if (_showFollowUpInput) ...[
                      TextFormField(
                        controller: _followUpController,
                        maxLines: 3,
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          hintText: loc.translate('qaAddFollowUp'),
                          hintStyle:
                              TextStyle(color: mutedColor),
                          filled: true,
                          fillColor: inputBg,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  BorderSide(color: borderColor)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryGreen,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: _submittingFollowUp
                                  ? null
                                  : _submitFollowUp,
                              child: _submittingFollowUp
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2),
                                    )
                                  : Text(loc.translate('submit')),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () => setState(
                                () => _showFollowUpInput = false),
                            child: Text(loc.translate('cancel')),
                          ),
                        ],
                      ),
                    ] else
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryGreen,
                            side: const BorderSide(
                                color: AppColors.primaryGreen),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(loc.translate('qaAddFollowUp')),
                          onPressed: () => setState(
                              () => _showFollowUpInput = true),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── Report Button ──────────────────────────────────────
            Center(
              child: TextButton.icon(
                icon: const Icon(Icons.flag_outlined,
                    color: Colors.red, size: 16),
                label: Text(
                  loc.translate('qaReportAnswer'),
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
                onPressed: _showComplaintDialog,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    ),
  );
}

  void _showFeedbackSnack(String key) {
    final loc = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.translate(key))),
    );
  }

  Widget _buildCard({
    required Color cardBg,
    required Color borderColor,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 11, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _feedbackButton(
      String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: color, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
