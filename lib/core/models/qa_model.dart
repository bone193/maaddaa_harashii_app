import 'dart:convert';

// ─────────────────────────────────────────────────────────────────────────────
// Enums
// ─────────────────────────────────────────────────────────────────────────────

enum QuestionStatus {
  sent,
  pending,
  assigned,
  inProgress,
  pendingVerification,
  answered,
  rejected,
  returnedForClarification,
  closed;

  static QuestionStatus fromValue(String? value) {
    switch (value) {
      case 'pending':
        return QuestionStatus.pending;
      case 'assigned':
        return QuestionStatus.assigned;
      case 'in_progress':
        return QuestionStatus.inProgress;
      case 'pending_verification':
        return QuestionStatus.pendingVerification;
      case 'answered':
        return QuestionStatus.answered;
      case 'rejected':
        return QuestionStatus.rejected;
      case 'returned_for_clarification':
        return QuestionStatus.returnedForClarification;
      case 'closed':
        return QuestionStatus.closed;
      default:
        return QuestionStatus.sent;
    }
  }

  String get value => switch (this) {
    QuestionStatus.inProgress => 'in_progress',
    QuestionStatus.pendingVerification => 'pending_verification',
    QuestionStatus.returnedForClarification => 'returned_for_clarification',
    _ => name,
  };
}

enum QaVerificationStatus {
  notRequired,
  pending,
  verified,
  rejected;

  static QaVerificationStatus fromValue(String? value) {
    switch (value) {
      case 'pending':
        return QaVerificationStatus.pending;
      case 'verified':
        return QaVerificationStatus.verified;
      case 'rejected':
        return QaVerificationStatus.rejected;
      default:
        return QaVerificationStatus.notRequired;
    }
  }

  String get value => switch (this) {
    QaVerificationStatus.notRequired => 'not_required',
    _ => name,
  };
}

enum QaTeacherRole {
  primary,
  supporting;

  static QaTeacherRole fromValue(String? value) {
    if (value == 'supporting') return QaTeacherRole.supporting;
    return QaTeacherRole.primary;
  }

  String get value => name;
}

// ─────────────────────────────────────────────────────────────────────────────
// QuestionModel (extended)
// ─────────────────────────────────────────────────────────────────────────────

class QuestionModel {
  final String id;
  final String studentId;
  final String? subjectId;
  final String? subjectName;
  final String? courseId;
  final String? courseTitle;
  final String? lessonId;
  final String? lessonTitle;
  final String? topic;
  final String? chapter;
  final String? academicYear;
  final String? assignedTeacherId;
  final String? assignedSupportTeacherId;
  final bool supportTeacherAccepted;
  final String questionText;
  final DateTime createdAt;
  final DateTime? deadlineAt;
  final QuestionStatus status;
  final bool publicRequested;
  final String visibilityStatus;
  final bool requiresVerification;
  final String? verificationStatus;
  final String? answerStatus;
  final String? answerText;
  final DateTime? answeredAt;
  final String? voiceQuestionUrl;
  final List<String> attachmentUrls;
  final int followUpCount;
  final bool bookmarked;
  final bool isEscalated;
  final String priorityLevel;
  final int viewCount;

  const QuestionModel({
    required this.id,
    required this.studentId,
    this.subjectId,
    this.subjectName,
    this.courseId,
    this.courseTitle,
    this.lessonId,
    this.lessonTitle,
    this.topic,
    this.chapter,
    this.academicYear,
    this.assignedTeacherId,
    this.assignedSupportTeacherId,
    this.supportTeacherAccepted = false,
    required this.questionText,
    required this.createdAt,
    this.deadlineAt,
    this.status = QuestionStatus.sent,
    this.publicRequested = false,
    this.visibilityStatus = 'private',
    this.requiresVerification = false,
    this.verificationStatus,
    this.answerStatus,
    this.answerText,
    this.answeredAt,
    this.voiceQuestionUrl,
    this.attachmentUrls = const [],
    this.followUpCount = 0,
    this.bookmarked = false,
    this.isEscalated = false,
    this.priorityLevel = 'normal',
    this.viewCount = 0,
  });

  bool get isAnswered => answerText != null && answerText!.isNotEmpty;

