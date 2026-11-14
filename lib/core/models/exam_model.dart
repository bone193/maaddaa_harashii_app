enum ExamType {
  mock,
  officialMonthly,
  courseFinal,
}

enum QuestionType {
  multipleChoice,
  trueFalse,
  shortAnswer,
  essay,
}

enum DifficultyLevel {
  easy,
  medium,
  hard,
}

enum ExamStatus {
  draft,
  published,
  archived,
  closed,
}

enum AttemptStatus {
  inProgress,
  submitted,
  awaitingTeacherGrading,
  graded,
  resultsPublished,
}

class ExamQuestionModel {
  final String id;
  final String? examId;
  final String? courseId;
  final String? chapterOrLesson;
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
  final int displayOrder;
  final bool isPublished;

  const ExamQuestionModel({
    required this.id,
    this.examId,
    this.courseId,
    this.chapterOrLesson,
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
    this.displayOrder = 0,
    this.isPublished = true,
  });

  // Backward compatibility getter
  String get question => questionText;

  bool hasContentForLanguage(String langCode) {
    if (langCode == 'om') return true;
    if (langCode == 'ar') return questionArabic != null && questionArabic!.isNotEmpty;
    return false;
  }

  String getLocalizedText(String langCode) {
    if (langCode == 'ar' && questionArabic != null && questionArabic!.isNotEmpty) {
      return questionArabic!;
    }
    return questionText;
  }

  ExamQuestionModel copyWith({
    String? id,
    String? examId,
    String? courseId,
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
    int displayOrder = 0,
    bool? isPublished,
  }) {
    return ExamQuestionModel(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      courseId: courseId ?? this.courseId,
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
      displayOrder: displayOrder,
      isPublished: isPublished ?? this.isPublished,
    );
  }

  factory ExamQuestionModel.fromJson(Map<String, dynamic> json) {
    return ExamQuestionModel(
      id: json['id'] as String? ?? '',
      examId: json['exam_id'] as String?,
      courseId: json['course_id'] as String?,
      chapterOrLesson: json['chapter_or_lesson'] as String?,
      questionText: (json['question_text'] ?? json['question']) as String? ?? '',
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
      displayOrder: json['display_order'] as int? ?? 0,
      isPublished: json['is_published'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'exam_id': examId,
      'course_id': courseId,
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
      'display_order': displayOrder,
      'is_published': isPublished,
    };
  }
}

class ExamModel {
  final String id;
  final String title;
  final String? courseId;
  final String courseTitle;
  final String? academicLevelId;
  final ExamType type;
  final int durationMinutes;
  final int totalQuestions;
  final int totalMarks;
  final int passingScore; // In percentage, e.g. 70
  final String instructions;
  final DateTime? startDate;
  final DateTime? endDate;
  final ExamStatus status;
  final bool allowRetry;
  final int maxAttempts; // 0 = unlimited
  final List<ExamQuestionModel> questions;

  const ExamModel({
    required this.id,
    required this.title,
    this.courseId,
    required this.courseTitle,
    this.academicLevelId,
    this.type = ExamType.mock,
    required this.durationMinutes,
    required this.totalQuestions,
    this.totalMarks = 10,
    required this.passingScore,
    this.instructions = '',
    this.startDate,
    this.endDate,
    this.status = ExamStatus.published,
    this.allowRetry = true,
    this.maxAttempts = 0,
    this.questions = const [],
  });

  bool get isMock => type == ExamType.mock;
  bool get isOfficial => type == ExamType.officialMonthly || type == ExamType.courseFinal;

  ExamModel copyWith({
    String? id,
    String? title,
    String? courseId,
    String? courseTitle,
    String? academicLevelId,
    ExamType? type,
    int? durationMinutes,
    int? totalQuestions,
    int? totalMarks,
    int? passingScore,
    String? instructions,
    DateTime? startDate,
    DateTime? endDate,
    ExamStatus? status,
    bool? allowRetry,
    int? maxAttempts,
    List<ExamQuestionModel>? questions,
  }) {
    return ExamModel(
      id: id ?? this.id,
      title: title ?? this.title,
      courseId: courseId ?? this.courseId,
      courseTitle: courseTitle ?? this.courseTitle,
      academicLevelId: academicLevelId ?? this.academicLevelId,
      type: type ?? this.type,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      totalMarks: totalMarks ?? this.totalMarks,
      passingScore: passingScore ?? this.passingScore,
      instructions: instructions ?? this.instructions,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      allowRetry: allowRetry ?? this.allowRetry,
      maxAttempts: maxAttempts ?? this.maxAttempts,
      questions: questions ?? this.questions,
    );
  }

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    return ExamModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      courseId: json['course_id'] as String?,
      courseTitle: json['course_title'] as String? ?? '',
      academicLevelId: json['academic_level_id'] as String?,
      type: ExamType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ExamType.mock,
      ),
      durationMinutes: json['duration_minutes'] as int? ?? 15,
      totalQuestions: json['total_questions'] as int? ?? 10,
      totalMarks: json['total_marks'] as int? ?? 10,
      passingScore: json['passing_score'] as int? ?? 70,
      instructions: json['instructions'] as String? ?? '',
      startDate: json['start_date'] != null
          ? DateTime.tryParse(json['start_date'] as String)
          : null,
      endDate: json['end_date'] != null
          ? DateTime.tryParse(json['end_date'] as String)
          : null,
      status: ExamStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ExamStatus.published,
      ),
      allowRetry: json['allow_retry'] as bool? ?? true,
      maxAttempts: json['max_attempts'] as int? ?? 0,
      questions: (json['questions'] as List<dynamic>?)
              ?.map((e) => ExamQuestionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'course_id': courseId,
      'course_title': courseTitle,
      'academic_level_id': academicLevelId,
      'type': type.name,
      'duration_minutes': durationMinutes,
      'total_questions': totalQuestions,
      'total_marks': totalMarks,
      'passing_score': passingScore,
      'instructions': instructions,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'status': status.name,
      'allow_retry': allowRetry,
      'max_attempts': maxAttempts,
      'questions': questions.map((q) => q.toJson()).toList(),
    };
  }
}

