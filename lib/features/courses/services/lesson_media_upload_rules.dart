import '../../../core/models/lesson_model.dart';

class LessonMediaUploadRules {
  LessonMediaUploadRules._();

  static const int maxFileSizeBytes = 50 * 1024 * 1024; // 50 MB

  static bool isFileSizeValid(int byteLength) =>
      byteLength > 0 && byteLength <= maxFileSizeBytes;

  static const Map<LessonContentType, List<String>> _extensions = {
    LessonContentType.pdf: ['pdf'],
    LessonContentType.audio: ['mp3', 'm4a', 'wav', 'aac'],
    LessonContentType.video: ['mp4', 'mov', 'mkv'],
    LessonContentType.image: ['jpg', 'jpeg', 'png', 'webp'],
  };

  static const Map<String, String> _mimeTypes = {
    'pdf': 'application/pdf',
    'mp3': 'audio/mpeg',
    'm4a': 'audio/mp4',
    'wav': 'audio/wav',
    'aac': 'audio/aac',
    'mp4': 'video/mp4',
    'mov': 'video/quicktime',
    'mkv': 'video/x-matroska',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  static bool requiresUploadedFile(LessonContentType type) =>
      _extensions.containsKey(type);

  static List<String> allowedExtensions(LessonContentType type) =>
      _extensions[type] ?? const [];

  static String? contentTypeForFileName(String fileName) {
    final baseName = fileName.split(RegExp(r'[\\/]')).last;
    final dot = baseName.lastIndexOf('.');
    if (dot < 0 || dot == baseName.length - 1) return null;
    return _mimeTypes[baseName.substring(dot + 1).toLowerCase()];
  }

  static bool fileMatchesType(LessonContentType type, String fileName) {
    if (!requiresUploadedFile(type)) return true;
    final contentType = contentTypeForFileName(fileName);
    if (contentType == null) return false;
    final extension = fileName
        .split(RegExp(r'[\\/]'))
        .last
        .split('.')
        .last
        .toLowerCase();
    return allowedExtensions(type).contains(extension);
  }
}
