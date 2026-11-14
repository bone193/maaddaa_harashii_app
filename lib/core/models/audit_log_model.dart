import 'user_model.dart';

class AuditLogModel {
  final String id;
  final String userId;
  final String userName;
  final UserRole userRole;
  final String action;
  final String entityType;
  final String entityId;
  final String? previousValue;
  final String? newValue;
  final String? reason;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  const AuditLogModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.action,
    required this.entityType,
    required this.entityId,
    this.previousValue,
    this.newValue,
    this.reason,
    required this.timestamp,
    this.metadata,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'user_name': userName,
        'user_role': userRole.name,
        'action': action,
        'entity_type': entityType,
        'entity_id': entityId,
        'previous_value': previousValue,
        'new_value': newValue,
        'reason': reason,
        'timestamp': timestamp.toIso8601String(),
        'metadata': metadata,
      };

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    return AuditLogModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      userName: json['user_name'] as String? ?? '',
      userRole: UserRole.values.firstWhere(
        (e) => e.name == json['user_role'],
        orElse: () => UserRole.admin,
      ),
      action: json['action'] as String? ?? '',
      entityType: json['entity_type'] as String? ?? '',
      entityId: json['entity_id']?.toString() ?? '',
      previousValue: json['previous_value'] as String?,
      newValue: json['new_value'] as String?,
      reason: json['reason'] as String?,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }
}
