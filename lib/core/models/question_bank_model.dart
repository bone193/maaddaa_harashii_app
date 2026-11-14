import 'exam_model.dart';

class QuestionBankItemModel {
  final String id;
  final String courseId;
  final String courseTitle;
  final String academicLevelId;
  final String subjectTopic;
  final String chapterOrLesson;
  final String questionText;
  final String? questionArabic;
  final QuestionType questionType;
  final DifficultyLevel difficulty;
  final int marks;
  final List<String> options;
  final int? correctOptionIndex;
  final bool? correctBooleanAnswer;
  final String? correctTextAnswer;
  final String explanation;
  final String language;
  final ExamStatus publicationStatus;
  final String createdBy;
  final DateTime createdAt;

  const QuestionBankItemModel({
    required this.id,
    required this.courseId,
    required this.courseTitle,
    this.academicLevelId = 'al_01',
    required this.subjectTopic,
    required this.chapterOrLesson,
    required this.questionText,
    this.questionArabic,
    this.questionType = QuestionType.multipleChoice,
    this.difficulty = DifficultyLevel.medium,
    this.marks = 1,
    this.options = const [],
    this.correctOptionIndex,
    this.correctBooleanAnswer,
    this.correctTextAnswer,
    required this.explanation,
    this.language = 'om',
    this.publicationStatus = ExamStatus.published,
    this.createdBy = 'teacher_01',
    required this.createdAt,
  });

  ExamQuestionModel toExamQuestion({int displayOrder = 0}) {
    return ExamQuestionModel(
      id: id,
      courseId: courseId,
      chapterOrLesson: chapterOrLesson,
      questionText: questionText,
      questionArabic: questionArabic,
      questionType: questionType,
      difficulty: difficulty,
      marks: marks,
      options: options,
      correctOptionIndex: correctOptionIndex,
      correctBooleanAnswer: correctBooleanAnswer,
      correctTextAnswer: correctTextAnswer,
      explanation: explanation,
      displayOrder: displayOrder,
      isPublished: publicationStatus == ExamStatus.published,
    );
  }

  QuestionBankItemModel copyWith({
    String? id,
    String? courseId,
    String? courseTitle,
    String? academicLevelId,
    String? subjectTopic,
    String? chapterOrLesson,
    String? questionText,
    String? questionArabic,
    QuestionType? questionType,
    DifficultyLevel? difficulty,
    int? marks,
    List<String>? options,
    int? correctOptionIndex,
    bool? correctBooleanAnswer,
    String? correctTextAnswer,
    String? explanation,
    String? language,
    ExamStatus? publicationStatus,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return QuestionBankItemModel(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      courseTitle: courseTitle ?? this.courseTitle,
      academicLevelId: academicLevelId ?? this.academicLevelId,
      subjectTopic: subjectTopic ?? this.subjectTopic,
      chapterOrLesson: chapterOrLesson ?? this.chapterOrLesson,
      questionText: questionText ?? this.questionText,
      questionArabic: questionArabic ?? this.questionArabic,
      questionType: questionType ?? this.questionType,
      difficulty: difficulty ?? this.difficulty,
      marks: marks ?? this.marks,
      options: options ?? this.options,
      correctOptionIndex: correctOptionIndex ?? this.correctOptionIndex,
      correctBooleanAnswer: correctBooleanAnswer ?? this.correctBooleanAnswer,
      correctTextAnswer: correctTextAnswer ?? this.correctTextAnswer,
      explanation: explanation ?? this.explanation,
      language: language ?? this.language,
      publicationStatus: publicationStatus ?? this.publicationStatus,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory QuestionBankItemModel.fromJson(Map<String, dynamic> json) {
    return QuestionBankItemModel(
      id: json['id'] as String? ?? '',
      courseId: json['course_id'] as String? ?? '',
      courseTitle: json['course_title'] as String? ?? '',
      academicLevelId: json['academic_level_id'] as String? ?? 'al_01',
      subjectTopic: json['subject_topic'] as String? ?? '',
      chapterOrLesson: json['chapter_or_lesson'] as String? ?? '',
      questionText: json['question_text'] as String? ?? '',
      questionArabic: json['question_arabic'] as String?,
      questionType: QuestionType.values.firstWhere(
        (e) => e.name == json['question_type'],
        orElse: () => QuestionType.multipleChoice,
      ),
      difficulty: DifficultyLevel.values.firstWhere(
        (e) => e.name == json['difficulty'],
        orElse: () => DifficultyLevel.medium,
      ),
      marks: json['marks'] as int? ?? 1,
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      correctOptionIndex: json['correct_option_index'] as int?,
      correctBooleanAnswer: json['correct_boolean_answer'] as bool?,
      correctTextAnswer: json['correct_text_answer'] as String?,
      explanation: json['explanation'] as String? ?? '',
      language: json['language'] as String? ?? 'om',
      publicationStatus: ExamStatus.values.firstWhere(
        (e) => e.name == json['publication_status'],
        orElse: () => ExamStatus.published,
      ),
      createdBy: json['created_by'] as String? ?? 'teacher_01',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_id': courseId,
      'course_title': courseTitle,
      'academic_level_id': academicLevelId,
      'subject_topic': subjectTopic,
      'chapter_or_lesson': chapterOrLesson,
      'question_text': questionText,
      'question_arabic': questionArabic,
      'question_type': questionType.name,
      'difficulty': difficulty.name,
      'marks': marks,
      'options': options,
      'correct_option_index': correctOptionIndex,
      'correct_boolean_answer': correctBooleanAnswer,
      'correct_text_answer': correctTextAnswer,
      'explanation': explanation,
      'language': language,
      'publication_status': publicationStatus.name,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
