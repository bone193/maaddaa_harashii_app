import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/qa_model.dart';

class QaService {
  static const _draftsKey = 'qa_drafts_v1';

  SupabaseClient get _client {
    final client = SupabaseConfig.client;
    if (!SupabaseConfig.isConfigured || client == null) {
      throw StateError('Q&A requires a configured Supabase backend.');
    }
    return client;
  }

  // ───────────────────────────────────────────────────────────────
  // Existing: Fetch questions
  // ───────────────────────────────────────────────────────────────

  Future<List<QuestionModel>> getMyQuestions() async {
    final client = _client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) return const [];

    final rows = await client
        .from('qa_questions')
        .select('*, subject:qa_subjects(name)')
        .eq('student_id', userId)
        .order('created_at', ascending: false)
        .range(0, 49);
    final questions = (rows as List<dynamic>)
        .map((row) => QuestionModel.fromJson(row as Map<String, dynamic>))
        .toList();
    return _attachAnswers(client, questions);
  }

  Future<List<QuestionModel>> getAssignedQuestions() async {
    final client = _client;
    final teacherId = client.auth.currentUser?.id;
    if (teacherId == null) return const [];
    final rows = await client
        .from('qa_questions')
        .select('*, subject:qa_subjects(name)')
        .eq('assigned_teacher_id', teacherId)
        .order('created_at', ascending: false)
        .range(0, 49);
    final questions = (rows as List<dynamic>)
        .map((row) => QuestionModel.fromJson(row as Map<String, dynamic>))
        .toList();
    return _attachAnswers(client, questions, showUnpublished: true);
  }

  Future<List<QuestionModel>> getAdminQuestions() async {
    final rows = await _client
        .from('qa_questions')
        .select('*, subject:qa_subjects(name)')
        .order('created_at', ascending: false)
        .range(0, 99);
    final questions = (rows as List<dynamic>)
        .map((row) => QuestionModel.fromJson(row as Map<String, dynamic>))
        .toList();
    return _attachAnswers(_client, questions, showUnpublished: true);
  }

  Future<List<QaTeacher>> getQualifiedTeachers(String subjectId) async {
    final client = _client;
    final permissions = await client
        .from('qa_teacher_subject_permissions')
        .select('teacher_id')
        .eq('subject_id', subjectId)
        .eq('is_active', true);
    final teacherIds = (permissions as List<dynamic>)
        .map((row) => (row as Map<String, dynamic>)['teacher_id'] as String)
        .toList();
    if (teacherIds.isEmpty) return const [];
    final verifiedRows = await client
        .from('teacher_verifications')
        .select('teacher_id')
        .eq('status', 'approved')
        .inFilter('teacher_id', teacherIds);
    final verifiedTeacherIds = (verifiedRows as List<dynamic>)
        .map((row) => (row as Map<String, dynamic>)['teacher_id'] as String)
        .toList();
    if (verifiedTeacherIds.isEmpty) return const [];
    final rows = await client
        .from('profiles')
        .select('id, full_name')
        .eq('role', 'teacher')
        .eq('account_status', 'active')
        .inFilter('id', verifiedTeacherIds)
        .order('full_name');
    return (rows as List<dynamic>)
        .map((row) => QaTeacher.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<List<QuestionModel>> _attachAnswers(
    SupabaseClient client,
    List<QuestionModel> questions, {
    bool showUnpublished = false,
  }) async {
    if (questions.isEmpty) return questions;
    final answers = await client
        .from('qa_answers')
        .select('question_id, answer_text, status, updated_at')
        .inFilter(
          'question_id',
          questions.map((question) => question.id).toList(),
        );
    final answerByQuestion = {
      for (final row in answers as List<dynamic>)
        (row as Map<String, dynamic>)['question_id'] as String: row,
    };

    return questions.map((question) {
      final answer = answerByQuestion[question.id];
      if (answer == null) return question;
      final isPublished = answer['status'] == 'published';
      return question.copyWith(
        answerStatus: answer['status'] as String?,
        answerText: isPublished || showUnpublished
            ? answer['answer_text'] as String?
            : null,
        answeredAt:
            DateTime.tryParse(answer['updated_at']?.toString() ?? ''),
      );
    }).toList();
  }

  // ───────────────────────────────────────────────────────────────
  // Existing: Search & subjects
  // ───────────────────────────────────────────────────────────────

  Future<List<QuestionModel>> searchPublicQuestions({
    String query = '',
    String? subjectId,
    int page = 0,
    int pageSize = 25,
  }) async {
    var request = _client.from('qa_public_questions').select();
    final trimmedQuery = query.trim();
    if (trimmedQuery.isNotEmpty) {
      request = request.ilike('question_text', '%$trimmedQuery%');
    }
    if (subjectId != null) {
      request = request.eq('subject_id', subjectId);
    }

    final rows = await request
        .order('created_at', ascending: false)
        .range(page * pageSize, page * pageSize + pageSize - 1);
    return (rows as List<dynamic>)
        .map((row) => QuestionModel.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<List<QaSubject>> getActiveSubjects() async {
    final rows = await _client
        .from('qa_subjects')
        .select('id, name')
        .eq('is_active', true)
        .order('name');
    return (rows as List<dynamic>)
        .map((row) => QaSubject.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  // ───────────────────────────────────────────────────────────────
  // Existing: Submit question / answer / assign
  // ───────────────────────────────────────────────────────────────

  Future<QuestionModel> submitQuestion({
    required String studentId,
    required String questionText,
    String? subjectId,
    String? topic,
    String? courseId,
    String? lessonId,
    bool requestPublicReview = false,
  }) async {
    final client = _client;
    final authenticatedUserId = client.auth.currentUser?.id;
    if (authenticatedUserId == null || authenticatedUserId != studentId) {
      throw StateError(
        'Sign in with your student account before submitting a question.',
      );
    }

    final payload = <String, dynamic>{
      'student_id': authenticatedUserId,
      'question_text': questionText.trim(),
      'visibility': requestPublicReview ? 'pending_review' : 'private',
    };
    if (subjectId != null) payload['subject_id'] = subjectId;
    if (topic != null && topic.trim().isNotEmpty) {
      payload['topic'] = topic.trim();
    }
    if (courseId != null) payload['course_id'] = courseId;
    if (lessonId != null) payload['lesson_id'] = lessonId;

    final row = await client
        .from('qa_questions')
        .insert(payload)
        .select('*, subject:qa_subjects(name)')
        .single();
    return QuestionModel.fromJson(row);
  }

  /// Allows a student to edit their own question while it is still pending.
  Future<QuestionModel> updatePendingQuestion({
    required String questionId,
    required String studentId,
    required String questionText,
    String? topic,
  }) async {
    final client = _client;
    final authenticatedUserId = client.auth.currentUser?.id;
    if (authenticatedUserId == null || authenticatedUserId != studentId) {
      throw StateError(
        'Sign in with your student account before editing your question.',
      );
    }

    final payload = <String, dynamic>{
      'question_text': questionText.trim(),
      if (topic != null) 'topic': topic.trim(),
    };
    final row = await client
        .from('qa_questions')
        .update(payload)
        .eq('id', questionId)
        .eq('student_id', authenticatedUserId)
        .inFilter('status', ['pending', 'sent'])
        .select('*, subject:qa_subjects(name)')
        .single();
    return QuestionModel.fromJson(row);
  }

  Future<Map<String, dynamic>> submitAnswer({
    required String questionId,
    required String answerText,
    required bool requiresVerification,
  }) async {
    final client = _client;
    final teacherId = client.auth.currentUser?.id;
    if (teacherId == null) {
      throw StateError('Sign in with an authorized teacher account to answer.');
    }

    final row = await client
        .from('qa_answers')
        .insert({
          'question_id': questionId,
          'author_id': teacherId,
          'answer_text': answerText.trim(),
          'status':
              requiresVerification ? 'pending_verification' : 'published',
        })
        .select('question_id, answer_text, status, updated_at')
        .single();
    return row;
  }

  Future<void> assignQuestion({
    required String questionId,
    required String teacherId,
  }) async {
    await _client
        .from('qa_questions')
        .update({'assigned_teacher_id': teacherId, 'status': 'assigned'})
        .eq('id', questionId);
  }

  Future<void> approvePublicQuestion({
    required String questionId,
    required String sanitizedText,
  }) async {
    final text = sanitizedText.trim();
    if (text.length < 10) {
      throw ArgumentError(
        'The approved public question must contain at least 10 characters.',
      );
    }
    await _client
        .from('qa_questions')
        .update({'public_question_text': text, 'visibility': 'approved'})
        .eq('id', questionId);
  }

  // ───────────────────────────────────────────────────────────────
  // NEW: Teacher assignment workflow
  // ───────────────────────────────────────────────────────────────

  Future<void> acceptAssignment(String questionId) async {
    await _client
        .from('qa_questions')
        .update({'status': QuestionStatus.inProgress.value})
        .eq('id', questionId);
  }

  Future<void> declineAssignment(String questionId, String reason) async {
    await _client
        .from('qa_questions')
        .update({
          'status': QuestionStatus.pending.value,
          'assigned_teacher_id': null,
          'decline_reason': reason,
        })
        .eq('id', questionId);
  }

  Future<void> addSupportingTeacher(
      String questionId, String teacherId) async {
    await _client
        .from('qa_questions')
        .update({'assigned_support_teacher_id': teacherId})
        .eq('id', questionId);
  }

  // ───────────────────────────────────────────────────────────────
  // NEW: Answer versioning
  // ───────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> submitAnswerWithVersion({
    required String questionId,
    required String answerText,
    required bool requiresVerification,
    String? editReason,
  }) async {
    final client = _client;
    final teacherId = client.auth.currentUser?.id;
    if (teacherId == null) {
      throw StateError('Sign in with an authorized teacher account to answer.');
    }
    final status =
        requiresVerification ? 'pending_verification' : 'published';

    // Upsert answer
    final row = await client
        .from('qa_answers')
        .upsert({
          'question_id': questionId,
          'author_id': teacherId,
          'answer_text': answerText.trim(),
          'status': status,
        }, onConflict: 'question_id')
        .select('question_id, answer_text, status, updated_at')
        .single();

    // Record version
    try {
      await client.from('qa_answer_versions').insert({
        'question_id': questionId,
        'answer_text': answerText.trim(),
        'editor_id': teacherId,
        'edit_reason': editReason,
        'is_active': true,
      });
    } catch (_) {
      // Version tracking table may not exist yet — non-fatal
    }

    // Update question status
    if (requiresVerification) {
      await client
          .from('qa_questions')
          .update({'status': QuestionStatus.pendingVerification.value})
          .eq('id', questionId);
    } else {
      await client
          .from('qa_questions')
          .update({'status': QuestionStatus.answered.value})
          .eq('id', questionId);
    }

    return row;
  }

  Future<List<QaAnswerVersion>> getAnswerVersions(String questionId) async {
    try {
      final rows = await _client
          .from('qa_answer_versions')
          .select()
          .eq('question_id', questionId)
          .order('created_at', ascending: false);
      return (rows as List<dynamic>)
          .map((r) => QaAnswerVersion.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  // ───────────────────────────────────────────────────────────────
  // NEW: Follow-ups
  // ───────────────────────────────────────────────────────────────

  Future<void> submitFollowUp(
    String questionId,
    String text, {
    String? voiceUrl,
  }) async {
    final client = _client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw StateError('Not authenticated.');
    await client.from('qa_follow_ups').insert({
      'question_id': questionId,
      'author_id': userId,
      'text': text.trim(),
      'voice_url': voiceUrl,
    });
    // Increment follow_up_count
    try {
      await client.rpc(
        'increment_follow_up_count',
        params: {'question_id': questionId},
      );
    } catch (_) {/* RPC may not exist — non-fatal */}
  }

  Future<List<QaFollowUp>> getFollowUps(String questionId) async {
    try {
      final rows = await _client
          .from('qa_follow_ups')
          .select()
          .eq('question_id', questionId)
          .order('created_at', ascending: true);
      return (rows as List<dynamic>)
          .map((r) => QaFollowUp.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  // ───────────────────────────────────────────────────────────────
  // NEW: Status history
  // ───────────────────────────────────────────────────────────────

  Future<List<QaStatusHistoryEntry>> getStatusHistory(
      String questionId) async {
    try {
      final rows = await _client
          .from('qa_status_history')
          .select()
          .eq('question_id', questionId)
          .order('created_at', ascending: true);
      return (rows as List<dynamic>)
          .map((r) =>
              QaStatusHistoryEntry.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  // ───────────────────────────────────────────────────────────────
  // NEW: Verification
  // ───────────────────────────────────────────────────────────────

  Future<void> verifyAnswer(String questionId) async {
    await _client
        .from('qa_questions')
        .update({
          'status': QuestionStatus.answered.value,
          'verification_status': QaVerificationStatus.verified.value,
        })
        .eq('id', questionId);
  }

  Future<void> rejectAnswer(String questionId, String reason) async {
    await _client
        .from('qa_questions')
        .update({
          'status': QuestionStatus.inProgress.value,
          'verification_status': QaVerificationStatus.rejected.value,
          'rejection_reason': reason,
        })
        .eq('id', questionId);
  }

  // ───────────────────────────────────────────────────────────────
  // NEW: Complaints
  // ───────────────────────────────────────────────────────────────

  Future<void> submitComplaint(
    String questionId,
    String reason,
    String details,
  ) async {
    final client = _client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw StateError('Not authenticated.');
    try {
      await client.from('qa_complaints').insert({
        'question_id': questionId,
        'reporter_id': userId,
        'reason': reason,
        'details': details,
        'status': 'open',
      });
    } catch (_) {
      // Table may not exist yet — log but don't crash
      rethrow;
    }
  }

  // ───────────────────────────────────────────────────────────────
  // NEW: Knowledge Library
  // ───────────────────────────────────────────────────────────────

  Future<List<QaKnowledgeLibraryEntry>> getKnowledgeLibrary({
    String? subjectId,
    String query = '',
    int page = 0,
    int pageSize = 25,
  }) async {
    try {
      var request = _client
          .from('qa_knowledge_library')
          .select()
          .eq('is_public', true);
      if (subjectId != null) {
        request = request.eq('subject_id', subjectId);
      }
      final trimmed = query.trim();
      if (trimmed.isNotEmpty) {
        request = request.ilike('verified_answer_text', '%$trimmed%');
      }
      final rows = await request
          .order('verified_at', ascending: false)
          .range(page * pageSize, page * pageSize + pageSize - 1);
      return (rows as List<dynamic>)
          .map((r) =>
              QaKnowledgeLibraryEntry.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> promoteToKnowledgeLibrary(
    String questionId,
    List<String> references,
  ) async {
    final client = _client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw StateError('Not authenticated.');
    // Fetch the question + its answer
    final qRow = await client
        .from('qa_questions')
        .select()
        .eq('id', questionId)
        .single();
    final aRows = await client
        .from('qa_answers')
        .select('answer_text')
        .eq('question_id', questionId)
        .limit(1);
    final answerText = aRows.isNotEmpty
        ? (aRows[0] as Map<String, dynamic>)['answer_text'] as String?
        : null;
    await client.from('qa_knowledge_library').insert({
      'original_question_id': questionId,
      'verified_answer_text': answerText ?? '',
      'subject_id': qRow['subject_id'],
      'references': references,
      'verifier_ids': [userId],
      'is_public': true,
      'language': 'om',
    });
  }

  // ───────────────────────────────────────────────────────────────
  // NEW: Bookmarks
  // ───────────────────────────────────────────────────────────────

  Future<void> bookmarkQuestion(String questionId) async {
    final client = _client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw StateError('Not authenticated.');
    try {
      await client.from('qa_bookmarks').upsert({
        'question_id': questionId,
        'user_id': userId,
      }, onConflict: 'question_id,user_id');
    } catch (_) {
      rethrow;
    }
  }

  Future<void> unbookmarkQuestion(String questionId) async {
    final client = _client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw StateError('Not authenticated.');
    try {
      await client
          .from('qa_bookmarks')
          .delete()
          .eq('question_id', questionId)
          .eq('user_id', userId);
    } catch (_) {
      rethrow;
    }
  }

  Future<List<QuestionModel>> getBookmarkedQuestions() async {
    try {
      final client = _client;
      final userId = client.auth.currentUser?.id;
      if (userId == null) return const [];
      final rows = await client
          .from('qa_bookmarks')
          .select('question:qa_questions(*, subject:qa_subjects(name))')
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return (rows as List<dynamic>)
          .map((r) {
            final q = (r as Map<String, dynamic>)['question'];
            if (q == null) return null;
            return QuestionModel.fromJson(q as Map<String, dynamic>);
          })
          .whereType<QuestionModel>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  // ───────────────────────────────────────────────────────────────
  // NEW: Local drafts (SharedPreferences)
  // ───────────────────────────────────────────────────────────────

  Future<void> saveDraftLocally(QaDraft draft) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftsKey) ?? '[]';
    final drafts = QaDraft.listFromJson(raw);
    final idx = drafts.indexWhere((d) => d.id == draft.id);
    if (idx >= 0) {
      drafts[idx] = draft;
    } else {
      drafts.insert(0, draft);
    }
    await prefs.setString(_draftsKey, QaDraft.listToJson(drafts));
  }

  Future<List<QaDraft>> getDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftsKey) ?? '[]';
    return QaDraft.listFromJson(raw);
  }

  Future<void> deleteDraft(String localId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftsKey) ?? '[]';
    final drafts = QaDraft.listFromJson(raw)
      ..removeWhere((d) => d.id == localId);
    await prefs.setString(_draftsKey, QaDraft.listToJson(drafts));
  }

  // ───────────────────────────────────────────────────────────────
  // NEW: Status management (admin)
  // ───────────────────────────────────────────────────────────────

  Future<void> updateQuestionStatus(
    String questionId,
    QuestionStatus status, {
    String? reason,
  }) async {
    final update = <String, dynamic>{'status': status.value};
    if (reason != null) update['status_reason'] = reason;
    await _client
        .from('qa_questions')
        .update(update)
        .eq('id', questionId);
  }

  Future<void> reassignQuestion(
    String questionId,
    String newTeacherId, {
    String? reason,
  }) async {
    await _client
        .from('qa_questions')
        .update({
          'assigned_teacher_id': newTeacherId,
          'status': QuestionStatus.assigned.value,
          if (reason != null) 'reassign_reason': reason,
        })
        .eq('id', questionId);
  }

  Future<void> escalateQuestion(String questionId, String reason) async {
    await _client
        .from('qa_questions')
        .update({'is_escalated': true, 'escalation_reason': reason})
        .eq('id', questionId);
  }

  // ───────────────────────────────────────────────────────────────
  // NEW: Admin dashboard stats
  // ───────────────────────────────────────────────────────────────

  Future<Map<String, int>> getAdminDashboardStats() async {
    try {
      final rows = await _client
          .from('qa_questions')
          .select('status, deadline_at');
      final all = rows as List<dynamic>;
      final now = DateTime.now();
      final stats = <String, int>{
        'total': all.length,
        'sent': 0,
        'pending': 0,
        'assigned': 0,
        'in_progress': 0,
        'pending_verification': 0,
        'answered': 0,
        'rejected': 0,
        'closed': 0,
        'overdue': 0,
      };
      for (final row in all) {
        final m = row as Map<String, dynamic>;
        final status = m['status'] as String? ?? 'sent';
        if (stats.containsKey(status)) {
          stats[status] = stats[status]! + 1;
        }
        final dl = DateTime.tryParse(m['deadline_at']?.toString() ?? '');
        if (dl != null && dl.isBefore(now) && status != 'closed') {
          stats['overdue'] = stats['overdue']! + 1;
        }
      }
      return stats;
    } catch (_) {
      return const {};
    }
  }

  Future<List<QuestionModel>> getOverdueQuestions() async {
    try {
      final rows = await _client
          .from('qa_questions')
          .select('*, subject:qa_subjects(name)')
          .lt('deadline_at', DateTime.now().toIso8601String())
          .neq('status', 'closed')
          .order('deadline_at', ascending: true);
      return (rows as List<dynamic>)
          .map((r) => QuestionModel.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }
}
