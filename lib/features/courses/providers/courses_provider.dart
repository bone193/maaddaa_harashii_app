import 'package:flutter/material.dart';

import 'dart:typed_data';

import '../../../core/models/academic_level_model.dart';
import '../../../core/models/course_model.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/models/student_note_model.dart';
import '../../../core/models/student_progress_model.dart';
import '../services/academic_service.dart';
import '../services/learning_service.dart';

class CoursesProvider with ChangeNotifier {
  final AcademicService _academicService = AcademicService();
  final LearningService _learningService = LearningService();

  List<CourseModel> _courses = [];
  List<AcademicLevelModel> _academicLevels = [];
  bool _isLoading = false;
  bool _isOffline = false;
  String? _currentAcademicLevelId;
  String? _currentAcademicYearId;
  String? _currentAcademicYearName;
  String _selectedAcademicYear = '2026/2027';
  int _selectedMonth = 1;
  String? _errorMessage;

  // Student progress & notes state
  final Map<String, StudentLessonProgressModel> _progressMap = {};
  final Map<String, StudentNoteModel> _notesMap = {};

  List<CourseModel> get courses => _courses;
  List<AcademicLevelModel> get academicLevels => _academicLevels;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String? get currentAcademicLevelId => _currentAcademicLevelId;
  String? get currentAcademicYearId => _currentAcademicYearId;
  String? get currentAcademicYearName => _currentAcademicYearName;
  String get selectedAcademicYear => _selectedAcademicYear;
  int get selectedMonth => _selectedMonth;
  String? get errorMessage => _errorMessage;

  CoursesProvider() {
    // Before authentication is restored, expose only public-free metadata.
    // Authenticated students/admins reload with their own authorized scope.
    loadAcademicData(publicOnly: true);
  }

  void setOfflineMode(bool offline) {
    _isOffline = offline;
    notifyListeners();
  }

  void setSelectedMonth(int month) {
    _selectedMonth = month;
    notifyListeners();
  }

