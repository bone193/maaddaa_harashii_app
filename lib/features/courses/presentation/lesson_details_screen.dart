import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/models/student_note_model.dart';
import '../../../core/widgets/content_unavailable_banner.dart';
import '../../../core/widgets/auth_required_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/courses_provider.dart';
import '../services/download_service.dart';
import 'ask_lesson_question_dialog.dart';
import 'audio_player_screen.dart';
import 'pdf_reader_screen.dart';
import 'text_reader_screen.dart';
import 'video_player_screen.dart';

class LessonDetailsScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;
  final String instructor;
  final LessonModel lesson;

  const LessonDetailsScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
    required this.instructor,
    required this.lesson,
  });

  @override
  State<LessonDetailsScreen> createState() => _LessonDetailsScreenState();
}

class _LessonDetailsScreenState extends State<LessonDetailsScreen> {
  late LessonModel _currentLesson;
  final TextEditingController _noteController = TextEditingController();
  final DownloadService _downloadService = DownloadService();
  bool _isSavingNote = false;
  bool _isAuthorizing = true;
  bool _accessDenied = false;
  String? _lastSavedNoteText;

  @override
  void initState() {
    super.initState();
    _currentLesson = widget.lesson;
    _loadNote();
    _loadStudentProgress();
    _authorizeLesson();
  }

  Future<void> _authorizeLesson() async {
    // Explicit local fixtures are allowed only in debug/test builds. They are
    // never enabled by production configuration and are not an authorization
    // source for a real backend session.
    if (SupabaseConfig.demoDataEnabled &&
        !SupabaseConfig.isBackendReady &&
        widget.lesson.isAuthorized) {
      if (!mounted) return;
      setState(() {
        _isAuthorizing = false;
        _accessDenied = false;
      });
      return;
    }

    final result = await context.read<CoursesProvider>().requestLessonAccess(
      lessonId: widget.lesson.id,
      metadata: widget.lesson,
      isStudentSubscribed: false,
      isAdminOrTeacher: false,
    );
    if (!mounted) return;
    setState(() {
      _isAuthorizing = false;
      _accessDenied = !result.isSuccess || result.lesson == null;
      if (result.lesson != null) _currentLesson = result.lesson!;
    });
  }

  Future<bool> _requireAuthenticated() async {
    // Explicit demo fixtures are local-only test data and may exercise the
    // learner actions without a real Supabase session. Production visitors
    // always go through the account gate below.
    if (SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady) {
      return true;
    }
    if (!context.read<AuthProvider>().isVisitor) return true;
    await AuthRequiredDialog.show(context);
    return false;
  }

  void _loadNote() async {
    if (context.read<AuthProvider>().isVisitor) return;
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    final coursesProv = context.read<CoursesProvider>();
    final note = await coursesProv.loadStudentNote(
      studentId,
      _currentLesson.id,
    );
    if (mounted && note != null) {
      setState(() {
        _noteController.text = note.noteText;
        _lastSavedNoteText = note.noteText;
      });
    }
  }

  void _loadStudentProgress() {
    if (context.read<AuthProvider>().isVisitor) return;
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    context.read<CoursesProvider>().loadStudentProgress(
      studentId,
      widget.courseId,
    );
  }

  void _switchToLesson(LessonModel newLesson) {
    setState(() {
      _currentLesson = newLesson;
      _noteController.clear();
      _lastSavedNoteText = null;
    });
    _loadNote();
  }

