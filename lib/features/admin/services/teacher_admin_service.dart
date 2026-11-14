import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/models/staff_permission_model.dart';
import '../../../core/models/user_model.dart';

class TeacherAdminService {
  SupabaseClient? get _client => SupabaseConfig.client;

  Future<List<StaffMemberModel>?> fetchTeachers() async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) return null;
    try {
      final profiles = await client.from('profiles').select('*').eq('role', 'teacher');
      final verifications = await client.from('teacher_verifications').select('*');
      final permissions = await client.from('teacher_permissions').select('*');
      final verificationByTeacher = <String, Map<String, dynamic>>{
        for (final row in verifications)
          row['teacher_id'].toString(): Map<String, dynamic>.from(row),
      };
      final permissionsByTeacher = <String, Set<StaffPermission>>{};
      for (final row in permissions) {
        final teacherId = row['teacher_id'].toString();
        permissionsByTeacher.putIfAbsent(teacherId, () => <StaffPermission>{});
        permissionsByTeacher[teacherId]!.add(
          StaffPermissionExtension.fromString(row['permission_key'].toString()),
        );
      }
      return (profiles as List<dynamic>).map((raw) {
        final row = Map<String, dynamic>.from(raw as Map);
        final id = row['id'].toString();
        final verification = verificationByTeacher[id];
        final status = row['account_status']?.toString() ?? 'active';
        return StaffMemberModel(
          id: id,
          fullName: row['full_name']?.toString() ?? '',
          phoneNumber: row['phone_number']?.toString() ?? '',
          role: UserRole.teacher,
          status: StaffAccountStatus.values.firstWhere(
            (item) => item.name == status,
            orElse: () => StaffAccountStatus.active,
          ),
          permissions: permissionsByTeacher[id] ?? const <StaffPermission>{},
          title: row['title']?.toString(),
          createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ?? DateTime.now(),
          verificationStatus: verification?['status']?.toString() ?? 'pending',
        );
      }).toList();
    } catch (_) {
      return null;
    }
  }

  Future<bool> setVerification({
    required String teacherId,
    required String adminId,
    required String status,
    String? reason,
  }) async {
    final client = _client;
    if (client == null) return false;
    try {
      await client.from('teacher_verifications').upsert({
        'teacher_id': teacherId,
        'status': status,
        'verified_by': adminId,
        'verified_at': DateTime.now().toUtc().toIso8601String(),
        'decision_reason': reason,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setAccountStatus({
    required String teacherId,
    required String adminId,
    required StaffAccountStatus status,
    required String reason,
  }) async {
    final client = _client;
    if (client == null) return false;
    try {
      await client.from('profiles').update({
        'account_status': status.name,
        'status_changed_at': DateTime.now().toUtc().toIso8601String(),
        'status_changed_by': adminId,
        'status_reason': reason,
      }).eq('id', teacherId).eq('role', 'teacher');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> savePermissions({
    required String teacherId,
    required String adminId,
    required Set<StaffPermission> permissions,
  }) async {
    final client = _client;
    if (client == null) return false;
    try {
      await client.from('teacher_permissions').delete().eq('teacher_id', teacherId);
      if (permissions.isNotEmpty) {
        await client.from('teacher_permissions').insert(
          permissions.map((permission) => {
            'teacher_id': teacherId,
            'permission_key': permission.key,
            'granted_by': adminId,
          }).toList(),
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, String>>?> fetchCourses() async {
    final client = _client;
    if (client == null) return null;
    try {
      final rows = await client
          .from('courses')
          .select('id, title')
          .eq('is_active', true)
          .order('title');
      return (rows as List<dynamic>)
          .map((row) => {
                'id': row['id'].toString(),
                'title': row['title']?.toString() ?? '',
              })
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<bool> assignCourse({
    required String teacherId,
    required String courseId,
    required String adminId,
  }) async {
    final client = _client;
    if (client == null) return false;
    try {
      await client.from('teaching_assignments').insert({
        'teacher_id': teacherId,
        'course_id': courseId,
        'created_by': adminId,
        'is_active': true,
      });
      return true;
    } catch (_) {
      return false;
    }
  }
}
