class StudentNoteModel {
  final String id;
  final String studentId;
  final String courseId;
  final int monthNumber;
  final String lessonId;
  final String noteText;
  final DateTime updatedAt;
  final bool isDraft;

  const StudentNoteModel({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.monthNumber,
    required this.lessonId,
    required this.noteText,
    required this.updatedAt,
    this.isDraft = false,
  });

  StudentNoteModel copyWith({
    String? id,
    String? studentId,
    String? courseId,
    int? monthNumber,
    String? lessonId,
    String? noteText,
    DateTime? updatedAt,
    bool? isDraft,
  }) {
    return StudentNoteModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      courseId: courseId ?? this.courseId,
      monthNumber: monthNumber ?? this.monthNumber,
      lessonId: lessonId ?? this.lessonId,
      noteText: noteText ?? this.noteText,
      updatedAt: updatedAt ?? this.updatedAt,
      isDraft: isDraft ?? this.isDraft,
    );
  }

  factory StudentNoteModel.fromJson(Map<String, dynamic> json) {
    return StudentNoteModel(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      courseId: json['course_id']?.toString() ?? '',
      monthNumber: (json['month_number'] as num?)?.toInt() ?? 1,
      lessonId: json['lesson_id']?.toString() ?? '',
      noteText: json['note_text'] as String? ?? '',
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      isDraft: json['is_draft'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'course_id': courseId,
      'month_number': monthNumber,
      'lesson_id': lessonId,
      'note_text': noteText,
      'updated_at': updatedAt.toIso8601String(),
      'is_draft': isDraft,
    };
  }
}