  void _toggleCompleted() async {
    if (!await _requireAuthenticated()) return;
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    final coursesProv = context.read<CoursesProvider>();
    final currentlyCompleted = coursesProv.isLessonCompleted(_currentLesson.id);
    final nextStatus = !currentlyCompleted;

    await coursesProv.markLessonCompleted(
      studentId: studentId,
      courseId: widget.courseId,
      lessonId: _currentLesson.id,
      isCompleted: nextStatus,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                nextStatus
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                color: Colors.white,
              ),
              const SizedBox(width: 10),
              Text(
                nextStatus
                    ? 'Barumsi milkaa\'inaan xumurameera!'
                    : 'Sadarkaan xumuraa haqameera.',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          backgroundColor: nextStatus
              ? AppColors.primary
              : Colors.grey.shade800,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  void _saveNote() async {
    final text = _noteController.text.trim();
    if (text.isEmpty) return;
    if (!await _requireAuthenticated()) return;

    setState(() => _isSavingNote = true);
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    final note = StudentNoteModel(
      id: 'note_${DateTime.now().millisecondsSinceEpoch}',
      studentId: studentId,
      courseId: widget.courseId,
      monthNumber: _currentLesson.monthNumber,
      lessonId: _currentLesson.id,
      noteText: text,
      updatedAt: DateTime.now(),
    );

    await context.read<CoursesProvider>().saveStudentNote(note);
    if (mounted) {
      setState(() {
        _isSavingNote = false;
        _lastSavedNoteText = text;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Yaadannoon keessan milkaa\'inaan olkaa\'ameera!'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleDownload(String resourceType) async {
    if (!await _requireAuthenticated()) return;
    final status = _downloadService.getStatus(_currentLesson.id, resourceType);
    if (status == DownloadStatus.downloaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Qabiyyeen kun duraan buufameera (Downloaded).'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final downloaded = await _downloadService.startDownload();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          downloaded
              ? AppLocalizations.of(context).translate('downloaded')
              : AppLocalizations.of(context)
                    .translate('offlineDownloadUnavailable'),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
    setState(() {});
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final langCode = loc.locale.languageCode;
    final coursesProv = context.watch<CoursesProvider>();
    final isCompleted = coursesProv.isLessonCompleted(_currentLesson.id);
    final prevLesson = coursesProv.getPreviousLesson(
      widget.courseId,
      _currentLesson.id,
    );
    final nextLesson = coursesProv.getNextLesson(
      widget.courseId,
      _currentLesson.id,
    );

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        backgroundColor: AppColors.cardBg(context),
        foregroundColor: AppColors.textPrimary(context),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border(context)),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.courseTitle,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary(context),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${loc.translate('monthTab')} ${_currentLesson.monthNumber} • ${loc.translate('lessons')} ${_currentLesson.lessonNumber}',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary(context),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: _isAuthorizing
            ? const Center(child: CircularProgressIndicator())
            : _accessDenied
            ? _buildAccessDeniedState()
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 680),
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Educational Content Availability Notice (Section 3)
                          if (langCode != 'om' &&
                              !_currentLesson.hasContentForLanguage(langCode))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: ContentUnavailableBanner(
                                onViewOriginal: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${loc.translate('viewOriginalContent')}: Afaan Oromoo',
                                      ),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                },
                              ),
                            ),

                          // Header card with completion badge
                          _buildLessonHeaderCard(isCompleted),
                          const SizedBox(height: 20),

                          // Available Learning Materials Section
                          Row(
                            children: [
                              Icon(
                                Icons.folder_special_rounded,
                                color: AppColors.primary,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                loc.translate('monthlyMaterials'),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary(context),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Bifa barachuuf siif mijate filadhu (Dubbisi, Dhaggeeffadhu, ykn Daawwadhu):',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary(context),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Resource Cards (Only display available ones!)
                          if (_currentLesson.hasText) _buildTextResourceCard(),
                          if (_currentLesson.hasPdf) _buildPdfResourceCard(),
                          if (_currentLesson.hasAudio)
                            _buildAudioResourceCard(),
                          if (_currentLesson.hasVideo)
                            _buildVideoResourceCard(),

                          const SizedBox(height: 20),

                          // Mark as Completed Card
                          _buildMarkCompletedCard(isCompleted),
                          const SizedBox(height: 20),

                          // Ask a Question Card
                          _buildAskQuestionCard(),
                          const SizedBox(height: 20),

                          // Private Student Notes
                          _buildMyNotesSection(),
                          const SizedBox(height: 30),
                        ],
                      ),
                      ),
                      ),
                    ),
                  ),

