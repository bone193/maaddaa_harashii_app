class AnnouncementReadRecord {
  final String id;
  final String announcementId;
  final String studentId;
  final String studentName;
  final String? studentPhoneNumber;
  final String? academicLevelName;
  final DateTime readAt;
  final bool isAcknowledged;
  final DateTime? acknowledgedAt;

  const AnnouncementReadRecord({
    required this.id,
    required this.announcementId,
    required this.studentId,
    required this.studentName,
    this.studentPhoneNumber,
    this.academicLevelName,
    required this.readAt,
    this.isAcknowledged = false,
    this.acknowledgedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'announcement_id': announcementId,
        'student_id': studentId,
        'student_name': studentName,
        'student_phone_number': studentPhoneNumber,
        'academic_level_name': academicLevelName,
        'read_at': readAt.toIso8601String(),
        'is_acknowledged': isAcknowledged,
        if (acknowledgedAt != null)
          'acknowledged_at': acknowledgedAt!.toIso8601String(),
      };

  factory AnnouncementReadRecord.fromJson(Map<String, dynamic> json) {
    return AnnouncementReadRecord(
      id: json['id']?.toString() ?? '',
      announcementId: json['announcement_id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      studentName: json['student_name'] as String? ?? '',
      studentPhoneNumber: json['student_phone_number'] as String?,
      academicLevelName: json['academic_level_name'] as String?,
      readAt: json['read_at'] != null
          ? DateTime.tryParse(json['read_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      isAcknowledged: json['is_acknowledged'] as bool? ?? false,
      acknowledgedAt: json['acknowledged_at'] != null
          ? DateTime.tryParse(json['acknowledged_at'] as String)
          : null,
    );
  }
}