class StudentAnswerModel {
  final String questionId;
  final int? selectedOptionIndex;
  final bool? booleanAnswer;
  final String? textAnswer;
  final bool isCorrect;
  final int marksAwarded;
  final String? teacherComment;
  final bool flaggedForReview;

  const StudentAnswerModel({
    required this.questionId,
    this.selectedOptionIndex,
    this.booleanAnswer,
    this.textAnswer,
    this.isCorrect = false,
    this.marksAwarded = 0,
    this.teacherComment,
    this.flaggedForReview = false,
  });

  bool get isAnswered =>
      selectedOptionIndex != null ||
      booleanAnswer != null ||
      (textAnswer != null && textAnswer!.trim().isNotEmpty);

  StudentAnswerModel copyWith({
    String? questionId,
    int? selectedOptionIndex,
    bool? booleanAnswer,
    String? textAnswer,
    bool? isCorrect,
    int? marksAwarded,
    String? teacherComment,
    bool? flaggedForReview,
  }) {
    return StudentAnswerModel(
      questionId: questionId ?? this.questionId,
      selectedOptionIndex: selectedOptionIndex ?? this.selectedOptionIndex,
      booleanAnswer: booleanAnswer ?? this.booleanAnswer,
      textAnswer: textAnswer ?? this.textAnswer,
      isCorrect: isCorrect ?? this.isCorrect,
      marksAwarded: marksAwarded ?? this.marksAwarded,
      teacherComment: teacherComment ?? this.teacherComment,
      flaggedForReview: flaggedForReview ?? this.flaggedForReview,
    );
  }

  factory StudentAnswerModel.fromJson(Map<String, dynamic> json) {
    return StudentAnswerModel(
      questionId: json['question_id'] as String? ?? '',
      selectedOptionIndex: json['selected_option_index'] as int?,
      booleanAnswer: json['boolean_answer'] as bool?,
      textAnswer: json['text_answer'] as String?,
      isCorrect: json['is_correct'] as bool? ?? false,
      marksAwarded: json['marks_awarded'] as int? ?? 0,
      teacherComment: json['teacher_comment'] as String?,
      flaggedForReview: json['flagged_for_review'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question_id': questionId,
      'selected_option_index': selectedOptionIndex,
      'boolean_answer': booleanAnswer,
      'text_answer': textAnswer,
      'is_correct': isCorrect,
      'marks_awarded': marksAwarded,
      'teacher_comment': teacherComment,
      'flagged_for_review': flaggedForReview,
    };
  }
}

class ExamAttemptModel {
  final String id;
  final String examId;
  final String examTitle;
  final String courseTitle;
  final String studentId;
  final String studentName;
  final ExamType examType;
  final int attemptNumber;
  final DateTime startedAt;
  final DateTime? submittedAt;
  final Map<String, StudentAnswerModel> answers;
  final int score;
  final int totalPossible;
  final bool isPassed;
  final int correctCount;
  final int incorrectCount;
  final int unansweredCount;
  final AttemptStatus status;
  final String? teacherFeedback;
  final String? gradedBy;
  final DateTime? gradedAt;
  final List<String> learningRecommendations;
  final int rank;

  const ExamAttemptModel({
    required this.id,
    required this.examId,
    required this.examTitle,
    required this.courseTitle,
    required this.studentId,
    required this.studentName,
    this.examType = ExamType.mock,
    this.attemptNumber = 1,
    required this.startedAt,
    this.submittedAt,
    this.answers = const {},
    required this.score,
    required this.totalPossible,
    required this.isPassed,
    this.correctCount = 0,
    this.incorrectCount = 0,
    this.unansweredCount = 0,
    this.status = AttemptStatus.submitted,
    this.teacherFeedback,
    this.gradedBy,
    this.gradedAt,
    this.learningRecommendations = const [],
    this.rank = 1,
  });

  double get percentage =>
      totalPossible > 0 ? (score / totalPossible) * 100 : 0.0;