                  // Previous & Next Lesson Navigation Footer
                  _buildNavigationFooter(prevLesson, nextLesson),
                ],
              ),
      ),
    );
  }

  Widget _buildAccessDeniedState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              size: 54,
              color: AppColors.primary,
            ),
            const SizedBox(height: 14),
            const Text(
              'Qabiyyee kana argachuuf mirgi keessan database irraa mirkanaa\'uu qaba.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Text(
              'Tajaajilli mirkaneessaa yeroo ammaa hin argamu ykn kaffaltiin hin mirkanoofne.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonHeaderCard(bool isCompleted) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Ji\'a ${_currentLesson.monthNumber} • Darsii ${_currentLesson.lessonNumber}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const Spacer(),
              // Completion status pill
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isCompleted
                        ? const Color(0xFF86EFAC)
                        : const Color(0xFFCBD5E1),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isCompleted
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 14,
                      color: isCompleted
                          ? const Color(0xFF16A34A)
                          : AppColors.textSecondary(context),
                    ),
                    SizedBox(width: 4),
                    Text(
                      isCompleted ? 'Xumurameera' : 'Hin Xumuramne',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isCompleted
                            ? const Color(0xFF16A34A)
                            : AppColors.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            _currentLesson.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary(context),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.person_pin_rounded,
                size: 16,
                color: AppColors.accentGold,
              ),
              SizedBox(width: 6),
              Text(
                widget.instructor,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary(context),
                ),
              ),
              SizedBox(width: 14),
              Icon(
                Icons.access_time_rounded,
                size: 15,
                color: AppColors.textSecondary(context),
              ),
              SizedBox(width: 4),
              Text(
                _currentLesson.duration,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary(context),
                ),
              ),
            ],
          ),
          if (_currentLesson.description.isNotEmpty) ...[
            const Divider(height: 20, color: Color(0xFFF1F5F9)),
            Text(
              _currentLesson.description,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary(context),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // [A] Text Reading Card
  Widget _buildTextResourceCard() {
    final status = _downloadService.getStatus(_currentLesson.id, 'text');
    return _buildResourceContainer(
      icon: Icons.article_rounded,
      iconColor: AppColors.amethystPurple,
      bgColor: AppColors.amethystBg,
      borderColor: AppColors.amethystBorder,
      title: 'Barreeffama Darsii (Text Reading)',
      subtitle: 'Qabxiiwwan afaan Oromoo fi Arabaa bal\'inaan dubbisi',
      metadataBadge: 'Afaan Oromoo & Arabaa',
      onOpen: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TextReaderScreen(
              courseId: widget.courseId,
              courseTitle: widget.courseTitle,
              lesson: _currentLesson,
            ),
          ),
        );
      },
      openButtonLabel: 'Dubbisi',
      downloadStatus: status,
      onDownload: () => _handleDownload('text'),
    );
  }

  // [B] PDF Document Card
  Widget _buildPdfResourceCard() {
    final status = _downloadService.getStatus(_currentLesson.id, 'pdf');
    final pageInfo = _currentLesson.pdfPageCount != null
        ? '${_currentLesson.pdfPageCount} Fuula • ${_currentLesson.pdfFileSize ?? "1.2 MB"}'
        : (_currentLesson.pdfFileSize ?? 'PDF Document');

    return _buildResourceContainer(
      icon: Icons.picture_as_pdf_rounded,
      iconColor: AppColors.rubyRed,
      bgColor: AppColors.rubyBg,
      borderColor: AppColors.rubyBorder,
      title: 'Kitaaba / PDF Darsii',
      subtitle: 'Kitaaba darsii qulqullinaan ilaaluuf',
      metadataBadge: pageInfo,
      onOpen: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PdfReaderScreen(
              courseId: widget.courseId,
              courseTitle: widget.courseTitle,
              lesson: _currentLesson,
            ),
          ),
        );
      },
      openButtonLabel: 'Ilaali (PDF)',
      downloadStatus: status,
      onDownload: () => _handleDownload('pdf'),
    );
  }

  // [C] Audio Lecture Card
  Widget _buildAudioResourceCard() {
    final status = _downloadService.getStatus(_currentLesson.id, 'audio');
    final audioInfo = _currentLesson.audioFileSize != null
        ? '${_currentLesson.duration} • ${_currentLesson.audioFileSize}'
        : _currentLesson.duration;

    return _buildResourceContainer(
      icon: Icons.headset_rounded,
      iconColor: AppColors.emeraldGreen,
      bgColor: AppColors.emeraldBg,
      borderColor: AppColors.emeraldBorder,
      title: 'Sagalee Darsii (Audio Lecture)',
      subtitle: 'Sagalee barsiisaa qulqulluun dhaggeeffadhu',
      metadataBadge: audioInfo,
      onOpen: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AudioPlayerScreen(
              courseId: widget.courseId,
              courseTitle: widget.courseTitle,
              instructor: widget.instructor,
              lesson: _currentLesson,
            ),
          ),
        );
      },
      openButtonLabel: 'Dhaggeeffadhu',
      downloadStatus: status,
      onDownload: () => _handleDownload('audio'),
    );
  }

  // [D] Video Lecture Card
  Widget _buildVideoResourceCard() {
    final status = _downloadService.getStatus(_currentLesson.id, 'video');
    final videoInfo = _currentLesson.videoFileSize != null
        ? '${_currentLesson.videoDuration ?? _currentLesson.duration} • ${_currentLesson.videoFileSize}'
        : (_currentLesson.videoDuration ?? _currentLesson.duration);

    return _buildResourceContainer(
      icon: Icons.play_circle_fill_rounded,
      iconColor: AppColors.sapphireBlue,
      bgColor: AppColors.sapphireBg,
      borderColor: AppColors.sapphireBorder,
      title: 'Viidiyoo Darsii (Video Lecture)',
      subtitle: 'Bifa viidiyootiin ibsa darsii daawwadhu',
      metadataBadge: videoInfo,
      onOpen: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => VideoPlayerScreen(
              courseId: widget.courseId,
              courseTitle: widget.courseTitle,
              instructor: widget.instructor,
              lesson: _currentLesson,
            ),
          ),
        );
      },
      openButtonLabel: 'Daawwadhu',
      downloadStatus: status,
      onDownload: () => _handleDownload('video'),
    );
  }

  Widget _buildResourceContainer({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required Color borderColor,
    required String title,
    required String subtitle,
    required String metadataBadge,
    required VoidCallback onOpen,
    required String openButtonLabel,
    required DownloadStatus downloadStatus,
    required VoidCallback onDownload,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Format Icon
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          SizedBox(width: 14),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary(context),
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceBg(context),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    metadataBadge,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Actions: Download button and Open button
          Column(
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: onOpen,
                child: Text(
                  openButtonLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              // Download Icon Button
              InkWell(
                onTap: onDownload,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        downloadStatus == DownloadStatus.downloaded
                            ? Icons.download_done_rounded
                            : downloadStatus == DownloadStatus.downloading
                            ? Icons.sync_rounded
                            : Icons.download_rounded,
                        size: 14,
                        color: downloadStatus == DownloadStatus.downloaded
                            ? AppColors.primary
                            : AppColors.textSecondary(context),
                      ),
                      SizedBox(width: 4),
                      Text(
                        downloadStatus == DownloadStatus.downloaded
                            ? 'Buufameera'
                            : downloadStatus == DownloadStatus.downloading
                            ? 'Buusaa...'
                            : 'Buusi',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: downloadStatus == DownloadStatus.downloaded
                              ? AppColors.primary
                              : AppColors.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Mark as Completed Card
  Widget _buildMarkCompletedCard(bool isCompleted) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCompleted ? const Color(0xFFF0FDF4) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted
              ? const Color(0xFF86EFAC)
              : const Color(0xFFE2E8F0),
          width: 1.3,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isCompleted
                  ? const Color(0xFFDCFCE7)
                  : const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isCompleted
                  ? AppColors.primary
                  : AppColors.textSecondary(context),
              size: 26,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCompleted
                      ? 'Barumsa Kana Xumurtaniittu!'
                      : 'Barumsa kana xumurtanii jirtuu?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary(context),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  isCompleted
                      ? 'Sadarkaan koorsii keessanii haaromeera.'
                      : 'Qabiyyee hunda erga xumurtanii booda tuqaa.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isCompleted
                  ? const Color(0xFFE2E8F0)
                  : AppColors.primary,
              foregroundColor: isCompleted
                  ? AppColors.textPrimary(context)
                  : Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: _toggleCompleted,
            child: Text(
              isCompleted ? 'Deebisi' : 'Xumureera ✓',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  // Ask a Question Card
  Widget _buildAskQuestionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA7F3D0), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.help_outline_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Barumsa kana irratti gaaffii qabduu?',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary(context),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Barsiisaa Sheekh Dawid Mohammed Shuneef kallattiin ergaa.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              if (!await _requireAuthenticated() || !mounted) return;
              AskLessonQuestionDialog.show(
                context,
                courseId: widget.courseId,
                courseTitle: widget.courseTitle,
                lesson: _currentLesson,
              );
            },
            child: const Text(
              'Gaafadhu',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // My Private Notes Section
  Widget _buildMyNotesSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.edit_note_rounded,
                color: AppColors.accentGold,
                size: 22,
              ),
              SizedBox(width: 8),
              Text(
                'Yaadannoo Koo (My Private Notes)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary(context),
                ),
              ),
              const Spacer(),
              if (_lastSavedNoteText != null &&
                  _lastSavedNoteText == _noteController.text.trim())
                Text(
                  'Olkaa\'ameera ✓',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Qabxiiwwan darsii kanarraa hubattan asitti galmeessaa (isinii qofatu arga):',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary(context)),
          ),
          SizedBox(height: 10),
          TextField(
            controller: _noteController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Yaadannoo keessan barreessaa...',
              hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border(context)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: _isSavingNote ? null : _saveNote,
              child: _isSavingNote
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Yaadannoo Olkaa\'i (Save)'),
            ),
          ),
        ],
      ),
    );
  }

  // Previous & Next Lesson Navigation Footer
  Widget _buildNavigationFooter(
    LessonModel? prevLesson,
    LessonModel? nextLesson,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        border: Border(top: BorderSide(color: AppColors.border(context))),
      ),
      child: Row(
        children: [
          // Previous Lesson
          Expanded(
            child: prevLesson != null
                ? InkWell(
                    onTap: () => _switchToLesson(prevLesson),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceBg(context),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.arrow_back_ios_rounded,
                            size: 14,
                            color: AppColors.textPrimary(context),
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Duraa',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary(context),
                                  ),
                                ),
                                Text(
                                  prevLesson.title,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary(context),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox(),
          ),
          const SizedBox(width: 10),

          // Next Lesson
          Expanded(
            child: nextLesson != null
                ? InkWell(
                    onTap: () => _switchToLesson(nextLesson),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'Itti Aanu',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.primary,
                                  ),
                                ),
                                Text(
                                  nextLesson.title,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }
}
