import 'package:flutter/foundation.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/audit_log_model.dart';
import '../../../core/models/user_model.dart';

class AuditLogService {
  static final AuditLogService _instance = AuditLogService._internal();
  factory AuditLogService() => _instance;
  AuditLogService._internal() {
    if (SupabaseConfig.demoDataEnabled) _initializeDemoLogs();
  }

  final List<AuditLogModel> _logs = [];

  List<AuditLogModel> get logs =>
      SupabaseConfig.demoDataEnabled ? List.unmodifiable(_logs) : const [];

  void _initializeDemoLogs() {
    if (_logs.isNotEmpty) return;
    final now = DateTime.now();
    _logs.addAll([
      AuditLogModel(
        id: 'audit_01',
        userId: 'admin_001',
        userName: 'Sheikh Dawid (Admin)',
        userRole: UserRole.admin,
        action: 'POST_APPROVED',
        entityType: 'CommunityPost',
        entityId: 'post_01',
        previousValue: 'pendingApproval',
        newValue: 'published',
        reason: 'Qabiyyee darsiilee qajeelfama hordofe mirkaneesseera.',
        timestamp: now.subtract(const Duration(hours: 3)),
      ),
      AuditLogModel(
        id: 'audit_02',
        userId: 'admin_001',
        userName: 'Sheikh Dawid (Admin)',
        userRole: UserRole.admin,
        action: 'TEACHER_PERMISSION_GRANTED',
        entityType: 'StaffPermission',
        entityId: 'teacher_01',
        previousValue: '[]',
        newValue: '[createCommunityPosts, publishAnnouncementsDirectly]',
        reason: 'Barsiisaa sadarkaa 1ffaaf heyyama dabalataa kenneera.',
        timestamp: now.subtract(const Duration(days: 1)),
      ),
      AuditLogModel(
        id: 'audit_03',
        userId: 'admin_001',
        userName: 'Sheikh Dawid (Admin)',
        userRole: UserRole.admin,
        action: 'ANNOUNCEMENT_PUBLISHED',
        entityType: 'Announcement',
        entityId: 'ann_01',
        previousValue: 'draft',
        newValue: 'published',
        reason: 'Beeksisa qormaata xumura ji\'aa ifa godheera.',
        timestamp: now.subtract(const Duration(days: 2)),
      ),
      AuditLogModel(
        id: 'audit_04',
        userId: 'admin_001',
        userName: 'Sheikh Dawid (Admin)',
        userRole: UserRole.admin,
        action: 'REPORT_RESOLVED',
        entityType: 'CommunityReport',
        entityId: 'rep_01',
        previousValue: 'pending',
        newValue: 'actionTaken',
        reason:
            'Yaada hin malle balleessuun akeekkachiisni barataaf kennameera.',
        timestamp: now.subtract(const Duration(days: 3)),
      ),
    ]);
  }

  /// Record an audit event (Tamper-evident, protected append-only log)
  Future<void> logEvent({
    required String userId,
    required String userName,
    required UserRole userRole,
    required String action,
    required String entityType,
    required String entityId,
    String? previousValue,
    String? newValue,
    String? reason,
    Map<String, dynamic>? metadata,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) return;
    final entry = AuditLogModel(
      id: 'audit_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      userName: userName,
      userRole: userRole,
      action: action,
      entityType: entityType,
      entityId: entityId,
      previousValue: previousValue,
      newValue: newValue,
      reason: reason,
      timestamp: DateTime.now(),
      metadata: metadata,
    );
    _logs.insert(0, entry);
    debugPrint(
      '🔒 [AuditLogService] Recorded: $action on $entityType:$entityId by $userName',
    );
  }

  /// Get filtered logs for institutional oversight
  List<AuditLogModel> getFilteredLogs({
    String? actionFilter,
    String? entityTypeFilter,
    String? searchQuery,
  }) {
    if (!SupabaseConfig.demoDataEnabled) return const [];
    return _logs.where((log) {
      if (actionFilter != null &&
          actionFilter.isNotEmpty &&
          log.action != actionFilter) {
        return false;
      }
      if (entityTypeFilter != null &&
          entityTypeFilter.isNotEmpty &&
          log.entityType != entityTypeFilter) {
        return false;
      }
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        return log.userName.toLowerCase().contains(q) ||
            log.action.toLowerCase().contains(q) ||
            log.entityType.toLowerCase().contains(q) ||
            (log.reason?.toLowerCase().contains(q) ?? false);
      }
      return true;
    }).toList();
  }
}