  /// Initial load or reload for a student's registered academic level
  Future<void> loadAcademicData({
    String? academicLevelId,
    String? academicYearId,
    String? academicYearName,
    bool requireAcademicYear = false,
    bool publicOnly = false,
    bool isAdmin = false,
  }) async {
    _isLoading = true;
    _currentAcademicLevelId = academicLevelId;
    _currentAcademicYearId = academicYearId;
    _currentAcademicYearName = academicYearName;
    _errorMessage = null;
    notifyListeners();

    try {
      _academicLevels = await _academicService.fetchAcademicLevels();
      _courses = await _academicService.fetchCoursesForAcademicLevel(
        academicLevelId,
        academicYearId: academicYearId,
        academicYearName: academicYearName,
        requireAcademicYear: requireAcademicYear,
        publicOnly: publicOnly,
        isAdmin: isAdmin,
      );
    } catch (e) {
      _errorMessage = 'Rakkoo darsiiwwan fiduu: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get courses belonging to currently selected month
  List<CourseModel> get coursesForSelectedMonth {
    final list = _courses
        .where(
          (c) =>
              c.monthIndex == _selectedMonth ||
              c.lessons.any((l) => l.monthNumber == _selectedMonth),
        )
        .toList();
    list.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return list;
  }

  /// Get course by id
  CourseModel? getCourseById(String courseId) {
    try {
      return _courses.firstWhere((c) => c.id == courseId);
    } catch (_) {
      return null;
    }
  }

  /// Get all lessons for monthly archive grouped by month
  Map<int, List<LessonModel>> getLessonsGroupedByMonth() {
    final Map<int, List<LessonModel>> grouped = {};
    for (final course in _courses) {
      for (final lesson in course.lessons) {
        if (!grouped.containsKey(lesson.monthNumber)) {
          grouped[lesson.monthNumber] = [];
        }
        grouped[lesson.monthNumber]!.add(lesson);
      }
    }
    return grouped;
  }

  // ==========================================================================
  // STUDENT LEARNING PROGRESS & NOTES
  // ==========================================================================

  /// Load student progress for a course
  Future<void> loadStudentProgress(String studentId, String courseId) async {
    try {
      final progress = await _learningService.getCourseProgress(
        studentId: studentId,
        courseId: courseId,
      );
      _progressMap.addAll(progress);
      notifyListeners();
    } catch (e) {
      debugPrint('⚠️ Error loading student progress: $e');
    }
  }

  /// Check if a specific lesson is completed
  bool isLessonCompleted(String lessonId) {
    return _progressMap[lessonId]?.isCompleted ?? false;
  }

  /// Mark or unmark a lesson as completed
  Future<void> markLessonCompleted({
    required String studentId,
    required String courseId,
    required String lessonId,
    required bool isCompleted,
  }) async {
    // Update local state immediately for responsive UI
    final existing =
        _progressMap[lessonId] ??
        StudentLessonProgressModel(
          studentId: studentId,
          courseId: courseId,
          lessonId: lessonId,
        );

    _progressMap[lessonId] = existing.copyWith(
      isCompleted: isCompleted,
      completedAt: isCompleted ? DateTime.now() : null,
    );
    notifyListeners();

    await _learningService.markLessonCompleted(
      studentId: studentId,
      courseId: courseId,
      lessonId: lessonId,
      isCompleted: isCompleted,
    );
  }

  /// Calculate completion percentage for a course (0.0 to 1.0)
  double getCourseProgress(String courseId) {
    final course = getCourseById(courseId);
    if (course == null || course.lessons.isEmpty) return 0.0;

    int completedCount = 0;
    for (final lesson in course.lessons) {
      if (isLessonCompleted(lesson.id)) {
        completedCount++;
      }
    }
    return completedCount / course.lessons.length;
  }

  /// Calculate completion percentage for a specific month in a course
  double getMonthProgress(String courseId, int monthNumber) {
    final course = getCourseById(courseId);
    if (course == null) return 0.0;

    final monthLessons = course.lessons
        .where((l) => l.monthNumber == monthNumber)
        .toList();
    if (monthLessons.isEmpty) return 0.0;

    int completedCount = 0;
    for (final lesson in monthLessons) {
      if (isLessonCompleted(lesson.id)) {
        completedCount++;
      }
    }
    return completedCount / monthLessons.length;
  }

  /// Load private note for a lesson
  Future<StudentNoteModel?> loadStudentNote(
    String studentId,
    String lessonId,
  ) async {
    if (_notesMap.containsKey(lessonId)) {
      return _notesMap[lessonId];
    }
    final note = await _learningService.getStudentNote(
      studentId: studentId,
      lessonId: lessonId,
    );
    if (note != null) {
      _notesMap[lessonId] = note;
      notifyListeners();
    }
    return note;
  }

  /// Get cached note for lesson
  StudentNoteModel? getNoteForLesson(String lessonId) {
    return _notesMap[lessonId];
  }

  /// Save private student note
  Future<bool> saveStudentNote(StudentNoteModel note) async {
    _notesMap[note.lessonId] = note;
    notifyListeners();
    return _learningService.saveStudentNote(note);
  }

  /// Navigation: Get the lesson before the current one in the course
  LessonModel? getPreviousLesson(String courseId, String currentLessonId) {
    final course = getCourseById(courseId);
    if (course == null) return null;

    final sortedLessons = List<LessonModel>.from(course.lessons)
      ..sort((a, b) {
        if (a.monthNumber != b.monthNumber) {
          return a.monthNumber.compareTo(b.monthNumber);
        }
        return a.lessonNumber.compareTo(b.lessonNumber);
      });

    final currentIndex = sortedLessons.indexWhere(
      (l) => l.id == currentLessonId,
    );
    if (currentIndex > 0) {
      return sortedLessons[currentIndex - 1];
    }
    return null;
  }

  /// Navigation: Get the lesson after the current one in the course
  LessonModel? getNextLesson(String courseId, String currentLessonId) {
    final course = getCourseById(courseId);
    if (course == null) return null;

    final sortedLessons = List<LessonModel>.from(course.lessons)
      ..sort((a, b) {
        if (a.monthNumber != b.monthNumber) {
          return a.monthNumber.compareTo(b.monthNumber);
        }
        return a.lessonNumber.compareTo(b.lessonNumber);
      });

    final currentIndex = sortedLessons.indexWhere(
      (l) => l.id == currentLessonId,
    );
    if (currentIndex >= 0 && currentIndex < sortedLessons.length - 1) {
      return sortedLessons[currentIndex + 1];
    }
    return null;
  }

  /// Request access to secure lesson content
  Future<SecureLessonResult> requestLessonAccess({
    required String lessonId,
    required LessonModel metadata,
    required bool isStudentSubscribed,
    required bool isAdminOrTeacher,
  }) async {
    return _academicService.getSecureLessonContent(
      lessonId: lessonId,
      metadata: metadata,
      isStudentSubscribed: isStudentSubscribed,
      isAdminOrTeacher: isAdminOrTeacher,
    );
  }

  /// Toggle offline downloaded status (for audio/media)
  void toggleLessonDownload(String courseId, String lessonId) {
    final courseIndex = _courses.indexWhere((c) => c.id == courseId);
    if (courseIndex == -1) return;

    final lessons = List<LessonModel>.from(_courses[courseIndex].lessons);
    final lessonIndex = lessons.indexWhere((l) => l.id == lessonId);
    if (lessonIndex == -1) return;

    final current = lessons[lessonIndex];
    lessons[lessonIndex] = current.copyWith(
      isDownloaded: !current.isDownloaded,
      localAudioPath: !current.isDownloaded
          ? '/storage/emulated/0/lessons/$lessonId.mp3'
          : null,
    );

    _courses[courseIndex] = _courses[courseIndex].copyWith(lessons: lessons);
    notifyListeners();
  }

  // ==========================================================================
  // ADMINISTRATOR ACTIONS
  // ==========================================================================

  Future<bool> adminAddCourse(CourseModel course) async {
    final success = await _academicService.createCourse(course);
    if (success) {
      await loadAcademicData(isAdmin: true);
    }
    return success;
  }

  Future<bool> adminAddLesson(LessonModel lesson) async {
    return (await adminCreateLesson(lesson)) != null;
  }

  Future<String?> adminCreateLesson(LessonModel lesson) async {
    final id = await _academicService.createLesson(lesson);
    if (id != null) {
      await loadAcademicData(isAdmin: true);
    }
    return id;
  }

  Future<bool> adminUploadLessonFile({
    required String lessonId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final success = await _academicService.uploadLessonFile(
      lessonId: lessonId,
      fileName: fileName,
      bytes: bytes,
    );
    if (success) await loadAcademicData(isAdmin: true);
    return success;
  }

  Future<bool> adminToggleLessonStatus(
    String lessonId,
    PublicationStatus newStatus,
  ) async {
    final success = await _academicService.toggleLessonPublicationStatus(
      lessonId,
      newStatus,
    );
    if (success) {
      await loadAcademicData(isAdmin: true);
    }
    return success;
  }

  Future<bool> adminUpdateCourse(CourseModel course) async {
    final success = await _academicService.updateCourse(course);
    if (success) {
      await loadAcademicData(isAdmin: true);
    }
    return success;
  }

  Future<bool> adminSetCourseActive(String courseId, bool isActive) async {
    final success = await _academicService.setCourseActive(courseId, isActive);
    if (success) {
      await loadAcademicData(isAdmin: true);
    }
    return success;
  }

  Future<bool> adminDeleteCourse(String courseId) async {
    final success = await _academicService.deleteCourse(courseId);
    if (success) {
      await loadAcademicData(isAdmin: true);
    }
    return success;
  }

  Future<bool> adminReorderCoursesInLevel(
    String academicLevelId,
    List<CourseModel> orderedCourses,
  ) async {
    final success = await _academicService.reorderCoursesInLevel(
      academicLevelId,
      orderedCourses,
    );
    if (success) {
      await loadAcademicData(isAdmin: true);
    }
    return success;
  }

  Future<bool> adminMoveCourseToLevel({
    required String courseId,
    required String targetLevelId,
  }) async {
    final success = await _academicService.moveCourseToLevel(
      courseId: courseId,
      targetLevelId: targetLevelId,
    );
    if (success) {
      await loadAcademicData(isAdmin: true);
    }
    return success;
  }

  Future<bool> adminUpdateLesson(LessonModel lesson) async {
    final success = await _academicService.updateLesson(lesson);
    if (success) {
      await loadAcademicData(isAdmin: true);
    }
    return success;
  }

  Future<bool> adminDeleteLesson(String lessonId) async {
    final success = await _academicService.deleteLesson(lessonId);
    if (success) {
      await loadAcademicData(isAdmin: true);
    }
    return success;
  }

  Future<bool> adminRemoveLessonMedia(
    String lessonId,
    String? storagePath,
  ) async {
    final success = await _academicService.removeLessonMedia(
      lessonId,
      storagePath,
    );
    if (success) {
      await loadAcademicData(isAdmin: true);
    }
    return success;
  }

  Future<bool> adminReorderLessonsInCourse({
    required String courseId,
    required int monthNumber,
    required List<LessonModel> orderedLessons,
  }) async {
    final success = await _academicService.reorderLessonsInCourse(
      courseId: courseId,
      monthNumber: monthNumber,
      orderedLessons: orderedLessons,
    );
    if (success) {
      await loadAcademicData(isAdmin: true);
    }
    return success;
  }

  Future<bool> adminBulkUpdateLessonStatus(
    List<String> lessonIds,
    PublicationStatus newStatus,
  ) async {
    final success = await _academicService.bulkUpdateLessonStatus(
      lessonIds,
      newStatus,
    );
    if (success) {
      await loadAcademicData(isAdmin: true);
    }
    return success;
  }
}
