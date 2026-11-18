import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/models/student_note_model.dart';
import '../../../core/widgets/auth_required_dialog.dart';
import '../../../core/widgets/protected_content_gate.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/courses_provider.dart';
import '../services/download_service.dart';
import '../services/academic_service.dart';
import '../services/learning_service.dart';
import 'ask_lesson_question_dialog.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;
  final String instructor;
  final LessonModel lesson;

  const VideoPlayerScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
    required this.instructor,
    required this.lesson,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  bool _isPlaying = false;
  bool _isFullscreen = false;
  bool _isBuffering = false;
  double _currentSeconds = 0.0;
  double _totalSeconds = 1260.0; // 21:00 default
  double _playbackSpeed = 1.0;
  Timer? _playbackTimer;
  late final DownloadService _downloadService;
  late final LearningService _learningService;
  final TextEditingController _noteController = TextEditingController();
  bool _isNoteSaved = false;
  late final bool _useFixturePreview;
  VideoPlayerController? _videoController;
  String? _mediaError;
  bool _isLoadingMedia = true;

  @override
  void initState() {
    super.initState();
    _downloadService = DownloadService();
    _learningService = LearningService();
    _useFixturePreview =
        SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady;
    _parseDuration();
    _loadNote();
    if (_useFixturePreview) {
      _isLoadingMedia = false;
    } else {
      _loadVideoMedia();
    }
  }

  Future<bool> _requireAuthenticated() async {
    if (_useFixturePreview) return true;
    if (!context.read<AuthProvider>().isVisitor) return true;
    await AuthRequiredDialog.show(context);
    return false;
  }

  Future<void> _loadVideoMedia() async {
    final url = await AcademicService().getAuthorizedLessonMediaUrl(
      widget.lesson,
    );
    if (!mounted) return;
    if (url == null || url.isEmpty) {
      setState(() {
        _isLoadingMedia = false;
        _mediaError = 'Viidiyoo dhugaa lesson kanaaf hin argamne.';
      });
      return;
    }

    try {
      final controller = VideoPlayerController.networkUrl(Uri.parse(url));
      await controller.initialize();
      controller.addListener(_handleVideoValue);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _videoController = controller;
      _totalSeconds = controller.value.duration.inMilliseconds / 1000.0;
      setState(() => _isLoadingMedia = false);
    } catch (e) {
      setState(() {
        _isLoadingMedia = false;
        _mediaError = 'Viidiyoo faayila banuun hin milkoofne.';
      });
    }
  }

  void _handleVideoValue() {
    final controller = _videoController;
    if (!mounted || controller == null || !controller.value.isInitialized) {
      return;
    }
    final position = controller.value.position.inMilliseconds / 1000.0;
    final duration = controller.value.duration.inMilliseconds / 1000.0;
    if (controller.value.isPlaying != _isPlaying ||
        (position - _currentSeconds).abs() > 0.4) {
      setState(() {
        _isPlaying = controller.value.isPlaying;
        _currentSeconds = position.clamp(0.0, duration);
        _totalSeconds = duration;
      });
    }
    if (controller.value.position >= controller.value.duration &&
        controller.value.duration > Duration.zero) {
      _onVideoFinished();
    }
  }

  void _parseDuration() {
    final dur = widget.lesson.videoDuration ?? widget.lesson.duration;
    final parts = dur.split(':');
    if (parts.length == 2) {
      final mins = double.tryParse(parts[0]) ?? 20.0;
      final secs = double.tryParse(parts[1]) ?? 0.0;
      _totalSeconds = (mins * 60) + secs;
    }
  }

  void _loadNote() async {
    if (context.read<AuthProvider>().isVisitor && !_useFixturePreview) return;
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    final note = await _learningService.getStudentNote(
      studentId: studentId,
      lessonId: widget.lesson.id,
    );
    if (mounted && note != null) {
      _noteController.text = note.noteText;
    }
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    _noteController.dispose();
    _videoController?.removeListener(_handleVideoValue);
    _videoController?.dispose();
    if (_isFullscreen) {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
    super.dispose();
  }

  void _togglePlayPause() {
    if (!_useFixturePreview) {
      final controller = _videoController;
      if (controller == null) return;
      if (controller.value.isPlaying) {
        controller.pause();
      } else {
        controller.play();
      }
      return;
    }
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _simulateBufferingThenPlay();
      } else {
        _playbackTimer?.cancel();
      }
    });
  }

  void _simulateBufferingThenPlay() {
    _playbackTimer?.cancel();
    if (_currentSeconds == 0) {
      setState(() => _isBuffering = true);
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        setState(() => _isBuffering = false);
        _startTimer();
      });
    } else {
      _startTimer();
    }
  }

  void _startTimer() {
    _playbackTimer?.cancel();
    _playbackTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _currentSeconds += 1.0 * _playbackSpeed;
        if (_currentSeconds >= _totalSeconds) {
          _currentSeconds = _totalSeconds;
          _isPlaying = false;
          timer.cancel();
          _onVideoFinished();
        }
      });
    });
  }

  void _seekTo(double value) {
    if (!_useFixturePreview) {
      _videoController?.seekTo(Duration(milliseconds: (value * 1000).round()));
      return;
    }
    setState(() {
      _currentSeconds = value.clamp(0.0, _totalSeconds);
    });
    if (context.read<AuthProvider>().isVisitor && !_useFixturePreview) return;
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    _learningService.updateLessonPosition(
      studentId: studentId,
      courseId: widget.courseId,
      lessonId: widget.lesson.id,
      positionSeconds: _currentSeconds.toInt(),
    );
  }

  void _toggleFullscreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
      if (_isFullscreen) {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
      } else {
        SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      }
    });
  }

  void _onVideoFinished() {
    if (context.read<AuthProvider>().isVisitor && !_useFixturePreview) return;
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    context.read<CoursesProvider>().markLessonCompleted(
      studentId: studentId,
      courseId: widget.courseId,
      lessonId: widget.lesson.id,
      isCompleted: true,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Masha\'Allah! Viidiyoo darsii kanaa daawwattanii xumurtaniittu.',
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatTime(double totalSecs) {
    final int minutes = totalSecs ~/ 60;
    final int seconds = totalSecs.toInt() % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _downloadVideo() async {
    if (!await _requireAuthenticated()) return;
    final status = _downloadService.getStatus(widget.lesson.id, 'video');
    if (status == DownloadStatus.downloaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Viidiyoon kun duraan buufameera (Downloaded).'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Viidiyoo buusuun jalqabameera...'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );

    await _downloadService.startDownload(
      lessonId: widget.lesson.id,
      resourceType: 'video',
      title: widget.lesson.title,
      authorizedByBackend: widget.lesson.isAuthorized,
      url: widget.lesson.videoUrl,
    );
    if (mounted) setState(() {});
  }

  void _saveNote() async {
    final text = _noteController.text.trim();
    if (text.isEmpty) return;
    if (!await _requireAuthenticated()) return;

    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    final note = StudentNoteModel(
      id: 'note_${DateTime.now().millisecondsSinceEpoch}',
      studentId: studentId,
      courseId: widget.courseId,
      monthNumber: widget.lesson.monthNumber,
      lessonId: widget.lesson.id,
      noteText: text,
      updatedAt: DateTime.now(),
    );

    await context.read<CoursesProvider>().saveStudentNote(note);
    if (mounted) {
      setState(() => _isNoteSaved = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Yaadannoon darsii kanaa olkaa\'ameera!'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.lesson.isAuthorized) {
      return ProtectedContentGate(lessonTitle: widget.lesson.title);
    }
    if (_isLoadingMedia) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_mediaError != null && !_useFixturePreview) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.lesson.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_mediaError!, textAlign: TextAlign.center),
          ),
        ),
      );
    }
    final downloadStatus = _downloadService.getStatus(
      widget.lesson.id,
      'video',
    );

    if (_isFullscreen) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              _buildVideoPlayerStage(),
              Positioned(
                top: 16,
                right: 16,
                child: IconButton(
                  icon: const Icon(
                    Icons.fullscreen_exit_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                  onPressed: _toggleFullscreen,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimaryLight,
        elevation: 0.5,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.lesson.title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${widget.courseTitle} • Viidiyoo',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Viidiyoo Buusi',
            icon: downloadStatus == DownloadStatus.downloaded
                ? const Icon(
                    Icons.download_done_rounded,
                    color: AppColors.primary,
                  )
                : const Icon(Icons.download_rounded),
            onPressed: _downloadVideo,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Video Stage (16:9)
            _buildVideoPlayerStage(),

            // Lesson Details and Tabs
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title and Instructor
                    Text(
                      widget.lesson.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_pin_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.instructor,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Ji\'a ${widget.lesson.monthNumber}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.lesson.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondaryLight,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Actions Bar: Ask a Question & Mark Completed
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              AskLessonQuestionDialog.show(
                                context,
                                courseId: widget.courseId,
                                courseTitle: widget.courseTitle,
                                lesson: widget.lesson,
                              );
                            },
                            icon: const Icon(
                              Icons.help_outline_rounded,
                              size: 18,
                            ),
                            label: const Text(
                              'Gaaffii Gaafadhu',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              final studentId =
                                  context
                                      .read<AuthProvider>()
                                      .currentUser
                                      ?.id ??
                                  'guest';
                              context
                                  .read<CoursesProvider>()
                                  .markLessonCompleted(
                                    studentId: studentId,
                                    courseId: widget.courseId,
                                    lessonId: widget.lesson.id,
                                    isCompleted: true,
                                  );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Barumsa xumurtaniittu!'),
                                  backgroundColor: AppColors.primary,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                            ),
                            label: const Text(
                              'Xumureera',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Private Notes Section
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.edit_note_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Yaadannoo Koo (My Private Notes)',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimaryLight,
                                ),
                              ),
                              const Spacer(),
                              if (_isNoteSaved)
                                const Text(
                                  'Olkaa\'ameera ✓',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _noteController,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: 'Qabxiiwwan darsii kana irraa hubattan barreessaa...',
                              hintStyle: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade400,
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E8F0),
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
                              onPressed: _saveNote,
                              child: const Text('Yaadannoo Olkaa\'i'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPlayerStage() {
    if (!_useFixturePreview) return _buildActualVideoPlayerStage();
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        color: Colors.black,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background Artwork / Canvas
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.video_library_rounded,
                      size: 44,
                      color: Colors.white.withOpacity(0.25),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.lesson.title,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.6),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Buffering Indicator
            if (_isBuffering)
              const Center(
                child: CircularProgressIndicator(
                  color: AppColors.accentGold,
                  strokeWidth: 3,
                ),
              ),

            // Center Play / Pause Button
            if (!_isBuffering)
              GestureDetector(
                onTap: _togglePlayPause,
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white30, width: 1.5),
                  ),
                  child: Icon(
                    _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ),

            // Bottom Controls Bar (Scrubber, Time, Fullscreen, Speed)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.85),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Scrubber Bar
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.primary,
                        inactiveTrackColor: Colors.white24,
                        thumbColor: Colors.white,
                        trackHeight: 3,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 6,
                        ),
                      ),
                      child: Slider(
                        value: _currentSeconds.clamp(0.0, _totalSeconds),
                        min: 0.0,
                        max: _totalSeconds,
                        onChanged: _seekTo,
                      ),
                    ),

                    // Controls Row
                    Row(
                      children: [
                        GestureDetector(
                          onTap: _togglePlayPause,
                          child: Icon(
                            _isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_formatTime(_currentSeconds)} / ${_formatTime(_totalSeconds)}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),

                        // Playback Speed Toggle
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              if (_playbackSpeed == 1.0) {
                                _playbackSpeed = 1.25;
                              } else if (_playbackSpeed == 1.25) {
                                _playbackSpeed = 1.5;
                              } else {
                                _playbackSpeed = 1.0;
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${_playbackSpeed}x',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Fullscreen Toggle
                        GestureDetector(
                          onTap: _toggleFullscreen,
                          child: Icon(
                            _isFullscreen
                                ? Icons.fullscreen_exit_rounded
                                : Icons.fullscreen_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActualVideoPlayerStage() {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) {
      return const AspectRatio(
        aspectRatio: 16 / 9,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return AspectRatio(
      aspectRatio: controller.value.aspectRatio,
      child: Stack(
        alignment: Alignment.center,
        children: [
          VideoPlayer(controller),
          if (!controller.value.isPlaying)
            GestureDetector(
              onTap: _togglePlayPause,
              child: Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 38,
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: Colors.black54,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _togglePlayPause,
                    color: Colors.white,
                    icon: Icon(
                      controller.value.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                  ),
                  Expanded(
                    child: VideoProgressIndicator(
                      controller,
                      allowScrubbing: true,
                      colors: const VideoProgressColors(
                        playedColor: AppColors.primary,
                        bufferedColor: Colors.white54,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _toggleFullscreen,
                    color: Colors.white,
                    icon: const Icon(Icons.fullscreen_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
