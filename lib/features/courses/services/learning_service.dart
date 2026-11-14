import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/models/student_note_model.dart';
import '../../../core/models/student_progress_model.dart';

class LearningService {
  static final LearningService _instance = LearningService._internal();
  factory LearningService() => _instance;
  LearningService._internal();

  SupabaseClient? get _client => SupabaseConfig.client;

  // In-memory caching for offline & fallback use
  final Map<String, StudentLessonProgressModel> _progressCache = {};
  final Map<String, StudentNoteModel> _notesCache = {};

  String _progressKey(String studentId, String lessonId) => '${studentId}_$lessonId';
  String _noteKey(String studentId, String lessonId) => '${studentId}_$lessonId';

  /// Mark lesson as completed or toggle completion
  Future<bool> markLessonCompleted({
    required String studentId,
    required String courseId,
    required String lessonId,
    required bool isCompleted,
  }) async {
    final key = _progressKey(studentId, lessonId);
    final now = DateTime.now();

    final current = _progressCache[key] ??
        StudentLessonProgressModel(
          studentId: studentId,
          courseId: courseId,
          lessonId: lessonId,
        );

    final updated = current.copyWith(
      isCompleted: isCompleted,
      completedAt: isCompleted ? now : null,
    );
    _progressCache[key] = updated;

    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        await client.from('student_lesson_progress').upsert({
          'student_id': studentId,
          'course_id': courseId,
          'lesson_id': lessonId,
          'is_completed': isCompleted,
          'completed_at': isCompleted ? now.toIso8601String() : null,
        });
      } catch (e) {
        debugPrint('⚠️ Supabase error marking lesson progress: $e');
        // Cache holds the local progress
      }
    }

    return true;
  }

  /// Update last playback or read position
  Future<void> updateLessonPosition({
    required String studentId,
    required String courseId,
    required String lessonId,
    required int positionSeconds,
  }) async {
    final key = _progressKey(studentId, lessonId);
    final current = _progressCache[key] ??
        StudentLessonProgressModel(
          studentId: studentId,
          courseId: courseId,
          lessonId: lessonId,
        );

    final updated = current.copyWith(lastPositionSeconds: positionSeconds);
    _progressCache[key] = updated;

    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        await client.from('student_lesson_progress').upsert({
          'student_id': studentId,
          'course_id': courseId,
          'lesson_id': lessonId,
          'last_position_seconds': positionSeconds,
        });
      } catch (e) {
        debugPrint('⚠️ Supabase error updating position: $e');
      }
    }
  }

  /// Toggle bookmark for lesson
  Future<bool> toggleBookmark({
    required String studentId,
    required String courseId,
    required String lessonId,
  }) async {
    final key = _progressKey(studentId, lessonId);
    final current = _progressCache[key] ??
        StudentLessonProgressModel(
          studentId: studentId,
          courseId: courseId,
          lessonId: lessonId,
        );

    final newBookmark = !current.isBookmarked;
    final updated = current.copyWith(isBookmarked: newBookmark);
    _progressCache[key] = updated;

    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        await client.from('student_lesson_progress').upsert({
          'student_id': studentId,
          'course_id': courseId,
          'lesson_id': lessonId,
          'is_bookmarked': newBookmark,
        });
      } catch (e) {
        debugPrint('⚠️ Supabase error updating bookmark: $e');
      }
    }

    return newBookmark;
  }

  /// Retrieve progress for a single lesson
  Future<StudentLessonProgressModel?> getLessonProgress({
    required String studentId,
    required String lessonId,
  }) async {
    final key = _progressKey(studentId, lessonId);
    if (_progressCache.containsKey(key)) {
      return _progressCache[key];
    }

    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        final res = await client
            .from('student_lesson_progress')
            .select()
            .eq('student_id', studentId)
            .eq('lesson_id', lessonId)
            .maybeSingle();

        if (res != null) {
          final progress = StudentLessonProgressModel.fromJson(res);
          _progressCache[key] = progress;
          return progress;
        }
      } catch (e) {
        debugPrint('⚠️ Supabase error fetching lesson progress: $e');
      }
    }

    return null;
  }

  /// Retrieve all progress records for a course
  Future<Map<String, StudentLessonProgressModel>> getCourseProgress({
    required String studentId,
    required String courseId,
  }) async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        final res = await client
            .from('student_lesson_progress')
            .select()
            .eq('student_id', studentId)
            .eq('course_id', courseId);

        final Map<String, StudentLessonProgressModel> result = {};
        for (final item in (res as List<dynamic>)) {
          final p = StudentLessonProgressModel.fromJson(item as Map<String, dynamic>);
          _progressCache[_progressKey(studentId, p.lessonId)] = p;
          result[p.lessonId] = p;
        }
        return result;
      } catch (e) {
        debugPrint('⚠️ Supabase error fetching course progress: $e');
      }
    }

    // Fallback to cache entries
    final Map<String, StudentLessonProgressModel> result = {};
    _progressCache.forEach((key, value) {
      if (value.studentId == studentId && value.courseId == courseId) {
        result[value.lessonId] = value;
      }
    });
    return result;
  }

  // ===========================================================================
  // STUDENT PRIVATE NOTES
  // ===========================================================================

  /// Retrieve note for a specific lesson
  Future<StudentNoteModel?> getStudentNote({
    required String studentId,
    required String lessonId,
  }) async {
    final key = _noteKey(studentId, lessonId);
    if (_notesCache.containsKey(key)) {
      return _notesCache[key];
    }

    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        final res = await client
            .from('student_notes')
            .select()
            .eq('student_id', studentId)
            .eq('lesson_id', lessonId)
            .maybeSingle();

        if (res != null) {
          final note = StudentNoteModel.fromJson(res);
          _notesCache[key] = note;
          return note;
        }
      } catch (e) {
        debugPrint('⚠️ Supabase error getting student note: $e');
      }
    }

    return null;
  }

  /// Save or update a student's private note
  Future<bool> saveStudentNote(StudentNoteModel note) async {
    final key = _noteKey(note.studentId, note.lessonId);
    final updatedNote = note.copyWith(updatedAt: DateTime.now());
    _notesCache[key] = updatedNote;

    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        await client.from('student_notes').upsert(updatedNote.toJson());
        return true;
      } catch (e) {
        debugPrint('⚠️ Supabase error saving student note: $e');
        // Note is preserved in memory cache
        return true;
      }
    }

    return true;
  }

  /// Fetch all notes written by a student across all lessons
  Future<List<StudentNoteModel>> getAllNotesForStudent(String studentId) async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        final res = await client
            .from('student_notes')
            .select()
            .eq('student_id', studentId)
            .order('updated_at', ascending: false);

        return (res as List<dynamic>)
            .map((item) => StudentNoteModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (e) {
        debugPrint('⚠️ Supabase error fetching all notes: $e');
      }
    }

    return _notesCache.values
        .where((n) => n.studentId == studentId)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }
}
