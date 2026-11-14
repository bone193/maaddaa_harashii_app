import '../../../core/models/project_support_models.dart';
import 'project_support_service.dart';

class ProjectSupportBackupService {
  static final ProjectSupportBackupService _instance =
      ProjectSupportBackupService._internal();
  factory ProjectSupportBackupService() => _instance;
  ProjectSupportBackupService._internal() {
    _createInitialBackup();
  }

  final ProjectSupportService _supportService = ProjectSupportService();
  final List<SupportBackupVersionModel> _backups = [];

  List<SupportBackupVersionModel> get backups => List.unmodifiable(_backups);

  void _createInitialBackup() {
    if (_backups.isNotEmpty) return;
    _backups.add(
      SupportBackupVersionModel(
        versionId: 'v1.0.0-initial',
        timestamp: DateTime.now().subtract(const Duration(days: 7)),
        creatorName: 'Qopheessaa Pirojektii',
        changeSummary: 'Qophii wixinee bu\'uuraa kan fuula deeggarsa pirojektii dhuunfaa.',
        snapshotData: _supportService.exportStateSnapshot(),
      ),
    );
  }

  /// Create a new backup snapshot
  Future<SupportBackupVersionModel> createBackup({
    required String creatorName,
    required String changeSummary,
  }) async {
    final newBackup = SupportBackupVersionModel(
      versionId: 'v1.0.${_backups.length + 1}-${DateTime.now().millisecondsSinceEpoch % 1000}',
      timestamp: DateTime.now(),
      creatorName: creatorName,
      changeSummary: changeSummary.trim(),
      snapshotData: _supportService.exportStateSnapshot(),
    );

    _backups.insert(0, newBackup);
    return newBackup;
  }

  /// Restore state from a previous backup version
  Future<bool> restoreVersion(String versionId) async {
    final idx = _backups.indexWhere((b) => b.versionId == versionId);
    if (idx == -1) return false;

    final target = _backups[idx];
    _supportService.restoreFromSnapshot(target.snapshotData);
    return true;
  }
}
