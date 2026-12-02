import 'notification_preferences_model.dart';

class StudentProfileModel {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String? gender;
  final String studentIdNumber;
  final String? avatarPreset;
  final String? profilePhotoUrl;
  final String accountStatus; // Active, Pending, Suspended
  final String preferredLanguage; // om, am, ar, en
  final String? academicLevelId;
  final String? academicYearId;
  final String? kebeleId;
  final String? villageId;
  final String role;
  final NotificationPreferences notificationPreferences;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Optional joined names for display
  final String? kebeleName;
  final String? villageName;
  final String? academicLevelName;
  final String? academicYearName;

  const StudentProfileModel({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.gender,
    this.studentIdNumber = 'MH-2026-0001',
    this.avatarPreset,
    this.profilePhotoUrl,
    this.accountStatus = 'Active',
    this.preferredLanguage = 'om',
    this.academicLevelId,
    this.academicYearId,
    this.kebeleId,
    this.villageId,
    this.role = 'student',
    this.notificationPreferences = const NotificationPreferences(),
    this.createdAt,
    this.updatedAt,
    this.kebeleName,
    this.villageName,
    this.academicLevelName,
    this.academicYearName,
  });

  /// Automatically generates standard Student ID format: MH-YYYY-NNNN
  static String generateStudentId(int registrationYear, int sequenceNumber) {
    final seqFormatted = sequenceNumber.toString().padLeft(4, '0');
    return 'MH-$registrationYear-$seqFormatted';
  }

  bool get isActive => accountStatus.toLowerCase() == 'active';
  bool get isPending => accountStatus.toLowerCase() == 'pending';
  bool get isSuspended => accountStatus.toLowerCase() == 'suspended';

  /// Calculates dynamic profile completion percentage from actual fields
  int get completionPercentage {
    int completed = 0;
    const int total = 6;

    if (fullName.trim().isNotEmpty) completed++;
    if (phoneNumber.trim().isNotEmpty) completed++;
    if ((profilePhotoUrl != null && profilePhotoUrl!.trim().isNotEmpty) ||
        (avatarPreset != null && avatarPreset!.trim().isNotEmpty)) {
      completed++;
    }
    if ((kebeleName != null && kebeleName!.trim().isNotEmpty) ||
        (kebeleId != null && kebeleId!.trim().isNotEmpty)) {
      completed++;
    }
    if ((villageName != null && villageName!.trim().isNotEmpty) ||
        (villageId != null && villageId!.trim().isNotEmpty)) {
      completed++;
    }
    if ((academicLevelName != null && academicLevelName!.trim().isNotEmpty) ||
        (academicLevelId != null && academicLevelId!.trim().isNotEmpty)) {
      completed++;
    }

    return ((completed / total) * 100).round();
  }

  /// Returns list of missing profile field labels
  List<String> get missingFields {
    final list = <String>[];
    if (fullName.trim().isEmpty) list.add('Maqaa Guutuu');
    if (phoneNumber.trim().isEmpty) list.add('Lakkoofsa Bilbilaa');
    if ((profilePhotoUrl == null || profilePhotoUrl!.trim().isEmpty) &&
        (avatarPreset == null || avatarPreset!.trim().isEmpty)) {
      list.add('Suuraa / Mallattoo');
    }
    if ((kebeleName == null || kebeleName!.trim().isEmpty) &&
        (kebeleId == null || kebeleId!.trim().isEmpty)) {
      list.add('Ganda (Kebele)');
    }
    if ((villageName == null || villageName!.trim().isEmpty) &&
        (villageId == null || villageId!.trim().isEmpty)) {
      list.add('Mandhee (Village)');
    }
    if ((academicLevelName == null || academicLevelName!.trim().isEmpty) &&
        (academicLevelId == null || academicLevelId!.trim().isEmpty)) {
      list.add('Sadarkaa Barnootaa');
    }
    return list;
  }

  bool get isProfileComplete => completionPercentage >= 100;

  StudentProfileModel copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    String? gender,
    String? studentIdNumber,
    String? avatarPreset,
    String? profilePhotoUrl,
    String? accountStatus,
    String? preferredLanguage,
    String? academicLevelId,
    String? academicYearId,
    String? kebeleId,
    String? villageId,
    String? role,
    NotificationPreferences? notificationPreferences,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? kebeleName,
    String? villageName,
    String? academicLevelName,
    String? academicYearName,
  }) {
    return StudentProfileModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      gender: gender ?? this.gender,
      studentIdNumber: studentIdNumber ?? this.studentIdNumber,
      avatarPreset: avatarPreset ?? this.avatarPreset,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      accountStatus: accountStatus ?? this.accountStatus,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      academicLevelId: academicLevelId ?? this.academicLevelId,
      academicYearId: academicYearId ?? this.academicYearId,
      kebeleId: kebeleId ?? this.kebeleId,
      villageId: villageId ?? this.villageId,
      role: role ?? this.role,
      notificationPreferences:
          notificationPreferences ?? this.notificationPreferences,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      kebeleName: kebeleName ?? this.kebeleName,
      villageName: villageName ?? this.villageName,
      academicLevelName: academicLevelName ?? this.academicLevelName,
      academicYearName: academicYearName ?? this.academicYearName,
    );
  }

  factory StudentProfileModel.fromJson(Map<String, dynamic> json) {
    return StudentProfileModel(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      gender: json['gender'] as String?,
      studentIdNumber:
          json['student_id_number'] as String? ??
          json['student_id'] as String? ??
          'MH-2026-0001',
      avatarPreset: json['avatar_preset'] as String?,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      accountStatus: json['account_status'] as String? ?? 'Active',
      preferredLanguage: json['preferred_language'] as String? ?? 'om',
      academicLevelId: json['academic_level_id']?.toString(),
      academicYearId: json['academic_year_id']?.toString(),
      kebeleId: json['kebele_id']?.toString(),
      villageId: json['village_id']?.toString(),
      role: json['role'] as String? ?? 'student',
      notificationPreferences: json['notification_preferences'] != null
          ? NotificationPreferences.fromJson(
              json['notification_preferences'] as Map<String, dynamic>,
            )
          : const NotificationPreferences(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      kebeleName: json['kebeles']?['name'] as String?,
      villageName: json['villages']?['name'] as String?,
      academicLevelName: json['academic_levels']?['name'] as String?,
      academicYearName: json['academic_years']?['name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'gender': gender,
      'student_id_number': studentIdNumber,
      'avatar_preset': avatarPreset,
      'profile_photo_url': profilePhotoUrl,
      'account_status': accountStatus,
      'preferred_language': preferredLanguage,
      'academic_level_id': academicLevelId,
      'academic_year_id': academicYearId,
      'kebele_id': kebeleId,
      'village_id': villageId,
      'role': role,
      'notification_preferences': notificationPreferences.toJson(),
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }
}
