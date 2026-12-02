import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/academic_level_model.dart';
import '../../../core/models/academic_year_model.dart';
import '../../../core/models/kebele_model.dart';
import '../../../core/models/student_profile_model.dart';
import '../../../core/models/village_model.dart';

class RegistrationAdminService {
  SupabaseClient get _client {
    final client = SupabaseConfig.client;
    if (!SupabaseConfig.isConfigured || client == null) {
      throw StateError('Supabase admin data is unavailable.');
    }
    return client;
  }

  Future<List<KebeleModel>> fetchKebeles({String query = ''}) async {
    final value = query.trim();
    final rows = value.isEmpty
        ? await _client.from('kebeles').select().order('name')
        : await _client
              .from('kebeles')
              .select()
              .ilike('name', '%$value%')
              .order('name');
    return (rows as List<dynamic>)
        .map((row) => KebeleModel.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<List<VillageModel>> fetchVillages({String? kebeleId}) async {
    final rows = kebeleId == null || kebeleId.isEmpty
        ? await _client.from('villages').select().order('name')
        : await _client
              .from('villages')
              .select()
              .eq('kebele_id', kebeleId)
              .order('name');
    return (rows as List<dynamic>)
        .map((row) => VillageModel.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<List<AcademicYearModel>> fetchAcademicYears() async {
    final rows = await _client
        .from('academic_years')
        .select()
        .order('start_date', ascending: false);
    return (rows as List<dynamic>)
        .map((row) => AcademicYearModel.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<List<AcademicLevelModel>> fetchAcademicLevels() async {
    final rows = await _client
        .from('academic_levels')
        .select()
        .order('display_order')
        .order('name');
    return (rows as List<dynamic>)
        .map((row) => AcademicLevelModel.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<List<StudentProfileModel>> fetchStudents({String query = ''}) async {
    final value = query.trim();
    final rows = value.isEmpty
        ? await _client
              .from('profiles')
              .select(
                '*, kebeles(name), villages(name), academic_levels(name), academic_years(name)',
              )
              .eq('role', 'student')
              .order('created_at', ascending: false)
        : await _client
              .from('profiles')
              .select(
                '*, kebeles(name), villages(name), academic_levels(name), academic_years(name)',
              )
              .eq('role', 'student')
              .or('full_name.ilike.%$value%,phone_number.ilike.%$value%')
              .order('created_at', ascending: false);
    return (rows as List<dynamic>)
        .map((row) => StudentProfileModel.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<StudentProfileModel> updateStudentAccountStatus({
    required String studentId,
    required String status,
    required String adminId,
    String? reason,
  }) async {
    const allowed = {'active', 'pending', 'suspended', 'deactivated'};
    if (!allowed.contains(status)) {
      throw ArgumentError('Invalid account status.');
    }
    final row = await _client
        .from('profiles')
        .update({
          'account_status': status,
          'status_changed_at': DateTime.now().toUtc().toIso8601String(),
          'status_changed_by': adminId,
          'status_reason': reason,
        })
        .eq('id', studentId)
        .eq('role', 'student')
        .select(
          '*, kebeles(name), villages(name), academic_levels(name), academic_years(name)',
        )
        .single();
    return StudentProfileModel.fromJson(row);
  }

  Future<StudentProfileModel> updateStudentAcademicDetails({
    required String studentId,
    required String academicLevelId,
    required String academicYearId,
    required String kebeleId,
    required String villageId,
    required String gender,
  }) async {
    if (!{'male', 'female'}.contains(gender)) {
      throw ArgumentError('Choose male or female.');
    }
    final row = await _client
        .from('profiles')
        .update({
          'academic_level_id': academicLevelId,
          'academic_year_id': academicYearId,
          'kebele_id': kebeleId,
          'village_id': villageId,
          'gender': gender,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', studentId)
        .eq('role', 'student')
        .select(
          '*, kebeles(name), villages(name), academic_levels(name), academic_years(name)',
        )
        .single();
    return StudentProfileModel.fromJson(row);
  }

  Future<AcademicLevelModel> saveAcademicLevel({
    String? id,
    required String name,
    required String code,
    String? description,
    required int displayOrder,
    required bool isActive,
  }) async {
    final normalizedCode = code.trim().toUpperCase();
    if (name.trim().isEmpty || normalizedCode.isEmpty) {
      throw ArgumentError('Academic level name and code are required.');
    }
    final payload = {
      'name': name.trim(),
      'code': normalizedCode,
      'description': description?.trim(),
      'display_order': displayOrder,
      'is_active': isActive,
    };
    final row = id == null
        ? await _client
              .from('academic_levels')
              .insert(payload)
              .select()
              .single()
        : await _client
              .from('academic_levels')
              .update(payload)
              .eq('id', id)
              .select()
              .single();
    return AcademicLevelModel.fromJson(row);
  }

  Future<KebeleModel> saveKebele({
    String? id,
    required String name,
    required bool isActive,
  }) async {
    final payload = {'name': name.trim(), 'is_active': isActive};
    final row = id == null
        ? await _client.from('kebeles').insert(payload).select().single()
        : await _client
              .from('kebeles')
              .update(payload)
              .eq('id', id)
              .select()
              .single();
    return KebeleModel.fromJson(row);
  }

  Future<VillageModel> saveVillage({
    String? id,
    required String kebeleId,
    required String name,
    required bool isActive,
  }) async {
    if (kebeleId.isEmpty) throw ArgumentError('A village requires a kebele.');
    final payload = {
      'kebele_id': kebeleId,
      'name': name.trim(),
      'is_active': isActive,
    };
    final row = id == null
        ? await _client.from('villages').insert(payload).select().single()
        : await _client
              .from('villages')
              .update(payload)
              .eq('id', id)
              .select()
              .single();
    return VillageModel.fromJson(row);
  }

  Future<AcademicYearModel> saveAcademicYear({
    String? id,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    required bool isActive,
  }) async {
    if (!endDate.isAfter(startDate)) {
      throw ArgumentError('Academic year end date must be after start date.');
    }
    final payload = {
      'name': name.trim(),
      'start_date': _date(startDate),
      'end_date': _date(endDate),
      'is_active': isActive,
    };
    final row = id == null
        ? await _client.from('academic_years').insert(payload).select().single()
        : await _client
              .from('academic_years')
              .update(payload)
              .eq('id', id)
              .select()
              .single();
    return AcademicYearModel.fromJson(row);
  }

  String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
