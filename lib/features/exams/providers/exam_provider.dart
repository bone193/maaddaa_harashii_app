import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/models/exam_model.dart';
import '../../../core/models/question_bank_model.dart';
import '../services/exam_service.dart';

class ExamProvider with ChangeNotifier {
  final ExamService _examService = ExamService();

  // Lists
  List<ExamModel> _exams = [];
  List<ExamAttemptModel> _attempts = [];
  List<QuestionBankItemModel> _questionBank = [];
  List<ExamAttemptModel> _pendingGrading = [];

  bool _isLoading = false;
  String? _errorMessage;

  // Active Exam Taking Session
  ExamModel? _currentExam;
  String? _currentStudentId;
  String? _currentStudentName;
  int _currentQuestionIndex = 0;
  final Map<String, StudentAnswerModel> _currentAnswers = {};
  DateTime? _sessionStartedAt;
  Timer? _countdownTimer;
  int _secondsRemaining = 0;
  bool _isSubmitting = false;
  ExamAttemptModel? _latestResult;

  // Getters
  List<ExamModel> get exams => _exams;
  List<ExamModel> get mockExams => _exams.where((e) => e.isMock).toList();
  List<ExamModel> get officialExams => _exams.where((e) => e.isOfficial).toList();

  List<ExamAttemptModel> get attempts => _attempts;
  List<ExamAttemptModel> get results => _attempts; // Backward compatibility
  List<QuestionBankItemModel> get questionBank => _questionBank;
  List<ExamAttemptModel> get pendingGrading => _pendingGrading;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ExamModel? get currentExam => _currentExam;
  int get currentQuestionIndex => _currentQuestionIndex;
  Map<String, StudentAnswerModel> get currentAnswers => _currentAnswers;
  int get secondsRemaining => _secondsRemaining;
  bool get isSubmitting => _isSubmitting;
  ExamAttemptModel? get latestResult => _latestResult;

  int get totalQuestionsInSession => _currentExam?.questions.length ?? 0;
  int get answeredCountInSession =>
      _currentAnswers.values.where((a) => a.isAnswered).length;
  int get unansweredCountInSession =>
      totalQuestionsInSession - answeredCountInSession;

  ExamProvider() {
    loadExams();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  // ==============================================================
  // DATA LOADING
  // ==============================================================

  Future<void> loadExams() async {
    _isLoading = true;
    notifyListeners();

    try {
      _exams = await _examService.getExams();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Rakkoo qormaata fiduu: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadStudentAttempts(String studentId) async {
    try {
      _attempts = await _examService.getStudentAttempts(studentId);
      notifyListeners();
    } catch (e) {
      debugPrint('⚠️ [ExamProvider] Error loading attempts: $e');
    }
  }

  // ==============================================================
  // EXAM TAKING WORKFLOW
  // ==============================================================

  void startExam({
    required ExamModel exam,
    required String studentId,
    required String studentName,
  }) {
    _countdownTimer?.cancel();

    _currentExam = exam;
    _currentStudentId = studentId;
    _currentStudentName = studentName;
    _currentQuestionIndex = 0;
    _currentAnswers.clear();

    for (final q in exam.questions) {
      _currentAnswers[q.id] = StudentAnswerModel(questionId: q.id);
    }

    _sessionStartedAt = DateTime.now();
    _secondsRemaining = exam.durationMinutes * 60;
    _isSubmitting = false;
    _latestResult = null;

    // Start countdown timer
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        _secondsRemaining--;
        notifyListeners();
      } else {
        timer.cancel();
        // Time expired! Auto-submit
        submitCurrentExam();
      }
    });

    notifyListeners();
  }

  void selectOption(String questionId, int optionIndex) {
    final existing = _currentAnswers[questionId] ??
        StudentAnswerModel(questionId: questionId);
    _currentAnswers[questionId] = existing.copyWith(
      selectedOptionIndex: optionIndex,
    );
    notifyListeners();
  }

  void selectBoolean(String questionId, bool value) {
    final existing = _currentAnswers[questionId] ??
        StudentAnswerModel(questionId: questionId);
    _currentAnswers[questionId] = existing.copyWith(
      booleanAnswer: value,
      selectedOptionIndex: value ? 0 : 1,
    );
    notifyListeners();
  }

  void setTextAnswer(String questionId, String text) {
    final existing = _currentAnswers[questionId] ??
        StudentAnswerModel(questionId: questionId);
    _currentAnswers[questionId] = existing.copyWith(
      textAnswer: text,
    );
    notifyListeners();
  }

  void toggleFlagQuestion(String questionId) {
    final existing = _currentAnswers[questionId] ??
        StudentAnswerModel(questionId: questionId);
    _currentAnswers[questionId] = existing.copyWith(
      flaggedForReview: !existing.flaggedForReview,
    );
    notifyListeners();
  }

