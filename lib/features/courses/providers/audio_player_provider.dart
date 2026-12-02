import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/lesson_model.dart';
import '../services/download_service.dart';
import '../services/learning_service.dart';

class AudioPlayerProvider with ChangeNotifier {
  static final AudioPlayerProvider _instance = AudioPlayerProvider._internal();
  factory AudioPlayerProvider() => _instance;
  AudioPlayerProvider._internal();

  LessonModel? _currentLesson;
  String? _currentCourseId;
  String? _currentCourseTitle;
  String? _currentInstructor;

  bool _isPlaying = false;
  double _currentSeconds = 0.0;
  double _totalSeconds = 1720.0; // 28:40 default
  double _playbackSpeed = 1.0;
  bool _isMiniPlayerVisible = false;

  Timer? _playbackTimer;
  Timer? _sleepTimer;
  int? _sleepTimerMinutes;
  int? _sleepTimerRemainingSeconds;

  final LearningService _learningService = LearningService();
  final DownloadService _downloadService = DownloadService();
  AudioPlayer? _player;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;

    final player = AudioPlayer();
    _player = player;
    _positionSubscription = player.positionStream.listen((position) {
      if (_usingFixturePlayback || _disposed) return;
      _currentSeconds = position.inMilliseconds / 1000.0;
      notifyListeners();
    });
    _durationSubscription = player.durationStream.listen((duration) {
      if (_usingFixturePlayback || _disposed || duration == null) return;
      _totalSeconds = duration.inMilliseconds / 1000.0;
      notifyListeners();
    });
    _playerStateSubscription = player.playerStateStream.listen((state) {
      if (_usingFixturePlayback || _disposed) return;
      _isPlaying = state.playing;
      if (state.processingState == ProcessingState.completed) {
        _isPlaying = false;
        _persistCurrentPosition(studentId: 'guest', isFinished: true);
      }
      notifyListeners();
    });
    return player;
  }

  bool _usingFixturePlayback = false;
  bool _disposed = false;

  // Getters
  LessonModel? get currentLesson => _currentLesson;
  String? get currentCourseId => _currentCourseId;
  String? get currentCourseTitle => _currentCourseTitle;
  String? get currentInstructor => _currentInstructor;
  bool get isPlaying => _isPlaying;
  double get currentSeconds => _currentSeconds;
  double get totalSeconds => _totalSeconds;
  double get playbackSpeed => _playbackSpeed;
  bool get isMiniPlayerVisible => _isMiniPlayerVisible;
  int? get sleepTimerMinutes => _sleepTimerMinutes;
  int? get sleepTimerRemainingSeconds => _sleepTimerRemainingSeconds;

  double get progressPercent => _totalSeconds > 0
      ? (_currentSeconds / _totalSeconds).clamp(0.0, 1.0)
      : 0.0;

  bool get isOffline =>
      _currentLesson != null &&
      _downloadService.isDownloaded(_currentLesson!.id, 'audio');

  String formatTime(double seconds) {
    final int totalSec = seconds.toInt();
    final int mins = totalSec ~/ 60;
    final int secs = totalSec % 60;
    final String minsStr = mins.toString().padLeft(2, '0');
    final String secsStr = secs.toString().padLeft(2, '0');
    return '$minsStr:$secsStr';
  }

  void _parseDuration(String durationStr) {
    final parts = durationStr.split(':');
    if (parts.length == 2) {
      final mins = double.tryParse(parts[0]) ?? 20.0;
      final secs = double.tryParse(parts[1]) ?? 0.0;
      _totalSeconds = (mins * 60) + secs;
    } else {
      _totalSeconds = 1720.0;
    }
  }

  /// Start playing a darsii audio lesson
  Future<void> playLesson({
    required LessonModel lesson,
    required String courseId,
    required String courseTitle,
    required String instructor,
    String? studentId,
    String? mediaUrl,
  }) async {
    // If the exact same lesson is already loaded
    if (_currentLesson?.id == lesson.id) {
      if (!_isPlaying) {
        resume();
      }
      _isMiniPlayerVisible = true;
      notifyListeners();
      return;
    }

    // Save previous lesson position before switching
    _persistCurrentPosition(studentId: studentId ?? 'guest');

    _currentLesson = lesson;
    _currentCourseId = courseId;
    _currentCourseTitle = courseTitle;
    _currentInstructor = instructor;
    _parseDuration(lesson.duration);
    _isMiniPlayerVisible = true;
    _usingFixturePlayback = SupabaseConfig.demoDataEnabled;

    // Restore last position from cache or learning service
    final resolvedStudentId = studentId ?? 'guest';
    final progress = await _learningService.getLessonProgress(
      studentId: resolvedStudentId,
      lessonId: lesson.id,
    );

    if (progress != null && progress.lastPositionSeconds > 0) {
      _currentSeconds = progress.lastPositionSeconds.toDouble().clamp(
        0.0,
        _totalSeconds,
      );
    } else {
      // Check SharedPreferences fallback
      final prefs = await SharedPreferences.getInstance();
      final cachedPos = prefs.getInt('last_pos_${lesson.id}') ?? 0;
      _currentSeconds = cachedPos.toDouble().clamp(0.0, _totalSeconds);
    }

    if (_usingFixturePlayback) {
      _isPlaying = true;
      _startTimer(resolvedStudentId);
      notifyListeners();
      return;
    }

    final source = mediaUrl ?? lesson.audioUrl;
    if (source == null || source.trim().isEmpty) {
      _isPlaying = false;
      notifyListeners();
      return;
    }

    try {
      final player = _ensurePlayer();
      await player.setUrl(source);
      if (_currentSeconds > 0) {
        await player.seek(
          Duration(milliseconds: (_currentSeconds * 1000).round()),
        );
      }
      await player.play();
    } catch (e) {
      _isPlaying = false;
      debugPrint('Audio media could not be loaded (${e.runtimeType}).');
    }
    notifyListeners();
  }

  void resume([String? studentId]) {
    if (_currentLesson == null) return;
    if (!_usingFixturePlayback) {
      final player = _ensurePlayer();
      unawaited(player.play());
      _isPlaying = true;
      notifyListeners();
      return;
    }
    _isPlaying = true;
    _startTimer(studentId ?? 'guest');
    notifyListeners();
  }

  void pause([String? studentId]) {
    if (!_usingFixturePlayback) {
      final player = _player;
      if (player != null) unawaited(player.pause());
      _isPlaying = false;
      _persistCurrentPosition(studentId: studentId ?? 'guest');
      notifyListeners();
      return;
    }
    _isPlaying = false;
    _playbackTimer?.cancel();
    _persistCurrentPosition(studentId: studentId ?? 'guest');
    notifyListeners();
  }

  void togglePlayPause([String? studentId]) {
    if (_isPlaying) {
      pause(studentId);
    } else {
      resume(studentId);
    }
  }

  void seekTo(double value, [String? studentId]) {
    _currentSeconds = value.clamp(0.0, _totalSeconds);
    if (!_usingFixturePlayback) {
      final player = _player;
      if (player != null) {
        unawaited(
          player.seek(Duration(milliseconds: (_currentSeconds * 1000).round())),
        );
      }
    }
    notifyListeners();
    _persistCurrentPosition(studentId: studentId ?? 'guest');
  }

  void skipForward([int seconds = 10, String? studentId]) {
    seekTo(_currentSeconds + seconds, studentId);
  }

  void skipBackward([int seconds = 10, String? studentId]) {
    seekTo(_currentSeconds - seconds, studentId);
  }

  void setPlaybackSpeed(double speed) {
    _playbackSpeed = speed;
    if (!_usingFixturePlayback) {
      final player = _player;
      if (player != null) unawaited(player.setSpeed(speed));
    } else if (_isPlaying) {
      _startTimer('guest');
    }
    notifyListeners();
  }

  void setSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    _sleepTimerMinutes = minutes;
    _sleepTimerRemainingSeconds = minutes * 60;
    notifyListeners();

    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sleepTimerRemainingSeconds != null &&
          _sleepTimerRemainingSeconds! > 0) {
        _sleepTimerRemainingSeconds = _sleepTimerRemainingSeconds! - 1;
        notifyListeners();
      } else {
        timer.cancel();
        _sleepTimerMinutes = null;
        _sleepTimerRemainingSeconds = null;
        pause();
      }
    });
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimerMinutes = null;
    _sleepTimerRemainingSeconds = null;
    notifyListeners();
  }

  void closeMiniPlayer() {
    pause();
    _isMiniPlayerVisible = false;
    notifyListeners();
  }

  void _startTimer(String studentId) {
    _playbackTimer?.cancel();
    _playbackTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _currentSeconds += 1.0 * _playbackSpeed;
      if (_currentSeconds >= _totalSeconds) {
        _currentSeconds = _totalSeconds;
        _isPlaying = false;
        timer.cancel();
        _persistCurrentPosition(studentId: studentId, isFinished: true);
      } else {
        // Auto-persist every 10 seconds
        if (_currentSeconds.toInt() % 10 == 0) {
          _persistCurrentPosition(studentId: studentId);
        }
      }
      notifyListeners();
    });
  }

  Future<void> _persistCurrentPosition({
    required String studentId,
    bool isFinished = false,
  }) async {
    if (_currentLesson == null || _currentCourseId == null) return;
    try {
      await _learningService.updateLessonPosition(
        studentId: studentId,
        courseId: _currentCourseId!,
        lessonId: _currentLesson!.id,
        positionSeconds: _currentSeconds.toInt(),
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        'last_pos_${_currentLesson!.id}',
        _currentSeconds.toInt(),
      );

      if (isFinished) {
        await _learningService.markLessonCompleted(
          studentId: studentId,
          courseId: _currentCourseId!,
          lessonId: _currentLesson!.id,
          isCompleted: true,
        );
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _disposed = true;
    _playbackTimer?.cancel();
    _sleepTimer?.cancel();
    final positionSubscription = _positionSubscription;
    final durationSubscription = _durationSubscription;
    final playerStateSubscription = _playerStateSubscription;
    final player = _player;
    if (positionSubscription != null) {
      unawaited(positionSubscription.cancel());
    }
    if (durationSubscription != null) {
      unawaited(durationSubscription.cancel());
    }
    if (playerStateSubscription != null) {
      unawaited(playerStateSubscription.cancel());
    }
    if (player != null) unawaited(player.dispose());
    super.dispose();
  }
}