  String get performanceLabel {
    final pct = percentage;
    if (pct >= 90) return 'Baay\'ee Ol\'aanaa (Excellent)';
    if (pct >= 75) return 'Gaarii (Very Good)';
    if (pct >= 50) return 'Giddu-galeessa (Pass)';
    return 'Irra Deebi\'uu Qaba (Needs Practice)';
  }

  ExamAttemptModel copyWith({
    String? id,
    String? examId,
    String? examTitle,
    String? courseTitle,
    String? studentId,
    String? studentName,
    ExamType? examType,
    int? attemptNumber,
    DateTime? startedAt,
    DateTime? submittedAt,
    Map<String, StudentAnswerModel>? answers,
    int? score,
    int? totalPossible,
    bool? isPassed,
    int? correctCount,
    int? incorrectCount,
    int? unansweredCount,
    AttemptStatus? status,
    String? teacherFeedback,
    String? gradedBy,
    DateTime? gradedAt,
    List<String>? learningRecommendations,
    int? rank,
  }) {
    return ExamAttemptModel(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      examTitle: examTitle ?? this.examTitle,
      courseTitle: courseTitle ?? this.courseTitle,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      examType: examType ?? this.examType,
      attemptNumber: attemptNumber ?? this.attemptNumber,
      startedAt: startedAt ?? this.startedAt,
      submittedAt: submittedAt ?? this.submittedAt,
      answers: answers ?? this.answers,
      score: score ?? this.score,
      totalPossible: totalPossible ?? this.totalPossible,
      isPassed: isPassed ?? this.isPassed,
      correctCount: correctCount ?? this.correctCount,
      incorrectCount: incorrectCount ?? this.incorrectCount,
      unansweredCount: unansweredCount ?? this.unansweredCount,
      status: status ?? this.status,
      teacherFeedback: teacherFeedback ?? this.teacherFeedback,
      gradedBy: gradedBy ?? this.gradedBy,
      gradedAt: gradedAt ?? this.gradedAt,
      learningRecommendations:
          learningRecommendations ?? this.learningRecommendations,
      rank: rank ?? this.rank,
    );
  }

  factory ExamAttemptModel.fromJson(Map<String, dynamic> json) {
    final rawAnswers = json['answers'] as Map<String, dynamic>? ?? {};
    final parsedAnswers = <String, StudentAnswerModel>{};
    rawAnswers.forEach((key, val) {
      if (val is Map<String, dynamic>) {
        parsedAnswers[key] = StudentAnswerModel.fromJson(val);
      }
    });

    return ExamAttemptModel(
      id: json['id'] as String? ?? '',
      examId: json['exam_id'] as String? ?? '',
      examTitle: json['exam_title'] as String? ?? '',
      courseTitle: json['course_title'] as String? ?? '',
      studentId: json['student_id'] as String? ?? '',
      studentName: json['student_name'] as String? ?? 'Barataa',
      examType: ExamType.values.firstWhere(
        (e) => e.name == json['exam_type'],
        orElse: () => ExamType.mock,
      ),
      attemptNumber: json['attempt_number'] as int? ?? 1,
      startedAt: DateTime.tryParse(json['started_at'] as String? ?? '') ??
          DateTime.now(),
      submittedAt: json['submitted_at'] != null
          ? DateTime.tryParse(json['submitted_at'] as String)
          : null,
      answers: parsedAnswers,
      score: json['score'] as int? ?? 0,
      totalPossible: json['total_possible'] as int? ?? 10,
      isPassed: json['is_passed'] as bool? ?? false,
      correctCount: json['correct_count'] as int? ?? 0,
      incorrectCount: json['incorrect_count'] as int? ?? 0,
      unansweredCount: json['unanswered_count'] as int? ?? 0,
      status: AttemptStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => AttemptStatus.submitted,
      ),
      teacherFeedback: json['teacher_feedback'] as String?,
      gradedBy: json['graded_by'] as String?,
      gradedAt: json['graded_at'] != null
          ? DateTime.tryParse(json['graded_at'] as String)
          : null,
      learningRecommendations: (json['learning_recommendations'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      rank: json['rank'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    final serializedAnswers = <String, dynamic>{};
    answers.forEach((k, v) => serializedAnswers[k] = v.toJson());

    return {
      'id': id,
      'exam_id': examId,
      'exam_title': examTitle,
      'course_title': courseTitle,
      'student_id': studentId,
      'student_name': studentName,
      'exam_type': examType.name,
      'attempt_number': attemptNumber,
      'started_at': startedAt.toIso8601String(),
      'submitted_at': submittedAt?.toIso8601String(),
      'answers': serializedAnswers,
      'score': score,
      'total_possible': totalPossible,
      'is_passed': isPassed,
      'correct_count': correctCount,
      'incorrect_count': incorrectCount,
      'unanswered_count': unansweredCount,
      'status': status.name,
      'teacher_feedback': teacherFeedback,
      'graded_by': gradedBy,
      'graded_at': gradedAt?.toIso8601String(),
      'learning_recommendations': learningRecommendations,
      'rank': rank,
    };
  }
}

// Backwards compatibility alias for existing code
typedef ExamResultModel = ExamAttemptModel;
