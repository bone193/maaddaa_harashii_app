import 'content_block_model.dart';

enum LessonContentType {
  pdf,
  text,
  image,
  audio,
  video,
  externalLink;

  static LessonContentType fromString(String? type) {
    switch (type?.toLowerCase()) {
      case 'pdf':
        return LessonContentType.pdf;
      case 'text':
        return LessonContentType.text;
      case 'image':
        return LessonContentType.image;
      case 'audio':
        return LessonContentType.audio;
      case 'video':
        return LessonContentType.video;
      case 'external_link':
      case 'externallink':
      case 'link':
        return LessonContentType.externalLink;
      default:
        return LessonContentType.audio;
    }
  }

  String toDbString() {
    switch (this) {
      case LessonContentType.pdf:
        return 'pdf';
      case LessonContentType.text:
        return 'text';
      case LessonContentType.image:
        return 'image';
      case LessonContentType.audio:
        return 'audio';
      case LessonContentType.video:
        return 'video';
      case LessonContentType.externalLink:
        return 'external_link';
    }
  }
}

enum PublicationStatus {
  draft,
  published,
  archived;

  static PublicationStatus fromString(String? status) {
    switch (status?.toLowerCase()) {
      case 'draft':
        return PublicationStatus.draft;
      case 'archived':
        return PublicationStatus.archived;
      default:
        return PublicationStatus.published;
    }
  }

  String toDbString() => name;
}

enum LessonAccessLevel {
  publicFree,
  authenticatedFree,
  subscriptionRequired;

  static LessonAccessLevel fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'public_free':
        return LessonAccessLevel.publicFree;
      case 'authenticated_free':
        return LessonAccessLevel.authenticatedFree;
      case 'subscription_required':
      default:
        return LessonAccessLevel.subscriptionRequired;
    }
  }

  String toDbString() {
    switch (this) {
      case LessonAccessLevel.publicFree:
        return 'public_free';
      case LessonAccessLevel.authenticatedFree:
        return 'authenticated_free';
      case LessonAccessLevel.subscriptionRequired:
        return 'subscription_required';
    }
  }
}

enum DownloadStatus { notDownloaded, downloading, downloaded, failed }

class LessonModel {
  final String id;
  final String courseId;
  final String title;
  final String description;
  final int monthNumber;
  final int lessonNumber;
  final LessonContentType contentType;
  final String? contentText;
  final String? storagePath;
  final String? externalUrl;
  final String duration;
  final PublicationStatus publicationStatus;
  final LessonAccessLevel accessLevel;
  final DateTime? publishedAt;
  final bool isDownloaded;
  final String? localAudioPath;
  final bool isLocked;

  /// True only after the secure lesson RPC has returned the protected payload.
  /// This is a UI state marker, never the database authorization boundary.
  final bool isAuthorized;

  // Multi-Resource extensions (Master Implementation Prompt Section 6 & 7)
  final bool hasText;
  final bool hasPdf;
  final bool hasAudio;
  final bool hasVideo;
  final List<ContentBlockModel> textBlocks;
  final String? pdfStorageUrl;
  final int? pdfPageCount;
  final String? pdfFileSize;
  final String? audioStorageUrl;
  final String? audioFileSize;
  final String? videoStorageUrl;
  final String? videoDuration;
  final String? videoFileSize;
  final bool isCompleted;
  final DateTime? completedAt;
  final DownloadStatus downloadStatus;
  final double downloadProgress;
  final Map<String, String>? localizedTitles;
  final Map<String, String>? localizedDescriptions;

  bool hasContentForLanguage(String langCode) {
    if (langCode == 'om') return true;
    return localizedTitles != null && localizedTitles!.containsKey(langCode);
  }

  String getLocalizedTitle(String langCode) {
    if (localizedTitles != null && localizedTitles!.containsKey(langCode)) {
      return localizedTitles![langCode]!;
    }
    return title;
  }

  String getLocalizedDescription(String langCode) {
    if (localizedDescriptions != null &&
        localizedDescriptions!.containsKey(langCode)) {
      return localizedDescriptions![langCode]!;
    }
    return description;
  }

  // Backward compatibility getters
  /// Returns only a server-provided media source. There is deliberately no
  /// client-generated fallback URL because it could bypass lesson
  /// authorization for an otherwise protected lesson.
  String? get audioUrl => audioStorageUrl ?? storagePath ?? externalUrl;

  String? get pdfUrl =>
      pdfStorageUrl ??
      (contentType == LessonContentType.pdf
          ? (storagePath ?? externalUrl)
          : null);

