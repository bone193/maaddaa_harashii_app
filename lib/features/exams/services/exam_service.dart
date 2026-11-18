import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/exam_model.dart';
import '../../../core/models/notification_model.dart';
import '../../../core/models/question_bank_model.dart';
import '../../notifications/services/notifications_service.dart';
import 'mock_exam_initial_data.dart';

class ExamService {
  final NotificationsService _notificationsService = NotificationsService();
  SupabaseClient? get _client => SupabaseConfig.client;

  // In-memory repositories for offline and seamless instant performance
  final List<ExamModel> _exams = [
    MockExamInitialData.initialMockExam,
    MockExamInitialData.initialOfficialExam,
  ];

  final List<ExamAttemptModel> _attempts = [];
  final List<QuestionBankItemModel> _questionBank =
      MockExamInitialData.generateInitialQuestionBank();

  ExamService() {
    if (!SupabaseConfig.demoDataEnabled) return;

    // Seed initial demo student attempts only for explicit local fixtures.
    _attempts.add(
      ExamAttemptModel(
        id: 'attempt_seed_01',
        examId: 'mock_exam_01',
        examTitle: 'Qormaata Yaalii: Usuul Sadan (Mock Exam 1)',
        courseTitle: 'Aqiidaa: Usuul Al-Thalaatha (Usuul Sadan)',
        studentId: 'demo-student-id',
        studentName: 'Ahmad Tuula',
        examType: ExamType.mock,
        attemptNumber: 1,
        startedAt: DateTime.now().subtract(const Duration(days: 3, hours: 2)),
        submittedAt: DateTime.now().subtract(
          const Duration(days: 3, hours: 1, minutes: 48),
        ),
        score: 8,
        totalPossible: 10,
        isPassed: true,
        correctCount: 8,
        incorrectCount: 2,
        unansweredCount: 0,
        status: AttemptStatus.graded,
        learningRecommendations: const [
          'Qabxii 2: Tawhiid Ar-Rubuubiyyah irra deebi\'ii dubbisi.',
          'Darsii 3: Sagalee Tawhiidaa fi hiikkaa isaa qoradhu.',
        ],
        rank: 2,
      ),
    );

    _attempts.add(
      ExamAttemptModel(
        id: 'attempt_seed_official_01',
        examId: 'official_exam_01',
        examTitle: 'Qormaata Ji\'a 1ffaa: Usuul As-Salaasah (Official Monthly)',
        courseTitle: 'Aqiidaa: Usuul Al-Thalaatha (Usuul Sadan)',
        studentId: 'demo-student-id',
        studentName: 'Ahmad Tuula',
        examType: ExamType.officialMonthly,
        attemptNumber: 1,
        startedAt: DateTime.now().subtract(const Duration(days: 1)),
        submittedAt: DateTime.now().subtract(
          const Duration(days: 1, minutes: 25),
        ),
        score: 42,
        totalPossible: 50,
        isPassed: true,
        correctCount: 7,
        incorrectCount: 0,
        unansweredCount: 0,
        status: AttemptStatus.resultsPublished,
        teacherFeedback: 'Masha Allah, hubannoo gaarii qabda. Qabxii barreeffamaa irratti yaada qulqulluu kenniteetta. Itti fufi!',
        gradedBy: 'teacher_dawid',
        gradedAt: DateTime.now().subtract(const Duration(hours: 12)),
        rank: 1,
      ),
    );
  }

  // ==============================================================
  // EXAM DISCOVERY & ACCESS
  // ==============================================================

