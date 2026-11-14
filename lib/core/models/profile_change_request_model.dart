enum ChangeRequestType {
  kebeleVillage,
  fullName,
  phoneNumber,
  academicLevel,
}

enum ChangeRequestStatus {
  pending,
  approved,
  rejected,
}

class ProfileChangeRequestModel {
  final String id;
  final String studentId;
  final String studentName;
  final ChangeRequestType requestType;
  final String? oldKebeleId;
  final String? oldKebeleName;
  final String? newKebeleId;
  final String? newKebeleName;
  final String? oldVillageId;
  final String? oldVillageName;
  final String? newVillageId;
  final String? newVillageName;
  final String? requestedValue;
  final String reason;
  final ChangeRequestStatus status;
  final String? adminNotes;
  final DateTime createdAt;
  final DateTime? reviewedAt;

  const ProfileChangeRequestModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.requestType,
    this.oldKebeleId,
    this.oldKebeleName,
    this.newKebeleId,
    this.newKebeleName,
    this.oldVillageId,
    this.oldVillageName,
    this.newVillageId,
    this.newVillageName,
    this.requestedValue,
    required this.reason,
    this.status = ChangeRequestStatus.pending,
    this.adminNotes,
    required this.createdAt,
    this.reviewedAt,
  });

  bool get isPending => status == ChangeRequestStatus.pending;
  bool get isApproved => status == ChangeRequestStatus.approved;
  bool get isRejected => status == ChangeRequestStatus.rejected;

  ProfileChangeRequestModel copyWith({
    String? id,
    String? studentId,
    String? studentName,
    ChangeRequestType? requestType,
    String? oldKebeleId,
    String? oldKebeleName,
    String? newKebeleId,
    String? newKebeleName,
    String? oldVillageId,
    String? oldVillageName,
    String? newVillageId,
    String? newVillageName,
    String? requestedValue,
    String? reason,
    ChangeRequestStatus? status,
    String? adminNotes,
    DateTime? createdAt,
    DateTime? reviewedAt,
  }) {
    return ProfileChangeRequestModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      requestType: requestType ?? this.requestType,
      oldKebeleId: oldKebeleId ?? this.oldKebeleId,
      oldKebeleName: oldKebeleName ?? this.oldKebeleName,
      newKebeleId: newKebeleId ?? this.newKebeleId,
      newKebeleName: newKebeleName ?? this.newKebeleName,
      oldVillageId: oldVillageId ?? this.oldVillageId,
      oldVillageName: oldVillageName ?? this.oldVillageName,
      newVillageId: newVillageId ?? this.newVillageId,
      newVillageName: newVillageName ?? this.newVillageName,
      requestedValue: requestedValue ?? this.requestedValue,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      adminNotes: adminNotes ?? this.adminNotes,
      createdAt: createdAt ?? this.createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }

  factory ProfileChangeRequestModel.fromJson(Map<String, dynamic> json) {
    return ProfileChangeRequestModel(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      studentName: json['student_name'] as String? ?? 'Barataa',
      requestType: ChangeRequestType.values.firstWhere(
        (e) => e.name == json['request_type'],
        orElse: () => ChangeRequestType.kebeleVillage,
      ),
      oldKebeleId: json['old_kebele_id']?.toString(),
      oldKebeleName: json['old_kebele_name'] as String?,
      newKebeleId: json['new_kebele_id']?.toString(),
      newKebeleName: json['new_kebele_name'] as String?,
      oldVillageId: json['old_village_id']?.toString(),
      oldVillageName: json['old_village_name'] as String?,
      newVillageId: json['new_village_id']?.toString(),
      newVillageName: json['new_village_name'] as String?,
      requestedValue: json['requested_value'] as String?,
      reason: json['reason'] as String? ?? '',
      status: ChangeRequestStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ChangeRequestStatus.pending,
      ),
      adminNotes: json['admin_notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.tryParse(json['reviewed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'student_name': studentName,
      'request_type': requestType.name,
      'old_kebele_id': oldKebeleId,
      'old_kebele_name': oldKebeleName,
      'new_kebele_id': newKebeleId,
      'new_kebele_name': newKebeleName,
      'old_village_id': oldVillageId,
      'old_village_name': oldVillageName,
      'new_village_id': newVillageId,
      'new_village_name': newVillageName,
      'requested_value': requestedValue,
      'reason': reason,
      'status': status.name,
      'admin_notes': adminNotes,
      'created_at': createdAt.toIso8601String(),
      if (reviewedAt != null) 'reviewed_at': reviewedAt!.toIso8601String(),
    };
  }
}