  String? get videoUrl =>
      videoStorageUrl ??
      (contentType == LessonContentType.video
          ? (storagePath ?? externalUrl)
          : null);

  LessonModel({
    required this.id,
    required this.courseId,
    required this.title,
    required this.description,
    this.monthNumber = 1,
    required this.lessonNumber,
    this.contentType = LessonContentType.audio,
    this.contentText,
    this.storagePath,
    this.externalUrl,
    required this.duration,
    this.publicationStatus = PublicationStatus.published,
    this.accessLevel = LessonAccessLevel.subscriptionRequired,
    this.publishedAt,
    this.isDownloaded = false,
    this.localAudioPath,
    this.isLocked = false,
    this.isAuthorized = false,
    bool? hasText,
    bool? hasPdf,
    bool? hasAudio,
    bool? hasVideo,
    this.textBlocks = const [],
    this.pdfStorageUrl,
    this.pdfPageCount,
    this.pdfFileSize,
    this.audioStorageUrl,
    this.audioFileSize,
    this.videoStorageUrl,
    this.videoDuration,
    this.videoFileSize,
    this.isCompleted = false,
    this.completedAt,
    this.downloadStatus = DownloadStatus.notDownloaded,
    this.downloadProgress = 0.0,
    this.localizedTitles,
    this.localizedDescriptions,
  }) : hasText =
           hasText ??
           (contentText != null && contentText.isNotEmpty ||
               textBlocks.isNotEmpty ||
               contentType == LessonContentType.text),
       hasPdf =
           hasPdf ??
           (pdfStorageUrl != null || contentType == LessonContentType.pdf),
       hasAudio =
           hasAudio ??
           (audioStorageUrl != null || contentType == LessonContentType.audio),
       hasVideo =
           hasVideo ??
           (videoStorageUrl != null || contentType == LessonContentType.video);

  LessonModel copyWith({
    String? id,
    String? courseId,
    String? title,
    String? description,
    int? monthNumber,
    int? lessonNumber,
    LessonContentType? contentType,
    String? contentText,
    String? storagePath,
    String? externalUrl,
    String? duration,
    PublicationStatus? publicationStatus,
    LessonAccessLevel? accessLevel,
    DateTime? publishedAt,
    bool? isDownloaded,
    String? localAudioPath,
    bool? isLocked,
    bool? isAuthorized,
    bool clearProtectedContent = false,
    bool? hasText,
    bool? hasPdf,
    bool? hasAudio,
    bool? hasVideo,
    List<ContentBlockModel>? textBlocks,
    String? pdfStorageUrl,
    int? pdfPageCount,
    String? pdfFileSize,
    String? audioStorageUrl,
    String? audioFileSize,
    String? videoStorageUrl,
    String? videoDuration,
    String? videoFileSize,
    bool? isCompleted,
    DateTime? completedAt,
    DownloadStatus? downloadStatus,
    double? downloadProgress,
  }) {
    return LessonModel(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      title: title ?? this.title,
      description: description ?? this.description,
      monthNumber: monthNumber ?? this.monthNumber,
      lessonNumber: lessonNumber ?? this.lessonNumber,
      contentType: contentType ?? this.contentType,
      contentText: clearProtectedContent
          ? null
          : (contentText ?? this.contentText),
      storagePath: clearProtectedContent
          ? null
          : (storagePath ?? this.storagePath),
      externalUrl: clearProtectedContent
          ? null
          : (externalUrl ?? this.externalUrl),
      duration: duration ?? this.duration,
      publicationStatus: publicationStatus ?? this.publicationStatus,
      accessLevel: accessLevel ?? this.accessLevel,
      publishedAt: publishedAt ?? this.publishedAt,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      localAudioPath: localAudioPath ?? this.localAudioPath,
      isLocked: isLocked ?? this.isLocked,
      isAuthorized: clearProtectedContent
          ? false
          : (isAuthorized ?? this.isAuthorized),
      hasText: hasText ?? this.hasText,
      hasPdf: hasPdf ?? this.hasPdf,
      hasAudio: hasAudio ?? this.hasAudio,
      hasVideo: hasVideo ?? this.hasVideo,
      textBlocks: textBlocks ?? this.textBlocks,
      pdfStorageUrl: pdfStorageUrl ?? this.pdfStorageUrl,
      pdfPageCount: pdfPageCount ?? this.pdfPageCount,
      pdfFileSize: pdfFileSize ?? this.pdfFileSize,
      audioStorageUrl: audioStorageUrl ?? this.audioStorageUrl,
      audioFileSize: audioFileSize ?? this.audioFileSize,
      videoStorageUrl: videoStorageUrl ?? this.videoStorageUrl,
      videoDuration: videoDuration ?? this.videoDuration,
      videoFileSize: videoFileSize ?? this.videoFileSize,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      downloadStatus: downloadStatus ?? this.downloadStatus,
      downloadProgress: downloadProgress ?? this.downloadProgress,
    );
  }

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    final cType = LessonContentType.fromString(
      json['content_type'] as String? ??
          (json['pdfUrl'] != null ? 'pdf' : 'audio'),
    );