  Future<List<ExamModel>> getExams({ExamType? type}) async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        var query = client
            .from('exams')
            .select('*, questions:exam_questions(*)');
        if (type != null) {
          query = query.eq('type', type.name);
        }
        final res = await query.order('created_at', ascending: false);
        if (res.isNotEmpty) {
          return res.map((e) => ExamModel.fromJson(e)).toList();
        }
        return const [];
      } catch (e) {
        debugPrint('⚠️ [ExamService] Supabase getExams error: $e');
        return const [];
      }
    }

    if (!SupabaseConfig.demoDataEnabled) return const [];
    if (type == null) return List.unmodifiable(_exams);
    return _exams.where((e) => e.type == type).toList();
  }

  Future<ExamModel?> getExamById(String id) async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        final res = await client
            .from('exams')
            .select('*, questions:exam_questions(*)')
            .eq('id', id)
            .maybeSingle();
        if (res != null) {
          return ExamModel.fromJson(res);
        }
      } catch (e) {
        debugPrint('⚠️ [ExamService] Supabase getExamById error: $e');
        return null;
      }
      return null;
    }

    if (!SupabaseConfig.demoDataEnabled) return null;

    try {
      return _exams.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  // ==============================================================
  // MOCK EXAM SUBMISSION & IMMEDIATE GRADING
  // ==============================================================

  Future<ExamAttemptModel> submitMockExam({
    required ExamModel exam,
    required String studentId,
    required String studentName,
    required Map<String, StudentAnswerModel> answers,
    required DateTime startedAt,
  }) async {
    if (!SupabaseConfig.demoDataEnabled && !SupabaseConfig.isConfigured) {
      throw StateError('Mock exam submission requires an available backend.');
    }

    final submittedAt = DateTime.now();

    int correctCount = 0;
    int incorrectCount = 0;
    int unansweredCount = 0;
    int marksObtained = 0;
    final learningRecommendations = <String>[];
    final gradedAnswers = <String, StudentAnswerModel>{};

    for (final question in exam.questions) {
      final ans = answers[question.id];

      if (ans == null || !ans.isAnswered) {
        unansweredCount++;
        gradedAnswers[question.id] = StudentAnswerModel(
          questionId: question.id,
          isCorrect: false,
          marksAwarded: 0,
        );
        if (question.chapterOrLesson != null &&
            !learningRecommendations.contains(
              'Qoradhu: ${question.chapterOrLesson}',
            )) {
          learningRecommendations.add('Qoradhu: ${question.chapterOrLesson}');
        }
        continue;
      }

      bool isCorrect = false;

      if (question.questionType == QuestionType.multipleChoice) {
        if (ans.selectedOptionIndex != null &&
            ans.selectedOptionIndex == question.correctOptionIndex) {
          isCorrect = true;
        }
      } else if (question.questionType == QuestionType.trueFalse) {
        if (ans.booleanAnswer != null &&
            ans.booleanAnswer == question.correctBooleanAnswer) {
          isCorrect = true;
        } else if (ans.selectedOptionIndex != null &&
            ans.selectedOptionIndex == question.correctOptionIndex) {
          isCorrect = true;
        }
      }

      final awarded = isCorrect ? question.marks : 0;
      marksObtained += awarded;

      if (isCorrect) {
        correctCount++;
      } else {
        incorrectCount++;
        if (question.chapterOrLesson != null) {
          final rec = 'Irra deebi\'i: ${question.chapterOrLesson}';
          if (!learningRecommendations.contains(rec)) {
            learningRecommendations.add(rec);
          }
        }
      }

      gradedAnswers[question.id] = ans.copyWith(
        isCorrect: isCorrect,
        marksAwarded: awarded,
      );
    }

    final totalPossible = exam.totalMarks > 0
        ? exam.totalMarks
        : exam.questions.fold<int>(0, (s, q) => s + q.marks);

    final percentage = totalPossible > 0
        ? (marksObtained / totalPossible) * 100
        : 0.0;
    final isPassed = percentage >= exam.passingScore;

    // Determine attempt number for this student & exam
    final pastAttempts = _attempts
        .where((a) => a.studentId == studentId && a.examId == exam.id)
        .length;
    final nextAttemptNumber = pastAttempts + 1;

    final attempt = ExamAttemptModel(
      id: 'mock_att_${DateTime.now().millisecondsSinceEpoch}',
      examId: exam.id,
      examTitle: exam.title,
      courseTitle: exam.courseTitle,
      studentId: studentId,
      studentName: studentName,
      examType: ExamType.mock,
      attemptNumber: nextAttemptNumber,
      startedAt: startedAt,
      submittedAt: submittedAt,
      answers: gradedAnswers,
      score: marksObtained,
      totalPossible: totalPossible,
      isPassed: isPassed,
      correctCount: correctCount,
      incorrectCount: incorrectCount,
      unansweredCount: unansweredCount,
      status: AttemptStatus.graded,
      learningRecommendations: learningRecommendations,
      rank: 1,
    );

    // Persist to Supabase if configured. Cloud failures must not be reported as
    // a successful locally-created attempt.
    final client = _client;
    if (SupabaseConfig.isConfigured) {
      if (client == null) {
        throw StateError('Mock exam backend is unavailable.');
      }
      try {
        await client.from('exam_attempts').insert(attempt.toJson());
      } catch (e) {
        throw StateError('Mock exam could not be saved to the backend.');
      }
    } else {
      _attempts.insert(0, attempt);
    }

    // In-app notification confirming completion
    try {
      await _notificationsService.createNotification(
        recipientUserId: studentId,
        title: 'Bu\'aa Qormaata Yaalii: ${exam.title}',
        message:
            'Qabxii: $marksObtained/$totalPossible (${percentage.toInt()}%) — ${attempt.performanceLabel}. Ibsa bal\'aa ilaaluu ni dandeessu.',
        category: NotificationCategory.examMeeting,
      );
    } catch (_) {}

    return attempt;
  }

  // ==============================================================
  // OFFICIAL EXAM SUBMISSION (HYBRID GRADING)
  // ==============================================================

  Future<ExamAttemptModel> submitOfficialExam({
    required ExamModel exam,
    required String studentId,
    required String studentName,
    required Map<String, StudentAnswerModel> answers,
    required DateTime startedAt,
  }) async {
    if (!SupabaseConfig.demoDataEnabled && !SupabaseConfig.isConfigured) {
      throw StateError(
        'Official exam submission requires an available backend.',
      );
    }

    final submittedAt = DateTime.now();

    int correctCount = 0;
    int incorrectCount = 0;
    int unansweredCount = 0;
    int autoMarksObtained = 0;
    bool hasWrittenQuestions = false;
    final gradedAnswers = <String, StudentAnswerModel>{};

    for (final question in exam.questions) {
      final ans = answers[question.id];

      if (ans == null || !ans.isAnswered) {
        unansweredCount++;
        gradedAnswers[question.id] = StudentAnswerModel(
          questionId: question.id,
          isCorrect: false,
          marksAwarded: 0,
        );
        continue;
      }

      if (question.questionType == QuestionType.multipleChoice ||
          question.questionType == QuestionType.trueFalse) {
        bool isCorrect = false;
        if (question.questionType == QuestionType.multipleChoice &&
            ans.selectedOptionIndex == question.correctOptionIndex) {
          isCorrect = true;
        } else if (question.questionType == QuestionType.trueFalse &&
            ans.booleanAnswer == question.correctBooleanAnswer) {
          isCorrect = true;
        }

        final awarded = isCorrect ? question.marks : 0;
        autoMarksObtained += awarded;
        if (isCorrect) {
          correctCount++;
        } else {
          incorrectCount++;
        }

        gradedAnswers[question.id] = ans.copyWith(
          isCorrect: isCorrect,
          marksAwarded: awarded,
        );
      } else {
        // Short Answer or Essay: requires teacher review
        hasWrittenQuestions = true;
        gradedAnswers[question.id] = ans.copyWith(
          isCorrect: false,
          marksAwarded: 0, // Awaiting teacher evaluation
        );
      }
    }

    final totalPossible = exam.totalMarks;
    final initialStatus = hasWrittenQuestions
        ? AttemptStatus.awaitingTeacherGrading
        : AttemptStatus.graded;

    final attempt = ExamAttemptModel(
      id: 'off_att_${DateTime.now().millisecondsSinceEpoch}',
      examId: exam.id,
      examTitle: exam.title,
      courseTitle: exam.courseTitle,
      studentId: studentId,
      studentName: studentName,
      examType: ExamType.officialMonthly,
      attemptNumber: 1,
      startedAt: startedAt,
      submittedAt: submittedAt,
      answers: gradedAnswers,
      score: autoMarksObtained,
      totalPossible: totalPossible,
      isPassed: autoMarksObtained >= exam.passingScore,
      correctCount: correctCount,
      incorrectCount: incorrectCount,
      unansweredCount: unansweredCount,
      status: initialStatus,
      learningRecommendations: const [
        'Qabxiin barreeffamaa barsiisaan ilaabamaa jira.',
      ],
    );

    final client = _client;
    if (SupabaseConfig.isConfigured) {
      if (client == null) {
        throw StateError('Official exam backend is unavailable.');
      }
      try {
        await client.from('exam_attempts').insert(attempt.toJson());
      } catch (e) {
        throw StateError('Official exam could not be saved to the backend.');
      }
    } else {
      _attempts.insert(0, attempt);
    }

    try {
      await _notificationsService.createNotification(
        recipientUserId: studentId,
        title: 'Qormaanni Idilee Milkaa\'inaan Ergamerra',
        message: hasWrittenQuestions
            ? 'Qormaanni keessan ergamerra. Barsiisaan gaaffilee barreeffamaa erga madaalee booda bu\'aan xumuraa ni maxxanfama.'
            : 'Qabxiin qormaata keessanii: $autoMarksObtained/$totalPossible.',
        category: NotificationCategory.examMeeting,
      );
    } catch (_) {}

    return attempt;
  }

  // ==============================================================
  // STUDENT ATTEMPTS & HISTORY
  // ==============================================================

  Future<List<ExamAttemptModel>> getStudentAttempts(
    String studentId, {
    String? examId,
    ExamType? examType,
  }) async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        var query = client
            .from('exam_attempts')
            .select()
            .eq('student_id', studentId);
        if (examId != null) query = query.eq('exam_id', examId);
        if (examType != null) query = query.eq('exam_type', examType.name);
        final res = await query.order('started_at', ascending: false);
        if (res.isNotEmpty) {
          return res.map((e) => ExamAttemptModel.fromJson(e)).toList();
        }
      } catch (e) {
        debugPrint('⚠️ [ExamService] Supabase getStudentAttempts error: $e');
        return const [];
      }
      return const [];
    }

    if (!SupabaseConfig.demoDataEnabled) return const [];

    return _attempts.where((a) {
      if (a.studentId != studentId) return false;
      if (examId != null && a.examId != examId) return false;
      if (examType != null && a.examType != examType) return false;
      return true;
    }).toList();
  }

  // ==============================================================
  // QUESTION BANK (TEACHER & ADMIN)
  // ==============================================================

  Future<List<QuestionBankItemModel>> getQuestionBank({
    String? courseId,
    QuestionType? type,
    DifficultyLevel? difficulty,
    String? query,
  }) async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        var q = client.from('question_bank').select();
        if (courseId != null) q = q.eq('course_id', courseId);
        if (type != null) q = q.eq('question_type', type.name);
        if (difficulty != null) q = q.eq('difficulty', difficulty.name);
        final res = await q.order('created_at', ascending: false);
        if (res.isNotEmpty) {
          return res.map((e) => QuestionBankItemModel.fromJson(e)).toList();
        }
      } catch (e) {
        debugPrint('⚠️ [ExamService] Supabase getQuestionBank error: $e');
        return const [];
      }
      return const [];
    }

    if (!SupabaseConfig.demoDataEnabled) return const [];

    return _questionBank.where((q) {
      if (courseId != null && q.courseId != courseId) return false;
      if (type != null && q.questionType != type) return false;
      if (difficulty != null && q.difficulty != difficulty) return false;
      if (query != null && query.trim().isNotEmpty) {
        final qLower = query.toLowerCase();
        final match =
            q.questionText.toLowerCase().contains(qLower) ||
            q.subjectTopic.toLowerCase().contains(qLower);
        if (!match) return false;
      }
      return true;
    }).toList();
  }

  Future<bool> addQuestionToBank(QuestionBankItemModel question) async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        await client.from('question_bank').insert(question.toJson());
        return true;
      } catch (e) {
        debugPrint('⚠️ [ExamService] Supabase addQuestionToBank error: $e');
        return false;
      }
    }
    if (!SupabaseConfig.demoDataEnabled) return false;
    _questionBank.insert(0, question);
    return true;
  }

  Future<bool> updateQuestionInBank(QuestionBankItemModel question) async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        await client
            .from('question_bank')
            .update(question.toJson())
            .eq('id', question.id);
        return true;
      } catch (e) {
        debugPrint('⚠️ [ExamService] Supabase updateQuestionInBank error: $e');
        return false;
      }
    }
    if (!SupabaseConfig.demoDataEnabled) return false;
    final idx = _questionBank.indexWhere((q) => q.id == question.id);
    if (idx != -1) _questionBank[idx] = question;
    return true;
  }

  Future<bool> deleteQuestionFromBank(String questionId) async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        await client.from('question_bank').delete().eq('id', questionId);
        return true;
      } catch (e) {
        debugPrint(
          '⚠️ [ExamService] Supabase deleteQuestionFromBank error: $e',
        );
        return false;
      }
    }
    if (!SupabaseConfig.demoDataEnabled) return false;
    _questionBank.removeWhere((q) => q.id == questionId);
    return true;
  }

  // ==============================================================
  // TEACHER GRADING QUEUE
  // ==============================================================

  Future<List<ExamAttemptModel>> getPendingGradingAttempts({
    String? courseId,
  }) async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        final res = await client
            .from('exam_attempts')
            .select()
            .eq('status', AttemptStatus.awaitingTeacherGrading.name)
            .order('submitted_at', ascending: true);
        if (res.isNotEmpty) {
          return res.map((e) => ExamAttemptModel.fromJson(e)).toList();
        }
        return const [];
      } catch (e) {
        debugPrint(
          '⚠️ [ExamService] Supabase getPendingGradingAttempts error: $e',
        );
        return const [];
      }
    }

    if (!SupabaseConfig.demoDataEnabled) return const [];

    return _attempts
        .where((a) => a.status == AttemptStatus.awaitingTeacherGrading)
        .toList();
  }

  Future<bool> submitTeacherGrading({
    required String attemptId,
    required Map<String, int> questionMarks,
    required Map<String, String> questionComments,
    String? overallFeedback,
    required String teacherId,
    bool publishImmediately = true,
  }) async {
    if (SupabaseConfig.isConfigured && _client != null) {
      // Cloud attempts are authoritative; do not silently grade a local demo
      // attempt when the remote record is unavailable.
      return false;
    }
    if (!SupabaseConfig.demoDataEnabled) return false;

    final idx = _attempts.indexWhere((a) => a.id == attemptId);
    if (idx == -1) return false;

    final current = _attempts[idx];
    final updatedAnswers = Map<String, StudentAnswerModel>.from(
      current.answers,
    );

    int totalScore = 0;
    updatedAnswers.forEach((qId, ans) {
      if (questionMarks.containsKey(qId)) {
        final marks = questionMarks[qId]!;
        final comment = questionComments[qId];
        updatedAnswers[qId] = ans.copyWith(
          marksAwarded: marks,
          isCorrect: marks > 0,
          teacherComment: comment,
        );
        totalScore += marks;
      } else {
        totalScore += ans.marksAwarded;
      }
    });

    final newStatus = publishImmediately
        ? AttemptStatus.resultsPublished
        : AttemptStatus.graded;

    final updatedAttempt = current.copyWith(
      answers: updatedAnswers,
      score: totalScore,
      isPassed: totalScore >= (current.totalPossible * 0.7).toInt(),
      status: newStatus,
      teacherFeedback: overallFeedback,
      gradedBy: teacherId,
      gradedAt: DateTime.now(),
    );

    _attempts[idx] = updatedAttempt;

    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        await client
            .from('exam_attempts')
            .update(updatedAttempt.toJson())
            .eq('id', attemptId);
      } catch (e) {
        debugPrint('⚠️ [ExamService] Supabase submitTeacherGrading error: $e');
      }
    }

    if (publishImmediately) {
      try {
        await _notificationsService.createNotification(
          recipientUserId: current.studentId,
          title: 'Bu\'aan Qormaata Idilee Maxxanfameera',
          message:
              'Qabxiin qormaata ${current.examTitle}: $totalScore/${current.totalPossible}. Yaada barsiisaa ilaalaa.',
          category: NotificationCategory.examMeeting,
        );
      } catch (_) {}
    }

    return true;
  }
}
