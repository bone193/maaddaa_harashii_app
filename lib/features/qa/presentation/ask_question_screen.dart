import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/qa_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/widgets/auth_required_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../../courses/providers/courses_provider.dart';
import '../providers/qa_provider.dart';

class AskQuestionScreen extends StatefulWidget {
  const AskQuestionScreen({super.key, this.prefillDraft});

  final QaDraft? prefillDraft;

  @override
  State<AskQuestionScreen> createState() => _AskQuestionScreenState();
}

class _AskQuestionScreenState extends State<AskQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _topicController = TextEditingController();

  String? _selectedSubjectId;
  String? _selectedCourseId;
  bool _requestPublicReview = false;

  // Voice recording simulation
  // TODO: integrate 'record' package (^5.1.2) for actual audio capture
  bool _isRecording = false;
  bool _hasRecording = false;
  int _recordingSeconds = 0; // counts up; max 120
  Timer? _recordingTimer;

  bool _isSubmitting = false;
  Timer? _draftDebounce;

  @override
  void initState() {
    super.initState();
    if (widget.prefillDraft != null) {
      final d = widget.prefillDraft!;
      _questionController.text = d.questionText;
      _topicController.text = d.topic ?? '';
      _selectedSubjectId = d.subjectId;
      _selectedCourseId = d.courseId;
    }
    _questionController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    _draftDebounce?.cancel();
    _draftDebounce = Timer(const Duration(seconds: 2), _saveDraft);
  }

  void _saveDraft() {
    if (_questionController.text.trim().isEmpty) return;
    final auth = context.read<AuthProvider>();
    if (auth.isVisitor) return;
    final draft = QaDraft(
      id:
          widget.prefillDraft?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      studentId: auth.currentUser?.id,
      questionText: _questionController.text.trim(),
      subjectId: _selectedSubjectId,
      topic: _topicController.text.trim().isEmpty
          ? null
          : _topicController.text.trim(),
      courseId: _selectedCourseId,
      createdAt: widget.prefillDraft?.createdAt ?? DateTime.now(),
    );
    context.read<QaProvider>().saveDraft(draft);
  }

  void _startRecording() {
    // TODO: request microphone permission via permission_handler
    // TODO: start actual recording via 'record' package
    setState(() {
      _isRecording = true;
      _recordingSeconds = 0;
    });
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _recordingSeconds++);
      if (_recordingSeconds >= 120) {
        _stopRecording();
      }
    });
  }

  void _stopRecording() {
    _recordingTimer?.cancel();
    // TODO: stop actual recording and store file path
    setState(() {
      _isRecording = false;
      _hasRecording = true;
    });
  }

  void _deleteRecording() {
    _recordingTimer?.cancel();
    setState(() {
      _isRecording = false;
      _hasRecording = false;
      _recordingSeconds = 0;
    });
  }

  String _formatTimer(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthProvider>();
    final qa = context.read<QaProvider>();
    final user = auth.currentUser;

    if (user == null || user.role != UserRole.student) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).translate('qaSignInRequired'),
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final ok = await qa.submitQuestion(
      studentId: user.id,
      questionText: _questionController.text.trim(),
      subjectId: _selectedSubjectId,
      topic: _topicController.text.trim().isEmpty
          ? null
          : _topicController.text.trim(),
      courseId: _selectedCourseId,
      requestPublicReview: _requestPublicReview,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).translate('qaSubmitted')),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).translate('qaActionFailed'),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _draftDebounce?.cancel();
    _questionController.removeListener(_onTextChanged);
    _questionController.dispose();
    _topicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    if (auth.isVisitor &&
        !(SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady)) {
      return const AuthRequiredPage();
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final cardBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
    final textColor = isDark ? Colors.white : const Color(0xFF1A202C);
    final mutedColor = isDark ? Colors.white60 : Colors.black54;
    final inputBg = isDark ? const Color(0xFF273549) : Colors.white;
    final borderColor = isDark
        ? Colors.white24
        : const Color.fromARGB(255, 229, 191, 191);
    final qa = context.watch<QaProvider>();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        title: Text(
          loc.translate('askQuestion'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              _saveDraft();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(loc.translate('qaDraftSaved'))),
              );
            },
            icon: const Icon(Icons.save_outlined, color: Colors.white70),
            label: Text(
              loc.translate('save'),
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Subject ──────────────────────────────────────────
              _sectionLabel(loc.translate('qaSubject'), textColor),
              const SizedBox(height: 6),
              _buildDropdown(
                hint: loc.translate('qaSubject'),
                value: _selectedSubjectId,
                items: qa.subjects
                    .map(
                      (s) => DropdownMenuItem(value: s.id, child: Text(s.name)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedSubjectId = v),
                isDark: isDark,
                bg: inputBg,
                border: borderColor,
                textColor: textColor,
              ),
              const SizedBox(height: 14),

              // ── Course ───────────────────────────────────────────
              _sectionLabel(loc.translate('courses'), textColor),
              const SizedBox(height: 6),
              Consumer<CoursesProvider>(
                builder: (_, courses, __) => _buildDropdown(
                  hint: loc.translate('qaNoCourse'),
                  value: _selectedCourseId,
                  items: courses.courses
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.title)),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCourseId = v),
                  isDark: isDark,
                  bg: inputBg,
                  border: borderColor,
                  textColor: textColor,
                ),
              ),
              const SizedBox(height: 14),

              // ── Topic ────────────────────────────────────────────
              _sectionLabel(loc.translate('qaTopicOptional'), textColor),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _topicController,
                hint: loc.translate('qaTopicOptional'),
                isDark: isDark,
                bg: inputBg,
                border: borderColor,
                textColor: textColor,
                mutedColor: mutedColor,
              ),
              const SizedBox(height: 14),

              // ── Question Text ────────────────────────────────────
              _sectionLabel(
                loc.translate('qaQuestionText'),
                textColor,
                required: true,
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _questionController,
                maxLines: 5,
                maxLength: 6000,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: loc.translate('qaQuestionHint'),
                  hintStyle: TextStyle(color: mutedColor),
                  filled: true,
                  fillColor: inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.primaryGreen,
                      width: 2,
                    ),
                  ),
                  counterStyle: TextStyle(color: mutedColor),
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 10) {
                    return loc.translate('qaQuestionError');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // ── Voice Recording ──────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.mic,
                          color: AppColors.primaryGreen,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          loc.translate('qaRecordVoice'),
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      loc.translate('qaMaxRecordingDuration'),
                      style: TextStyle(color: mutedColor, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    if (!_isRecording && !_hasRecording)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(
                            Icons.mic_none,
                            color: AppColors.primaryGreen,
                          ),
                          label: Text(
                            loc.translate('qaRecordVoice'),
                            style: const TextStyle(
                              color: AppColors.primaryGreen,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.primaryGreen,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: _startRecording,
                        ),
                      ),
                    if (_isRecording)
                      Row(
                        children: [
                          const Icon(
                            Icons.fiber_manual_record,
                            color: Colors.red,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _formatTimer(_recordingSeconds),
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(' / 2:00', style: TextStyle(color: mutedColor)),
                          const Spacer(),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            onPressed: _stopRecording,
                            child: const Text(
                              'Stop',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    if (_hasRecording)
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${loc.translate('qaPlayRecording')} (${_formatTimer(_recordingSeconds)})',
                              style: TextStyle(color: textColor),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.play_circle_outline,
                              color: AppColors.primaryGreen,
                            ),
                            onPressed: () {
                              // TODO: play recorded audio
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Playback coming soon'),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: _deleteRecording,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ── Attachments (placeholder) ─────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.image_outlined, size: 18),
                      label: Text(
                        loc.translate('qaAttachImage'),
                        style: const TextStyle(fontSize: 13),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryGreen,
                        side: const BorderSide(color: AppColors.primaryGreen),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Coming soon')),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.attach_file, size: 18),
                      label: Text(
                        loc.translate('qaAttachDocument'),
                        style: const TextStyle(fontSize: 13),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryGreen,
                        side: const BorderSide(color: AppColors.primaryGreen),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Coming soon')),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // ── Public Review Toggle ─────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: SwitchListTile(
                  value: _requestPublicReview,
                  onChanged: (v) => setState(() => _requestPublicReview = v),
                  activeColor: AppColors.primaryGreen,
                  title: Text(
                    loc.translate('qaPublicReviewRequest'),
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    loc.translate('qaPublicReviewNote'),
                    style: TextStyle(color: mutedColor, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  loc.translate('qaPrivateDefault'),
                  style: TextStyle(color: mutedColor, fontSize: 12),
                ),
              ),
              const SizedBox(height: 20),

              // ── Submit Button ────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          loc.translate('submit'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label, Color color, {bool required = false}) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        if (required)
          const Text(' *', style: TextStyle(color: Colors.red, fontSize: 14)),
      ],
    );
  }

  Widget _buildDropdown({
    required String hint,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
    required bool isDark,
    required Color bg,
    required Color border,
    required Color textColor,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items,
      onChanged: onChanged,
      dropdownColor: bg,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: textColor.withOpacity(0.5)),
        filled: true,
        fillColor: bg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required bool isDark,
    required Color bg,
    required Color border,
    required Color textColor,
    required Color mutedColor,
  }) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: mutedColor),
        filled: true,
        fillColor: bg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
    );
  }
}
