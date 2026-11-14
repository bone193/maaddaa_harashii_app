class StudentLessonProgressModel {
  final String studentId;
  final String courseId;
  final String lessonId;
  final bool isCompleted;
  final DateTime? completedAt;
  final int lastPositionSeconds;
  final bool isBookmarked;

  const StudentLessonProgressModel({
    required this.studentId,
    required this.courseId,
    required this.lessonId,
    this.isCompleted = false,
    this.completedAt,
    this.lastPositionSeconds = 0,
    this.isBookmarked = false,
  });

  StudentLessonProgressModel copyWith({
    String? studentId,
    String? courseId,
    String? lessonId,
    bool? isCompleted,
    DateTime? completedAt,
    int? lastPositionSeconds,
    bool? isBookmarked,
  }) {
    return StudentLessonProgressModel(
      studentId: studentId ?? this.studentId,
      courseId: courseId ?? this.courseId,
      lessonId: lessonId ?? this.lessonId,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      lastPositionSeconds: lastPositionSeconds ?? this.lastPositionSeconds,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }

  factory StudentLessonProgressModel.fromJson(Map<String, dynamic> json) {
    return StudentLessonProgressModel(
      studentId: json['student_id']?.toString() ?? '',
      courseId: json['course_id']?.toString() ?? '',
      lessonId: json['lesson_id']?.toString() ?? '',
      isCompleted: json['is_completed'] as bool? ?? false,
      completedAt: json['completed_at'] != null
          ? DateTime.tryParse(json['completed_at'] as String)
          : null,
      lastPositionSeconds: (json['last_position_seconds'] as num?)?.toInt() ?? 0,
      isBookmarked: json['is_bookmarked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'course_id': courseId,
      'lesson_id': lessonId,
      'is_completed': isCompleted,
      if (completedAt != null) 'completed_at': completedAt!.toIso8601String(),
      'last_position_seconds': lastPositionSeconds,
      'is_bookmarked': isBookmarked,
    };
  }
}