  QuestionModel copyWith({
    String? id,
    String? studentId,
    String? subjectId,
    String? subjectName,
    String? courseId,
    String? courseTitle,
    String? lessonId,
    String? lessonTitle,
    String? topic,
    String? chapter,
    String? academicYear,
    String? assignedTeacherId,
    String? assignedSupportTeacherId,
    bool? supportTeacherAccepted,
    String? questionText,
    DateTime? createdAt,
    DateTime? deadlineAt,
    QuestionStatus? status,
    bool? publicRequested,
    String? visibilityStatus,
    bool? requiresVerification,
    String? verificationStatus,
    String? answerStatus,
    String? answerText,
    DateTime? answeredAt,
    String? voiceQuestionUrl,
    List<String>? attachmentUrls,
    int? followUpCount,
    bool? bookmarked,
    bool? isEscalated,
    String? priorityLevel,
    int? viewCount,
  }) {
    return QuestionModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      subjectId: subjectId ?? this.subjectId,
      subjectName: subjectName ?? this.subjectName,
      courseId: courseId ?? this.courseId,
      courseTitle: courseTitle ?? this.courseTitle,
      lessonId: lessonId ?? this.lessonId,
      lessonTitle: lessonTitle ?? this.lessonTitle,
      topic: topic ?? this.topic,
      chapter: chapter ?? this.chapter,
      academicYear: academicYear ?? this.academicYear,
      assignedTeacherId: assignedTeacherId ?? this.assignedTeacherId,
      assignedSupportTeacherId:
          assignedSupportTeacherId ?? this.assignedSupportTeacherId,
      supportTeacherAccepted:
          supportTeacherAccepted ?? this.supportTeacherAccepted,
      questionText: questionText ?? this.questionText,
      createdAt: createdAt ?? this.createdAt,
      deadlineAt: deadlineAt ?? this.deadlineAt,
      status: status ?? this.status,
      publicRequested: publicRequested ?? this.publicRequested,
      visibilityStatus: visibilityStatus ?? this.visibilityStatus,
      requiresVerification: requiresVerification ?? this.requiresVerification,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      answerStatus: answerStatus ?? this.answerStatus,
      answerText: answerText ?? this.answerText,
      answeredAt: answeredAt ?? this.answeredAt,
      voiceQuestionUrl: voiceQuestionUrl ?? this.voiceQuestionUrl,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      followUpCount: followUpCount ?? this.followUpCount,
      bookmarked: bookmarked ?? this.bookmarked,
      isEscalated: isEscalated ?? this.isEscalated,
      priorityLevel: priorityLevel ?? this.priorityLevel,
      viewCount: viewCount ?? this.viewCount,
    );
  }

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    final subject = json['subject'] as Map<String, dynamic>?;
    return QuestionModel(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      subjectId: json['subject_id']?.toString(),
      subjectName:
          json['subject_name'] as String? ?? subject?['name'] as String?,
      courseId: json['course_id']?.toString(),
      courseTitle: json['course_title'] as String?,
      lessonId: json['lesson_id']?.toString(),
      lessonTitle: json['lesson_title'] as String?,
      topic: json['topic'] as String?,
      chapter: json['chapter'] as String?,
      academicYear: json['academic_year'] as String?,
      assignedTeacherId: json['assigned_teacher_id']?.toString(),
      assignedSupportTeacherId:
          json['assigned_support_teacher_id']?.toString(),
      supportTeacherAccepted:
          json['support_teacher_accepted'] as bool? ?? false,
      questionText: json['question_text'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      deadlineAt:
          DateTime.tryParse(json['deadline_at']?.toString() ?? ''),
      status: QuestionStatus.fromValue(json['status'] as String?),
      publicRequested:
          json['visibility'] == 'pending_review' ||
          json['visibility'] == 'approved',
      visibilityStatus: json['visibility'] as String? ?? 'private',
      requiresVerification: json['requires_verification'] as bool? ?? false,
      verificationStatus: json['verification_status'] as String?,
      answerStatus: json['answer_status'] as String?,
      answerText: json['answer_text'] as String?,
      answeredAt:
          DateTime.tryParse(json['answered_at']?.toString() ?? ''),
      voiceQuestionUrl: json['voice_question_url'] as String?,
      attachmentUrls:
          (json['attachment_urls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      followUpCount: (json['follow_up_count'] as int?) ?? 0,
      bookmarked: json['bookmarked'] as bool? ?? false,
      isEscalated: json['is_escalated'] as bool? ?? false,
      priorityLevel: json['priority_level'] as String? ?? 'normal',
      viewCount: (json['view_count'] as int?) ?? 0,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// QaSubject
// ─────────────────────────────────────────────────────────────────────────────

class QaSubject {
  final String id;
  final String name;

  const QaSubject({required this.id, required this.name});

  factory QaSubject.fromJson(Map<String, dynamic> json) => QaSubject(
    id: json['id']?.toString() ?? '',
    name: json['name'] as String? ?? '',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// QaTeacher
// ─────────────────────────────────────────────────────────────────────────────

class QaTeacher {
  final String id;
  final String fullName;

  const QaTeacher({required this.id, required this.fullName});

  factory QaTeacher.fromJson(Map<String, dynamic> json) => QaTeacher(
    id: json['id']?.toString() ?? '',
    fullName: json['full_name'] as String? ?? '',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// QaFollowUp
// ─────────────────────────────────────────────────────────────────────────────

class QaFollowUp {
  final String id;
  final String questionId;
  final String authorId;
  final String authorRole; // 'student', 'teacher', 'admin'
  final String text;
  final String? voiceUrl;
  final DateTime createdAt;
  final bool isFromTeacher;

  const QaFollowUp({
    required this.id,
    required this.questionId,
    required this.authorId,
    required this.authorRole,
    required this.text,
    this.voiceUrl,
    required this.createdAt,
    this.isFromTeacher = false,
  });

  factory QaFollowUp.fromJson(Map<String, dynamic> json) => QaFollowUp(
    id: json['id']?.toString() ?? '',
    questionId: json['question_id']?.toString() ?? '',
    authorId: json['author_id']?.toString() ?? '',
    authorRole: json['author_role'] as String? ?? 'student',
    text: json['text'] as String? ?? '',
    voiceUrl: json['voice_url'] as String?,
    createdAt:
        DateTime.tryParse(json['created_at']?.toString() ?? '') ??
        DateTime.now(),
    isFromTeacher:
        json['author_role'] == 'teacher' || json['author_role'] == 'admin',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// QaAnswerVersion
// ─────────────────────────────────────────────────────────────────────────────

class QaAnswerVersion {
  final String id;
  final String questionId;
  final String answerText;
  final String editorId;
  final String? editReason;
  final DateTime createdAt;
  final bool isActive;

  const QaAnswerVersion({
    required this.id,
    required this.questionId,
    required this.answerText,
    required this.editorId,
    this.editReason,
    required this.createdAt,
    this.isActive = false,
  });

  factory QaAnswerVersion.fromJson(Map<String, dynamic> json) => QaAnswerVersion(
    id: json['id']?.toString() ?? '',
    questionId: json['question_id']?.toString() ?? '',
    answerText: json['answer_text'] as String? ?? '',
    editorId: json['editor_id']?.toString() ?? '',
    editReason: json['edit_reason'] as String?,
    createdAt:
        DateTime.tryParse(json['created_at']?.toString() ?? '') ??
        DateTime.now(),
    isActive: json['is_active'] as bool? ?? false,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// QaAttachment
// ─────────────────────────────────────────────────────────────────────────────

class QaAttachment {
  final String id;
  final String questionId;
  final String fileUrl;
  final String fileType; // 'image', 'pdf', 'doc', 'voice'
  final String fileName;
  final int? fileSizeBytes;
  final DateTime uploadedAt;

  const QaAttachment({
    required this.id,
    required this.questionId,
    required this.fileUrl,
    required this.fileType,
    required this.fileName,
    this.fileSizeBytes,
    required this.uploadedAt,
  });

  factory QaAttachment.fromJson(Map<String, dynamic> json) => QaAttachment(
    id: json['id']?.toString() ?? '',
    questionId: json['question_id']?.toString() ?? '',
    fileUrl: json['file_url'] as String? ?? '',
    fileType: json['file_type'] as String? ?? 'image',
    fileName: json['file_name'] as String? ?? '',
    fileSizeBytes: json['file_size_bytes'] as int?,
    uploadedAt:
        DateTime.tryParse(json['uploaded_at']?.toString() ?? '') ??
        DateTime.now(),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// QaStatusHistoryEntry
// ─────────────────────────────────────────────────────────────────────────────

class QaStatusHistoryEntry {
  final String id;
  final String questionId;
  final String? fromStatus;
  final String toStatus;
  final String changedBy;
  final String? reason;
  final DateTime createdAt;

  const QaStatusHistoryEntry({
    required this.id,
    required this.questionId,
    this.fromStatus,
    required this.toStatus,
    required this.changedBy,
    this.reason,
    required this.createdAt,
  });

  factory QaStatusHistoryEntry.fromJson(Map<String, dynamic> json) =>
      QaStatusHistoryEntry(
        id: json['id']?.toString() ?? '',
        questionId: json['question_id']?.toString() ?? '',
        fromStatus: json['from_status'] as String?,
        toStatus: json['to_status'] as String? ?? '',
        changedBy: json['changed_by']?.toString() ?? '',
        reason: json['reason'] as String?,
        createdAt:
            DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// QaKnowledgeLibraryEntry
// ─────────────────────────────────────────────────────────────────────────────

class QaKnowledgeLibraryEntry {
  final String id;
  final String? originalQuestionId;
  final String verifiedAnswerText;
  final List<String> verifierIds;
  final String? subjectId;
  final String? subjectName;
  final String? chapter;
  final List<String> references;
  final DateTime verifiedAt;
  final bool isPublic;
  final String language;

  const QaKnowledgeLibraryEntry({
    required this.id,
    this.originalQuestionId,
    required this.verifiedAnswerText,
    this.verifierIds = const [],
    this.subjectId,
    this.subjectName,
    this.chapter,
    this.references = const [],
    required this.verifiedAt,
    this.isPublic = true,
    this.language = 'om',
  });

  factory QaKnowledgeLibraryEntry.fromJson(Map<String, dynamic> json) =>
      QaKnowledgeLibraryEntry(
        id: json['id']?.toString() ?? '',
        originalQuestionId: json['original_question_id']?.toString(),
        verifiedAnswerText: json['verified_answer_text'] as String? ?? '',
        verifierIds:
            (json['verifier_ids'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        subjectId: json['subject_id']?.toString(),
        subjectName: json['subject_name'] as String?,
        chapter: json['chapter'] as String?,
        references:
            (json['references'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        verifiedAt:
            DateTime.tryParse(json['verified_at']?.toString() ?? '') ??
            DateTime.now(),
        isPublic: json['is_public'] as bool? ?? true,
        language: json['language'] as String? ?? 'om',
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// QaDraft  (locally stored, not yet submitted)
// ─────────────────────────────────────────────────────────────────────────────

class QaDraft {
  final String id; // local UUID
  final String? studentId;
  final String questionText;
  final String? subjectId;
  final String? topic;
  final String? courseId;
  final String? voiceFilePath;
  final List<String> attachmentPaths;
  final DateTime createdAt;
  final bool isSyncing;
  final String? syncError;

  const QaDraft({
    required this.id,
    this.studentId,
    required this.questionText,
    this.subjectId,
    this.topic,
    this.courseId,
    this.voiceFilePath,
    this.attachmentPaths = const [],
    required this.createdAt,
    this.isSyncing = false,
    this.syncError,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'student_id': studentId,
    'question_text': questionText,
    'subject_id': subjectId,
    'topic': topic,
    'course_id': courseId,
    'voice_file_path': voiceFilePath,
    'attachment_paths': attachmentPaths,
    'created_at': createdAt.toIso8601String(),
    'is_syncing': isSyncing,
    'sync_error': syncError,
  };

  factory QaDraft.fromJson(Map<String, dynamic> json) => QaDraft(
    id: json['id'] as String? ?? '',
    studentId: json['student_id'] as String?,
    questionText: json['question_text'] as String? ?? '',
    subjectId: json['subject_id'] as String?,
    topic: json['topic'] as String?,
    courseId: json['course_id'] as String?,
    voiceFilePath: json['voice_file_path'] as String?,
    attachmentPaths:
        (json['attachment_paths'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const [],
    createdAt:
        DateTime.tryParse(json['created_at'] as String? ?? '') ??
        DateTime.now(),
    isSyncing: json['is_syncing'] as bool? ?? false,
    syncError: json['sync_error'] as String?,
  );

  static List<QaDraft> listFromJson(String raw) {
    if (raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => QaDraft.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static String listToJson(List<QaDraft> drafts) =>
      jsonEncode(drafts.map((d) => d.toJson()).toList());
}

// ─────────────────────────────────────────────────────────────────────────────
// QaComplaint
// ─────────────────────────────────────────────────────────────────────────────

class QaComplaint {
  final String id;
  final String questionId;
  final String reporterId;
  final String reason;
  final String? details;
  final String status; // 'open', 'reviewed', 'resolved'
  final DateTime createdAt;

  const QaComplaint({
    required this.id,
    required this.questionId,
    required this.reporterId,
    required this.reason,
    this.details,
    this.status = 'open',
    required this.createdAt,
  });

  factory QaComplaint.fromJson(Map<String, dynamic> json) => QaComplaint(
    id: json['id']?.toString() ?? '',
    questionId: json['question_id']?.toString() ?? '',
    reporterId: json['reporter_id']?.toString() ?? '',
    reason: json['reason'] as String? ?? '',
    details: json['details'] as String?,
    status: json['status'] as String? ?? 'open',
    createdAt:
        DateTime.tryParse(json['created_at']?.toString() ?? '') ??
        DateTime.now(),
  );
}
