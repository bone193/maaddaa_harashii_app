import 'package:flutter/foundation.dart';

import '../../../core/models/qa_model.dart';
import '../services/qa_service.dart';

class QaProvider with ChangeNotifier {
  QaProvider({QaService? service}) : _service = service ?? QaService();

  final QaService _service;

  // ── existing state ──────────────────────────────────────────────
  List<QuestionModel> _myQuestions = const [];
  List<QuestionModel> _assignedQuestions = const [];
  List<QuestionModel> _adminQuestions = const [];
  List<QuestionModel> _publicQuestions = const [];
  List<QaSubject> _subjects = const [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String _publicSearch = '';

  // ── new state ───────────────────────────────────────────────────
  List<QaDraft> _drafts = const [];
  List<QuestionModel> _bookmarked = const [];
  List<QaKnowledgeLibraryEntry> _knowledgeLibrary = const [];
  Map<String, int> _adminStats = const {};
  bool _isSyncing = false;

  // ── getters ─────────────────────────────────────────────────────
  List<QuestionModel> get myQuestions => List.unmodifiable(_myQuestions);
  List<QuestionModel> get assignedQuestions =>
      List.unmodifiable(_assignedQuestions);
  List<QuestionModel> get adminQuestions => List.unmodifiable(_adminQuestions);
  List<QuestionModel> get publicQuestions => List.unmodifiable(_publicQuestions);
  List<QaSubject> get subjects => List.unmodifiable(_subjects);
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String get publicSearch => _publicSearch;
  List<QaDraft> get drafts => List.unmodifiable(_drafts);
  List<QuestionModel> get bookmarked => List.unmodifiable(_bookmarked);
  List<QaKnowledgeLibraryEntry> get knowledgeLibrary =>
      List.unmodifiable(_knowledgeLibrary);
  Map<String, int> get adminStats => Map.unmodifiable(_adminStats);
  bool get isSyncing => _isSyncing;

  // ── load ────────────────────────────────────────────────────────

  Future<void> load({
    String? studentId,
    bool isTeacher = false,
    bool isAdmin = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _subjects = await _service.getActiveSubjects();
      if (isAdmin) {
        _adminQuestions = await _service.getAdminQuestions();
        _myQuestions = const [];
        _assignedQuestions = const [];
      } else if (isTeacher) {
        _assignedQuestions = await _service.getAssignedQuestions();
        _myQuestions = const [];
        _adminQuestions = const [];
      } else if (studentId != null) {
        _myQuestions = await _service.getMyQuestions();
        _assignedQuestions = const [];
        _adminQuestions = const [];
      } else {
        _myQuestions = const [];
        _assignedQuestions = const [];
        _adminQuestions = const [];
      }
      _publicQuestions = await _service.searchPublicQuestions();
    } catch (error, stackTrace) {
      debugPrint('Q&A load failed: $error\n$stackTrace');
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── search public ───────────────────────────────────────────────

  Future<void> searchPublicQuestions({
    String query = '',
    String? subjectId,
  }) async {
    _publicSearch = query;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _publicQuestions = await _service.searchPublicQuestions(
        query: query,
        subjectId: subjectId,
      );
    } catch (error, stackTrace) {
      debugPrint('Q&A public search failed: $error\n$stackTrace');
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── submit question ─────────────────────────────────────────────

  Future<bool> submitQuestion({
    required String studentId,
    required String questionText,
    String? subjectId,
    String? topic,
    String? courseId,
    String? lessonId,
    bool requestPublicReview = false,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final question = await _service.submitQuestion(
        studentId: studentId,
        questionText: questionText,
        subjectId: subjectId,
        topic: topic,
        courseId: courseId,
        lessonId: lessonId,
        requestPublicReview: requestPublicReview,
      );
      _myQuestions = [question, ..._myQuestions];
      return true;
    } catch (error, stackTrace) {
      debugPrint('Q&A question submission failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> updatePendingQuestion({
    required String questionId,
    required String studentId,
    required String questionText,
    String? topic,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await _service.updatePendingQuestion(
        questionId: questionId,
        studentId: studentId,
        questionText: questionText,
        topic: topic,
      );
      _myQuestions = _myQuestions
          .map((q) => q.id == questionId ? updated : q)
          .toList();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Q&A question update failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // ── existing: submit answer ─────────────────────────────────────

  Future<bool> submitAnswer({
    required String questionId,
    required String answerText,
    required bool requiresVerification,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final answer = await _service.submitAnswer(
        questionId: questionId,
        answerText: answerText,
        requiresVerification: requiresVerification,
      );
      _assignedQuestions = _assignedQuestions.map((question) {
        if (question.id != answer['question_id']) return question;
        final answerStatus = answer['status'] as String?;
        final isPublished = answerStatus == 'published';
        return question.copyWith(
          status: isPublished ? QuestionStatus.answered : question.status,
          answerStatus: answerStatus,
          answerText: answer['answer_text'] as String?,
          answeredAt:
              DateTime.tryParse(answer['updated_at']?.toString() ?? ''),
        );
      }).toList();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Q&A answer submission failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<List<QaTeacher>> getQualifiedTeachers(String subjectId) =>
      _service.getQualifiedTeachers(subjectId);

  Future<bool> assignQuestion({
    required String questionId,
    required String teacherId,
  }) async {
    try {
      await _service.assignQuestion(
        questionId: questionId,
        teacherId: teacherId,
      );
      _adminQuestions = await _service.getAdminQuestions();
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Q&A assignment failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> approvePublicQuestion({
    required String questionId,
    required String sanitizedText,
  }) async {
    try {
      await _service.approvePublicQuestion(
        questionId: questionId,
        sanitizedText: sanitizedText,
      );
      _adminQuestions = await _service.getAdminQuestions();
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Q&A public review failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  // ── NEW: teacher accept/decline ─────────────────────────────────

  Future<bool> acceptAssignment(String questionId) async {
    try {
      await _service.acceptAssignment(questionId);
      _assignedQuestions = _assignedQuestions
          .map((q) => q.id == questionId
              ? q.copyWith(status: QuestionStatus.inProgress)
              : q)
          .toList();
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Accept assignment failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> declineAssignment(String questionId, String reason) async {
    try {
      await _service.declineAssignment(questionId, reason);
      _assignedQuestions =
          _assignedQuestions.where((q) => q.id != questionId).toList();
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Decline assignment failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> addSupportingTeacher(
      String questionId, String teacherId) async {
    try {
      await _service.addSupportingTeacher(questionId, teacherId);
      return true;
    } catch (error, stackTrace) {
      debugPrint('Add supporting teacher failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  // ── NEW: answer versioning ──────────────────────────────────────

  Future<bool> submitAnswerWithVersion(
    String questionId,
    String answerText,
    bool requiresVerification, {
    String? editReason,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final answer = await _service.submitAnswerWithVersion(
        questionId: questionId,
        answerText: answerText,
        requiresVerification: requiresVerification,
        editReason: editReason,
      );
      final newStatus = requiresVerification
          ? QuestionStatus.pendingVerification
          : QuestionStatus.answered;
      _assignedQuestions = _assignedQuestions
          .map((q) => q.id == questionId
              ? q.copyWith(
                  status: newStatus,
                  answerStatus: answer['status'] as String?,
                  answerText: answer['answer_text'] as String?,
                  answeredAt: DateTime.tryParse(
                      answer['updated_at']?.toString() ?? ''),
                )
              : q)
          .toList();
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Submit answer with version failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<List<QaAnswerVersion>> getAnswerVersions(String questionId) =>
      _service.getAnswerVersions(questionId);

  // ── NEW: follow-ups ─────────────────────────────────────────────

  Future<bool> submitFollowUp(
    String questionId,
    String text, {
    String? voiceUrl,
  }) async {
    try {
      await _service.submitFollowUp(questionId, text, voiceUrl: voiceUrl);
      return true;
    } catch (error, stackTrace) {
      debugPrint('Submit follow-up failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<List<QaFollowUp>> getFollowUps(String questionId) =>
      _service.getFollowUps(questionId);

  // ── NEW: verification ───────────────────────────────────────────

  Future<bool> verifyAnswer(String questionId) async {
    try {
      await _service.verifyAnswer(questionId);
      _adminQuestions = _adminQuestions
          .map((q) => q.id == questionId
              ? q.copyWith(
                  status: QuestionStatus.answered,
                  verificationStatus: QaVerificationStatus.verified.value,
                )
              : q)
          .toList();
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Verify answer failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  // ── NEW: complaints ─────────────────────────────────────────────

  Future<bool> submitComplaint(
      String questionId, String reason, String details) async {
    try {
      await _service.submitComplaint(questionId, reason, details);
      return true;
    } catch (error, stackTrace) {
      debugPrint('Submit complaint failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  // ── NEW: knowledge library ──────────────────────────────────────

  Future<void> loadKnowledgeLibrary({
    String? subjectId,
    String query = '',
  }) async {
    try {
      _knowledgeLibrary = await _service.getKnowledgeLibrary(
        subjectId: subjectId,
        query: query,
      );
      notifyListeners();
    } catch (error, stackTrace) {
      debugPrint('Load knowledge library failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
    }
  }

  // ── NEW: bookmarks ──────────────────────────────────────────────

  Future<void> loadBookmarks() async {
    try {
      _bookmarked = await _service.getBookmarkedQuestions();
      notifyListeners();
    } catch (error, stackTrace) {
      debugPrint('Load bookmarks failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
    }
  }

  Future<bool> toggleBookmark(
      String questionId, bool currentlyBookmarked) async {
    try {
      if (currentlyBookmarked) {
        await _service.unbookmarkQuestion(questionId);
      } else {
        await _service.bookmarkQuestion(questionId);
      }
      await loadBookmarks();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Toggle bookmark failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  // ── NEW: local drafts ───────────────────────────────────────────

  Future<void> loadDrafts() async {
    try {
      _drafts = await _service.getDrafts();
      notifyListeners();
    } catch (error, stackTrace) {
      debugPrint('Load drafts failed: $error\n$stackTrace');
    }
  }

  Future<void> saveDraft(QaDraft draft) async {
    try {
      await _service.saveDraftLocally(draft);
      await loadDrafts();
    } catch (error, stackTrace) {
      debugPrint('Save draft failed: $error\n$stackTrace');
    }
  }

  Future<void> deleteDraft(String localId) async {
    try {
      await _service.deleteDraft(localId);
      await loadDrafts();
    } catch (error, stackTrace) {
      debugPrint('Delete draft failed: $error\n$stackTrace');
    }
  }

  // ── NEW: admin stats ────────────────────────────────────────────

  Future<void> loadAdminStats() async {
    try {
      _adminStats = await _service.getAdminDashboardStats();
      notifyListeners();
    } catch (error, stackTrace) {
      debugPrint('Load admin stats failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
    }
  }

  // ── NEW: status management ──────────────────────────────────────

  Future<bool> updateStatus(
    String questionId,
    QuestionStatus status, {
    String? reason,
  }) async {
    try {
      await _service.updateQuestionStatus(questionId, status, reason: reason);
      _adminQuestions = _adminQuestions
          .map((q) => q.id == questionId ? q.copyWith(status: status) : q)
          .toList();
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Update status failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> reassignQuestion(
    String questionId,
    String newTeacherId, {
    String? reason,
  }) async {
    try {
      await _service.reassignQuestion(questionId, newTeacherId, reason: reason);
      _adminQuestions = await _service.getAdminQuestions();
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Reassign question failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> escalate(String questionId, String reason) async {
    try {
      await _service.escalateQuestion(questionId, reason);
      _adminQuestions = _adminQuestions
          .map((q) =>
              q.id == questionId ? q.copyWith(isEscalated: true) : q)
          .toList();
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Escalate failed: $error\n$stackTrace');
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }
}