    return LessonModel(
      id: json['id']?.toString() ?? '',
      courseId:
          json['course_id']?.toString() ?? json['courseId']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      monthNumber: (json['month_number'] as num?)?.toInt() ?? 1,
      lessonNumber:
          (json['lesson_number'] as num?)?.toInt() ??
          (json['lessonNumber'] as num?)?.toInt() ??
          1,
      contentType: cType,
      contentText: json['content_text'] as String?,
      storagePath:
          json['storage_path'] as String? ?? json['audioUrl'] as String?,
      externalUrl: json['external_url'] as String?,
      duration: json['duration'] as String? ?? '00:00',
      publicationStatus: PublicationStatus.fromString(
        json['publication_status'] as String?,
      ),
      accessLevel: LessonAccessLevel.fromString(
        json['access_level'] as String?,
      ),
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'] as String)
          : null,
      isDownloaded: json['isDownloaded'] as bool? ?? false,
      localAudioPath: json['localAudioPath'] as String?,
      isLocked: json['is_locked'] as bool? ?? false,
      hasText: json['has_text'] as bool?,
      hasPdf: json['has_pdf'] as bool?,
      hasAudio: json['has_audio'] as bool?,
      hasVideo: json['has_video'] as bool?,
      textBlocks:
          (json['text_blocks'] as List<dynamic>?)
              ?.map(
                (b) => ContentBlockModel.fromJson(b as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      pdfStorageUrl:
          json['pdf_storage_url'] as String? ?? json['pdfUrl'] as String?,
      pdfPageCount: (json['pdf_page_count'] as num?)?.toInt(),
      pdfFileSize: json['pdf_file_size'] as String?,
      audioStorageUrl:
          json['audio_storage_url'] as String? ?? json['audioUrl'] as String?,
      audioFileSize: json['audio_file_size'] as String?,
      videoStorageUrl:
          json['video_storage_url'] as String? ?? json['videoUrl'] as String?,
      videoDuration: json['video_duration'] as String?,
      videoFileSize: json['video_file_size'] as String?,
      isCompleted: json['is_completed'] as bool? ?? false,
      completedAt: json['completed_at'] != null
          ? DateTime.tryParse(json['completed_at'] as String)
          : null,
      downloadStatus: DownloadStatus.values.firstWhere(
        (e) => e.name == json['download_status'],
        orElse: () => (json['isDownloaded'] == true
            ? DownloadStatus.downloaded
            : DownloadStatus.notDownloaded),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_id': courseId,
      'title': title,
      'description': description,
      'month_number': monthNumber,
      'lesson_number': lessonNumber,
      'content_type': contentType.toDbString(),
      if (contentText != null) 'content_text': contentText,
      if (storagePath != null) 'storage_path': storagePath,
      if (externalUrl != null) 'external_url': externalUrl,
      'duration': duration,
      'publication_status': publicationStatus.toDbString(),
      'access_level': accessLevel.toDbString(),
      if (publishedAt != null) 'published_at': publishedAt!.toIso8601String(),
      'isDownloaded': isDownloaded,
      if (localAudioPath != null) 'localAudioPath': localAudioPath,
      'is_locked': isLocked,
      'has_text': hasText,
      'has_pdf': hasPdf,
      'has_audio': hasAudio,
      'has_video': hasVideo,
      if (textBlocks.isNotEmpty)
        'text_blocks': textBlocks.map((b) => b.toJson()).toList(),
      if (pdfStorageUrl != null) 'pdf_storage_url': pdfStorageUrl,
      if (pdfPageCount != null) 'pdf_page_count': pdfPageCount,
      if (pdfFileSize != null) 'pdf_file_size': pdfFileSize,
      if (audioStorageUrl != null) 'audio_storage_url': audioStorageUrl,
      if (audioFileSize != null) 'audio_file_size': audioFileSize,
      if (videoStorageUrl != null) 'video_storage_url': videoStorageUrl,
      if (videoDuration != null) 'video_duration': videoDuration,
      if (videoFileSize != null) 'video_file_size': videoFileSize,
      'is_completed': isCompleted,
      if (completedAt != null) 'completed_at': completedAt!.toIso8601String(),
      'download_status': downloadStatus.name,
    };
  }
}