  void goToQuestion(int index) {
    if (_currentExam == null) return;
    if (index >= 0 && index < _currentExam!.questions.length) {
      _currentQuestionIndex = index;
      notifyListeners();
    }
  }

  void nextQuestion() {
    if (_currentExam != null &&
        _currentQuestionIndex < _currentExam!.questions.length - 1) {
      _currentQuestionIndex++;
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
    }
  }

  Future<ExamAttemptModel?> submitCurrentExam() async {
    if (_currentExam == null || _currentStudentId == null) return null;

    _countdownTimer?.cancel();
    _isSubmitting = true;
    notifyListeners();

    try {
      ExamAttemptModel result;
      if (_currentExam!.isMock) {
        result = await _examService.submitMockExam(
          exam: _currentExam!,
          studentId: _currentStudentId!,
          studentName: _currentStudentName ?? 'Barataa',
          answers: _currentAnswers,
          startedAt: _sessionStartedAt ?? DateTime.now(),
        );
      } else {
        result = await _examService.submitOfficialExam(
          exam: _currentExam!,
          studentId: _currentStudentId!,
          studentName: _currentStudentName ?? 'Barataa',
          answers: _currentAnswers,
          startedAt: _sessionStartedAt ?? DateTime.now(),
        );
      }

      _latestResult = result;
      await loadStudentAttempts(_currentStudentId!);
      return result;
    } catch (e) {
      _errorMessage = 'Rakkoo qormaata erguu: $e';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void retryMockExam() {
    if (_currentExam != null && _currentStudentId != null) {
      startExam(
        exam: _currentExam!,
        studentId: _currentStudentId!,
        studentName: _currentStudentName ?? 'Barataa',
      );
    }
  }

  // ==============================================================
  // ANALYTICS GETTERS
  // ==============================================================

  int get totalMockAttempts =>
      _attempts.where((a) => a.examType == ExamType.mock).length;

  double get averageMockScore {
    final mocks = _attempts.where((a) => a.examType == ExamType.mock).toList();
    if (mocks.isEmpty) return 0.0;
    final totalPct = mocks.fold<double>(0.0, (s, a) => s + a.percentage);
    return totalPct / mocks.length;
  }

  int get bestMockScore {
    final mocks = _attempts.where((a) => a.examType == ExamType.mock).toList();
    if (mocks.isEmpty) return 0;
    return mocks.fold<int>(0, (max, a) => a.score > max ? a.score : max);
  }

  ExamAttemptModel? get latestMockAttempt {
    final mocks = _attempts.where((a) => a.examType == ExamType.mock).toList();
    return mocks.isNotEmpty ? mocks.first : null;
  }

  List<ExamAttemptModel> get officialResults =>
      _attempts.where((a) => a.examType != ExamType.mock).toList();

  // ==============================================================
  // TEACHER & ADMIN MANAGEMENT
  // ==============================================================

  Future<void> loadQuestionBank({
    String? courseId,
    QuestionType? type,
    DifficultyLevel? difficulty,
    String? query,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _questionBank = await _examService.getQuestionBank(
        courseId: courseId,
        type: type,
        difficulty: difficulty,
        query: query,
      );
    } catch (e) {
      _errorMessage = 'Rakkoo kuusaa gaaffilee: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addQuestionToBank(QuestionBankItemModel question) async {
    final success = await _examService.addQuestionToBank(question);
    if (success) {
      await loadQuestionBank();
    }
    return success;
  }

  Future<bool> updateQuestionInBank(QuestionBankItemModel question) async {
    final success = await _examService.updateQuestionInBank(question);
    if (success) {
      await loadQuestionBank();
    }
    return success;
  }

  Future<bool> deleteQuestionFromBank(String questionId) async {
    final success = await _examService.deleteQuestionFromBank(questionId);
    if (success) {
      _questionBank.removeWhere((q) => q.id == questionId);
      notifyListeners();
    }
    return success;
  }

  Future<void> loadPendingGrading() async {
    try {
      _pendingGrading = await _examService.getPendingGradingAttempts();
      notifyListeners();
    } catch (e) {
      debugPrint('⚠️ [ExamProvider] Error loading pending grading: $e');
    }
  }

  Future<bool> submitTeacherGrading({
    required String attemptId,
    required Map<String, int> questionMarks,
    required Map<String, String> questionComments,
    String? overallFeedback,
    required String teacherId,
    bool publishImmediately = true,
  }) async {
    final success = await _examService.submitTeacherGrading(
      attemptId: attemptId,
      questionMarks: questionMarks,
      questionComments: questionComments,
      overallFeedback: overallFeedback,
      teacherId: teacherId,
      publishImmediately: publishImmediately,
    );
    if (success) {
      await loadPendingGrading();
      await loadExams();
    }
    return success;
  }
}
