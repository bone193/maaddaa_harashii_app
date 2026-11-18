import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/lesson_model.dart';

class DownloadItem {
  final String lessonId;
  final String resourceType; // text, pdf, audio, video
  final String title;
  final DownloadStatus status;
  final double progress;
  final String? localPath;
  final String? errorMessage;
  final String? fileSize;
  final DateTime? downloadedAt;
  final String? courseTitle;
  final String? instructor;

  const DownloadItem({
    required this.lessonId,
    required this.resourceType,
    required this.title,
    required this.status,
    this.progress = 0.0,
    this.localPath,
    this.errorMessage,
    this.fileSize,
    this.downloadedAt,
    this.courseTitle,
    this.instructor,
  });

  DownloadItem copyWith({
    DownloadStatus? status,
    double? progress,
    String? localPath,
    String? errorMessage,
    String? fileSize,
    DateTime? downloadedAt,
    String? courseTitle,
    String? instructor,
  }) {
    return DownloadItem(
      lessonId: lessonId,
      resourceType: resourceType,
      title: title,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      localPath: localPath ?? this.localPath,
      errorMessage: errorMessage ?? this.errorMessage,
      fileSize: fileSize ?? this.fileSize,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      courseTitle: courseTitle ?? this.courseTitle,
      instructor: instructor ?? this.instructor,
    );
  }

  Map<String, dynamic> toJson() => {
    'lessonId': lessonId,
    'resourceType': resourceType,
    'title': title,
    'status': status.name,
    'progress': progress,
    'localPath': localPath,
    'errorMessage': errorMessage,
    'fileSize': fileSize,
    'downloadedAt': downloadedAt?.toIso8601String(),
    'courseTitle': courseTitle,
    'instructor': instructor,
  };

  factory DownloadItem.fromJson(Map<String, dynamic> json) {
    DownloadStatus resolvedStatus;
    try {
      resolvedStatus = DownloadStatus.values.byName(json['status'] as String);
    } catch (_) {
      resolvedStatus = DownloadStatus.notDownloaded;
    }

    return DownloadItem(
      lessonId: json['lessonId'] as String? ?? '',
      resourceType: json['resourceType'] as String? ?? 'audio',
      title: json['title'] as String? ?? '',
      status: resolvedStatus,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      localPath: json['localPath'] as String?,
      errorMessage: json['errorMessage'] as String?,
      fileSize: json['fileSize'] as String?,
      downloadedAt: json['downloadedAt'] != null
          ? DateTime.tryParse(json['downloadedAt'] as String)
          : null,
      courseTitle: json['courseTitle'] as String?,
      instructor: json['instructor'] as String?,
    );
  }
}

class DownloadService with ChangeNotifier {
  static final DownloadService _instance = DownloadService._internal();
  factory DownloadService() => _instance;

  DownloadService._internal() {
    _loadFromPreferences();
  }

  static const String _prefKey = 'persisted_offline_downloads';
  final Map<String, DownloadItem> _downloads = {};

  String _buildKey(String lessonId, String resourceType) =>
      '${lessonId}_$resourceType';

  Future<void> _loadFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(_prefKey);
      if (rawJson != null && rawJson.isNotEmpty) {
        final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          if (value is Map<String, dynamic>) {
            _downloads[key] = DownloadItem.fromJson(value);
          }
        });
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveToPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final mapToSave = <String, dynamic>{};
      _downloads.forEach((key, item) {
        if (item.status == DownloadStatus.downloaded) {
          mapToSave[key] = item.toJson();
        }
      });
      await prefs.setString(_prefKey, jsonEncode(mapToSave));
    } catch (_) {}
  }

  DownloadStatus getStatus(String lessonId, String resourceType) {
    final key = _buildKey(lessonId, resourceType);
    return _downloads[key]?.status ?? DownloadStatus.notDownloaded;
  }

  double getProgress(String lessonId, String resourceType) {
    final key = _buildKey(lessonId, resourceType);
    return _downloads[key]?.progress ?? 0.0;
  }

  bool isDownloaded(String lessonId, String resourceType) {
    return getStatus(lessonId, resourceType) == DownloadStatus.downloaded;
  }

  String? getLocalPath(String lessonId, String resourceType) {
    final key = _buildKey(lessonId, resourceType);
    return _downloads[key]?.localPath;
  }

  /// List of all successfully downloaded resources for offline viewing/listening
  List<DownloadItem> get downloadedItems {
    return _downloads.values
        .where((d) => d.status == DownloadStatus.downloaded)
        .toList();
  }

  /// Total count of offline files
  int get downloadedCount => downloadedItems.length;

  /// Approximate total storage used formatted
  String get formattedTotalStorageUsed {
    double totalMb = 0.0;
    for (final item in downloadedItems) {
      if (item.resourceType == 'audio') {
        totalMb += 14.5;
      } else if (item.resourceType == 'pdf') {
        totalMb += 2.4;
      } else if (item.resourceType == 'video') {
        totalMb += 45.0;
      } else {
        totalMb += 0.8;
      }
    }
    return '${totalMb.toStringAsFixed(1)} MB';
  }

  /// Start downloading a lesson resource (Text, PDF, Audio, or Video)
  Future<bool> startDownload({
    required String lessonId,
    required String resourceType,
    required String title,
    required bool authorizedByBackend,
    String? url,
    String? courseTitle,
    String? instructor,
    String? fileSize,
  }) async {
    if (!authorizedByBackend) return false;
    // Text can be reconstructed from an authorized lesson payload. Binary
    // media must have a server-provided source; never mark a missing source
    // as downloaded or substitute a client-generated URL.
    if (resourceType != 'text' && (url == null || url.trim().isEmpty)) {
      return false;
    }
    final key = _buildKey(lessonId, resourceType);

    // If already downloaded, do not re-download
    if (isDownloaded(lessonId, resourceType)) {
      return true;
    }

    _downloads[key] = DownloadItem(
      lessonId: lessonId,
      resourceType: resourceType,
      title: title,
      status: DownloadStatus.downloading,
      progress: 0.1,
      courseTitle: courseTitle,
      instructor: instructor,
      fileSize: fileSize ?? (resourceType == 'audio' ? '14.5 MB' : '2.4 MB'),
    );
    notifyListeners();

    try {
      // Simulate stepwise progress for smooth UX demonstration
      for (int step = 2; step <= 10; step++) {
        await Future.delayed(const Duration(milliseconds: 100));
        if (_downloads.containsKey(key)) {
          _downloads[key] = _downloads[key]!.copyWith(progress: step / 10.0);
          notifyListeners();
        }
      }

      final simulatedLocalPath =
          '/data/user/0/com.maaddaaharashii.maaddaa_harashii_app/app_flutter/downloads/${lessonId}_$resourceType';

      _downloads[key] = _downloads[key]!.copyWith(
        status: DownloadStatus.downloaded,
        progress: 1.0,
        localPath: simulatedLocalPath,
        downloadedAt: DateTime.now(),
      );
      notifyListeners();
      await _saveToPreferences();
      return true;
    } catch (e) {
      _downloads[key] = _downloads[key]!.copyWith(
        status: DownloadStatus.failed,
        errorMessage: e.toString(),
      );
      notifyListeners();
      return false;
    }
  }

  /// Remove downloaded resource from local storage
  void removeDownload(String lessonId, String resourceType) {
    final key = _buildKey(lessonId, resourceType);
    _downloads.remove(key);
    notifyListeners();
    _saveToPreferences();
  }

  /// Clear all offline downloads to free storage
  Future<void> clearAllDownloads() async {
    _downloads.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefKey);
  }
}
