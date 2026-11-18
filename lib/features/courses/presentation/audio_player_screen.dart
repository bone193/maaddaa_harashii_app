import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/auth_required_dialog.dart';
import '../../../core/widgets/protected_content_gate.dart';
import '../../../core/models/student_note_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/audio_player_provider.dart';
import '../providers/courses_provider.dart';
import '../services/academic_service.dart';
import '../services/download_service.dart';
import '../services/learning_service.dart';

class AudioPlayerScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;
  final String instructor;
  final LessonModel lesson;

  const AudioPlayerScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
    required this.instructor,
    required this.lesson,
  });

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen>
    with SingleTickerProviderStateMixin {
  late final DownloadService _downloadService;
  late final LearningService _learningService;
  bool _isBookmarked = false;
  late AnimationController _waveController;
  bool _isLoadingMedia = true;
  String? _mediaError;

  @override
  void initState() {
    super.initState();
    _downloadService = DownloadService();
    _learningService = LearningService();
    _loadBookmark();

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _prepareAudioPlayback();
    });
  }

  Future<bool> _requireAuthenticated() async {
    if (SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady) {
      return true;
    }
    if (!context.read<AuthProvider>().isVisitor) return true;
    await AuthRequiredDialog.show(context);
    return false;
  }

  Future<void> _prepareAudioPlayback() async {
    final mediaUrl = await AcademicService().getAuthorizedLessonMediaUrl(
      widget.lesson,
    );
    if (!mounted) return;
    if (mediaUrl == null || mediaUrl.trim().isEmpty) {
      setState(() {
        _isLoadingMedia = false;
        _mediaError = 'Sagalee dhugaa lesson kanaaf hin argamne.';
      });
      return;
    }

    final resolvedLesson = widget.lesson.copyWith(
      storagePath: mediaUrl,
      audioStorageUrl: mediaUrl,
    );
    final audioProv = context.read<AudioPlayerProvider>();
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    if (audioProv.currentLesson?.id != widget.lesson.id) {
      await audioProv.playLesson(
        lesson: resolvedLesson,
        courseId: widget.courseId,
        courseTitle: widget.courseTitle,
        instructor: widget.instructor,
        studentId: studentId,
        mediaUrl: mediaUrl,
      );
    }
    if (mounted) setState(() => _isLoadingMedia = false);
  }

  void _loadBookmark() async {
    if (context.read<AuthProvider>().isVisitor &&
        !(SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady)) {
      return;
    }
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    final progress = await _learningService.getLessonProgress(
      studentId: studentId,
      lessonId: widget.lesson.id,
    );
    if (mounted && progress != null) {
      setState(() {
        _isBookmarked = progress.isBookmarked;
      });
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  void _downloadAudio() async {
    if (!await _requireAuthenticated()) return;
    final status = _downloadService.getStatus(widget.lesson.id, 'audio');
    if (status == DownloadStatus.downloaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sagaleen darsii kanaa duraan buufameera (Downloaded).',
          ),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sagalee buusuun jalqabameera...'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );

    await _downloadService.startDownload(
      lessonId: widget.lesson.id,
      resourceType: 'audio',
      title: widget.lesson.title,
      authorizedByBackend: widget.lesson.isAuthorized,
      url: widget.lesson.audioUrl,
      courseTitle: widget.courseTitle,
      instructor: widget.instructor,
      fileSize: '14.5 MB',
    );
    if (mounted) setState(() {});
  }

  void _toggleBookmark() async {
    if (!await _requireAuthenticated()) return;
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    final newStatus = await _learningService.toggleBookmark(
      studentId: studentId,
      courseId: widget.courseId,
      lessonId: widget.lesson.id,
    );
    if (mounted) {
      setState(() {
        _isBookmarked = newStatus;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus
                ? 'Barumsi mallattoo keessa kaa\'ameera'
                : 'Mallattoon haqameera',
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showSleepTimerSheet(
    BuildContext context,
    AudioPlayerProvider audioProv,
    AppLocalizations loc,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1E293B),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.bedtime_rounded,
                        color: AppColors.gold,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        loc.translate('sleepTimer'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white70,
                    ),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: Color(0xFF334155), height: 1),
              const SizedBox(height: 10),

              // Timer Options
              ...[15, 30, 45, 60].map((mins) {
                final isCurrent = audioProv.sleepTimerMinutes == mins;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    isCurrent
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: isCurrent ? AppColors.gold : const Color(0xFF94A3B8),
                  ),
                  title: Text(
                    '$mins daqiiqaa ($mins minutes)',
                    style: TextStyle(
                      color: isCurrent ? AppColors.gold : Colors.white,
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    audioProv.setSleepTimer(mins);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          loc.translateWithParams('sleepTimerSet', {
                            'min': '$mins',
                          }),
                        ),
                        duration: const Duration(seconds: 2),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                );
              }),

              if (audioProv.sleepTimerMinutes != null) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFCA5A5),
                      side: const BorderSide(color: Color(0xFFEF4444)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.timer_off_rounded, size: 18),
                    label: Text(loc.translate('sleepTimerCancelled')),
                    onPressed: () {
                      audioProv.cancelSleepTimer();
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _openQuickNotesSheet() {
    _openQuickNotesSheetAfterAuth();
  }

  Future<void> _openQuickNotesSheetAfterAuth() async {
    if (!await _requireAuthenticated()) return;
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    final coursesProv = context.read<CoursesProvider>();
    final existingNote = coursesProv.getNoteForLesson(widget.lesson.id);
    final noteController = TextEditingController(
      text: existingNote?.noteText ?? '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Yaadannoo Darsii Kanaa',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: 'Qabxiiwwan ijoo darsii kana irraa qabattan barreessaa...',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      final note = StudentNoteModel(
                        id:
                            existingNote?.id ??
                            'note_${DateTime.now().millisecondsSinceEpoch}',
                        studentId: studentId,
                        courseId: widget.courseId,
                        monthNumber: widget.lesson.monthNumber,
                        lessonId: widget.lesson.id,
                        noteText: noteController.text.trim(),
                        updatedAt: DateTime.now(),
                      );
                      await coursesProv.saveStudentNote(note);
                      if (ctx.mounted) {
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Yaadannoon keessan olkaa\'ameera!'),
                            duration: Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    child: const Text('Yaadannoo Olkaa\'i (Save Note)'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.lesson.isAuthorized) {
      return ProtectedContentGate(lessonTitle: widget.lesson.title);
    }
    if (_isLoadingMedia) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F172A),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_mediaError != null) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(title: const Text('Audio')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _mediaError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      );
    }
    final audioProv = context.watch<AudioPlayerProvider>();
    final loc = AppLocalizations.of(context);
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    final downloadStatus = _downloadService.getStatus(
      widget.lesson.id,
      'audio',
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.courseTitle,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF94A3B8),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Ji\'a ${widget.lesson.monthNumber} • Sagalee Darsii',
              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ],
        ),
        actions: [
          // Sleep Timer Button
          IconButton(
            tooltip: loc.translate('sleepTimer'),
            icon: Icon(
              audioProv.sleepTimerRemainingSeconds != null
                  ? Icons.bedtime_rounded
                  : Icons.bedtime_outlined,
              color: audioProv.sleepTimerRemainingSeconds != null
                  ? AppColors.gold
                  : Colors.white70,
            ),
            onPressed: () => _showSleepTimerSheet(context, audioProv, loc),
          ),
          // Bookmark Button
          IconButton(
            tooltip: 'Mallatteessi',
            icon: Icon(
              _isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: _isBookmarked ? AppColors.accentGold : Colors.white70,
            ),
            onPressed: _toggleBookmark,
          ),
          // Download Button
          IconButton(
            tooltip: 'Audio Buusi',
            icon: downloadStatus == DownloadStatus.downloaded
                ? const Icon(
                    Icons.download_done_rounded,
                    color: AppColors.emeraldGreen,
                  )
                : const Icon(Icons.download_rounded, color: Colors.white70),
            onPressed: _downloadAudio,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 12),

                    // Beautiful Islamic Artwork / Waveform Player Stage
                    Container(
                      width: 230,
                      height: 230,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF064E3B), Color(0xFF087A45)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.35),
                            blurRadius: 30,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Ornate Islamic geometric circular background
                          Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.gold.withOpacity(0.4),
                                width: 2,
                              ),
                            ),
                          ),
                          Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.15),
                                width: 1.5,
                              ),
                            ),
                          ),

                          // Center Icon & Pulse
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.headset_rounded,
                                size: 64,
                                color: Colors.white.withOpacity(0.95),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.35),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  audioProv.isPlaying
                                      ? 'TAPHACHAA JIRA'
                                      : 'DHABBACHUU',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    letterSpacing: 1.1,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.gold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Offline Badge if cached
                    if (audioProv.isOffline)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF064E3B),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF059669)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.offline_pin_rounded,
                              color: Color(0xFF6EE7B7),
                              size: 14,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Tooftaa Sarara Malee (Offline Available)',
                              style: TextStyle(
                                color: Color(0xFF6EE7B7),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 16),

                    // Lesson Title & Instructor
                    Text(
                      widget.lesson.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 16,
                          color: AppColors.gold,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          widget.instructor,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFFCBD5E1),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Waveform simulation
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(24, (index) {
                        final heights = [
                          10.0,
                          16.0,
                          24.0,
                          18.0,
                          32.0,
                          28.0,
                          14.0,
                          22.0,
                        ];
                        final h = heights[index % heights.length];
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 2.2),
                          width: 4,
                          height: audioProv.isPlaying
                              ? (h * (0.6 + (_waveController.value * 0.7)))
                              : (h * 0.4),
                          decoration: BoxDecoration(
                            color: audioProv.isPlaying
                                ? AppColors.gold
                                : const Color(0xFF475569),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),

                    // Interactive Slider
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.primary,
                        inactiveTrackColor: const Color(0xFF334155),
                        thumbColor: AppColors.gold,
                        trackHeight: 4,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 7,
                        ),
                      ),
                      child: Slider(
                        value: audioProv.currentSeconds.clamp(
                          0.0,
                          audioProv.totalSeconds,
                        ),
                        min: 0.0,
                        max: audioProv.totalSeconds,
                        onChanged: (val) => audioProv.seekTo(val, studentId),
                      ),
                    ),

                    // Current / Total Time & Sleep Timer indicator
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            audioProv.formatTime(audioProv.currentSeconds),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF94A3B8),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (audioProv.sleepTimerRemainingSeconds != null)
                            Row(
                              children: [
                                const Icon(
                                  Icons.bedtime_rounded,
                                  size: 12,
                                  color: AppColors.gold,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  audioProv.formatTime(
                                    audioProv.sleepTimerRemainingSeconds!
                                        .toDouble(),
                                  ),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.gold,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          Text(
                            audioProv.formatTime(audioProv.totalSeconds),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF94A3B8),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Playback Controls (-10s, Play/Pause, +10s)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Skip -10s
                        IconButton(
                          iconSize: 38,
                          color: Colors.white,
                          icon: const Icon(Icons.replay_10_rounded),
                          onPressed: () =>
                              audioProv.skipBackward(10, studentId),
                        ),
                        const SizedBox(width: 24),

                        // Large Play/Pause Toggle
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.5),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: IconButton(
                            iconSize: 36,
                            color: Colors.white,
                            icon: Icon(
                              audioProv.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            onPressed: () =>
                                audioProv.togglePlayPause(studentId),
                          ),
                        ),
                        const SizedBox(width: 24),

                        // Skip +10s
                        IconButton(
                          iconSize: 38,
                          color: Colors.white,
                          icon: const Icon(Icons.forward_10_rounded),
                          onPressed: () => audioProv.skipForward(10, studentId),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Speed Selector Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [0.75, 1.0, 1.25, 1.5, 2.0].map((speed) {
                          final isSelected = audioProv.playbackSpeed == speed;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: ChoiceChip(
                              label: Text('${speed}x'),
                              selected: isSelected,
                              selectedColor: AppColors.primary,
                              backgroundColor: const Color(0xFF1E293B),
                              labelStyle: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF94A3B8),
                              ),
                              onSelected: (_) =>
                                  audioProv.setPlaybackSpeed(speed),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Quick Action: Write Note
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: const Color(0xFF1E293B),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF475569)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(
                        Icons.edit_note_rounded,
                        color: AppColors.gold,
                      ),
                      label: const Text('Yaadannoo Barreessi (Notes)'),
                      onPressed: _openQuickNotesSheet,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
