import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/notification_model.dart';
import '../../../core/models/notification_preferences_model.dart';
import '../../../core/models/profile_change_request_model.dart';
import '../../../core/models/student_profile_model.dart';
import '../../notifications/services/notifications_service.dart';

class ProfileService {
  static final ProfileService _instance = ProfileService._internal();
  factory ProfileService() => _instance;
  ProfileService._internal();

  SupabaseClient? get _client => SupabaseConfig.client;
  final NotificationsService _notificationsService = NotificationsService();

  // In-memory fallback and cache
  final Map<String, StudentProfileModel> _profilesCache = {};
  final List<ProfileChangeRequestModel> _changeRequests = [];

  /// Fetch or initialize student profile
  Future<StudentProfileModel?> getStudentProfile(String studentId) async {
    if (_profilesCache.containsKey(studentId)) {
      return _profilesCache[studentId];
    }

    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        final res = await client
            .from('profiles')
            .select('*, kebeles(name), villages(name), academic_levels(name)')
            .eq('id', studentId)
            .maybeSingle();

        if (res != null) {
          final profile = StudentProfileModel.fromJson(res);
          _profilesCache[studentId] = profile;
          return profile;
        }
      } catch (e) {
        debugPrint('⚠️ [ProfileService] Error querying profile: $e');
      }
    }

    if (!SupabaseConfig.demoDataEnabled) {
      return null;
    }

    // Explicit local demo fixture; never an authorization source.
    final defaultProfile = StudentProfileModel(
      id: studentId,
      fullName: 'Ahmad Tuula',
      phoneNumber: '+251911223344',
      studentIdNumber: 'MH-2026-0001',
      accountStatus: 'Active',
      avatarPreset: 'avatar_student_green',
      kebeleName: 'Ganda 01 (Tuula Magaalaa)',
      villageName: 'Mandhee A',
      academicLevelName: 'Sadarkaa 1ffaa - Bu\'uura',
    );
    _profilesCache[studentId] = defaultProfile;
    return defaultProfile;
  }

  /// Update directly permitted fields: Avatar Preset, Profile Photo, Language
  Future<bool> updatePermittedFields({
    required String studentId,
    String? avatarPreset,
    String? profilePhotoUrl,
    String? preferredLanguage,
  }) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      final current = _profilesCache[studentId];
      if (current != null) {
        _profilesCache[studentId] = current.copyWith(
          avatarPreset: avatarPreset ?? current.avatarPreset,
          profilePhotoUrl: profilePhotoUrl ?? current.profilePhotoUrl,
          preferredLanguage: preferredLanguage ?? current.preferredLanguage,
          updatedAt: DateTime.now(),
        );
      }
      return true;
    }

    try {
      final Map<String, dynamic> updates = {
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (avatarPreset != null) updates['avatar_preset'] = avatarPreset;
      if (profilePhotoUrl != null) {
        updates['profile_photo_url'] = profilePhotoUrl;
      }
      if (preferredLanguage != null) {
        updates['preferred_language'] = preferredLanguage;
      }

      await client.from('profiles').update(updates).eq('id', studentId);
      final current = _profilesCache[studentId];
      if (current != null) {
        _profilesCache[studentId] = current.copyWith(
          avatarPreset: avatarPreset ?? current.avatarPreset,
          profilePhotoUrl: profilePhotoUrl ?? current.profilePhotoUrl,
          preferredLanguage: preferredLanguage ?? current.preferredLanguage,
          updatedAt: DateTime.now(),
        );
      }
      return true;
    } catch (e) {
      debugPrint('⚠️ [ProfileService] Error updating permitted fields: $e');
      return false;
    }
  }

  /// Submit a formal change request for Administrator review (e.g. Kebele/Village, Name, Phone)
  Future<bool> submitChangeRequest(ProfileChangeRequestModel request) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      _changeRequests.insert(0, request);
    } else {
      try {
        await client.from('profile_change_requests').insert(request.toJson());
      } catch (e) {
        debugPrint(
          '⚠️ [ProfileService] Error submitting change request to Supabase: $e',
        );
        return false;
      }
    }

    // Trigger in-app notification confirming request submission
    try {
      await _notificationsService.createNotification(
        recipientUserId: request.studentId,
        title: 'Iyyannoon Jijjiirraa Dhiyaateera',
        message: 'Iyyannoon keessan bulchiinsa dhaabbatichaatiif ergameera. Haala isaa profaayilii keessan irratti hordofaa.',
        category: NotificationCategory.general,
      );
    } catch (_) {}

    return true;
  }

  /// Fetch all change requests submitted by student
  Future<List<ProfileChangeRequestModel>> getStudentChangeRequests(
    String studentId,
  ) async {
    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        final res = await client
            .from('profile_change_requests')
            .select()
            .eq('student_id', studentId)
            .order('created_at', ascending: false);

        return (res as List<dynamic>)
            .map(
              (e) =>
                  ProfileChangeRequestModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      } catch (e) {
        debugPrint('⚠️ [ProfileService] Error loading change requests: $e');
      }
    }

    if (!SupabaseConfig.demoDataEnabled) return [];

    if (_changeRequests.isEmpty) {
      _changeRequests.add(
        ProfileChangeRequestModel(
          id: 'cr-demo-01',
          studentId: studentId,
          studentName: 'Ahmad Tuula',
          requestType: ChangeRequestType.kebeleVillage,
          oldKebeleName: 'Ganda 01 (Tuula Magaalaa)',
          newKebeleName: 'Ganda 02 (Baha Tuula)',
          oldVillageName: 'Mandhee A',
          newVillageName: 'Mandhee B',
          reason: 'Maatiin koo gara ganda 02tti godaananiiru.',
          status: ChangeRequestStatus.pending,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
      );
    }

    return _changeRequests.where((r) => r.studentId == studentId).toList();
  }

  /// Administrator: Approve or Reject a change request
  Future<bool> adminReviewChangeRequest({
    required String requestId,
    required bool approve,
    String? adminNotes,
    required String reviewerId,
  }) async {
    final client = _client;
    if ((!SupabaseConfig.isConfigured || client == null) &&
        !SupabaseConfig.demoDataEnabled) {
      return false;
    }

    final index = _changeRequests.indexWhere((r) => r.id == requestId);
    if (index == -1) return false;

    final existing = _changeRequests[index];
    final updated = existing.copyWith(
      status: approve
          ? ChangeRequestStatus.approved
          : ChangeRequestStatus.rejected,
      adminNotes: adminNotes,
      reviewedAt: DateTime.now(),
    );
    _changeRequests[index] = updated;

    // If approved, update official student profile
    if (approve) {
      final studentId = existing.studentId;
      final currentProfile = _profilesCache[studentId];
      if (currentProfile != null) {
        _profilesCache[studentId] = currentProfile.copyWith(
          kebeleId: existing.newKebeleId ?? currentProfile.kebeleId,
          kebeleName: existing.newKebeleName ?? currentProfile.kebeleName,
          villageId: existing.newVillageId ?? currentProfile.villageId,
          villageName: existing.newVillageName ?? currentProfile.villageName,
          fullName:
              existing.requestType == ChangeRequestType.fullName &&
                  existing.requestedValue != null
              ? existing.requestedValue!
              : currentProfile.fullName,
          phoneNumber:
              existing.requestType == ChangeRequestType.phoneNumber &&
                  existing.requestedValue != null
              ? existing.requestedValue!
              : currentProfile.phoneNumber,
        );
      }
    }

    if (SupabaseConfig.isConfigured && client != null) {
      try {
        await client
            .from('profile_change_requests')
            .update({
              'status': approve ? 'approved' : 'rejected',
              'admin_notes': adminNotes,
              'reviewed_at': DateTime.now().toIso8601String(),
            })
            .eq('id', requestId);

        if (approve) {
          final Map<String, dynamic> profileUpdates = {};
          if (existing.newKebeleId != null) {
            profileUpdates['kebele_id'] = existing.newKebeleId;
          }
          if (existing.newVillageId != null) {
            profileUpdates['village_id'] = existing.newVillageId;
          }
          if (existing.requestType == ChangeRequestType.fullName &&
              existing.requestedValue != null) {
            profileUpdates['full_name'] = existing.requestedValue;
          }
          if (profileUpdates.isNotEmpty) {
            await client
                .from('profiles')
                .update(profileUpdates)
                .eq('id', existing.studentId);
          }
        }
      } catch (e) {
        debugPrint('⚠️ [ProfileService] Error reviewing change request: $e');
      }
    }

    // Notify student of decision
    try {
      await _notificationsService.createNotification(
        recipientUserId: existing.studentId,
        title: approve
            ? 'Iyyannoon Keessan Mirkanaa\'eera'
            : 'Iyyannoon Keessan Kufaa Ta\'eera',
        message: approve
            ? 'Iyyannoon jijjiirraa odeeffannoo keessanii bulchiinsaan mirkanaa\'ee profaayilii keessan irratti haaromeera.'
            : 'Iyyannoon keessan kufaa ta\'eera. Sababa: ${adminNotes ?? "Odeeffannoon guutuu miti."}',
        category: NotificationCategory.general,
      );
    } catch (_) {}

    return true;
  }

  /// Save Notification Preferences
  Future<bool> saveNotificationPreferences({
    required String studentId,
    required NotificationPreferences preferences,
  }) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      final current = _profilesCache[studentId];
      if (current != null) {
        _profilesCache[studentId] = current.copyWith(
          notificationPreferences: preferences,
          updatedAt: DateTime.now(),
        );
      }
      return true;
    }

    try {
      await client
          .from('profiles')
          .update({
            'notification_preferences': preferences.toJson(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', studentId);
      final current = _profilesCache[studentId];
      if (current != null) {
        _profilesCache[studentId] = current.copyWith(
          notificationPreferences: preferences,
          updatedAt: DateTime.now(),
        );
      }
      return true;
    } catch (e) {
      debugPrint(
        '⚠️ [ProfileService] Error saving notification preferences: $e',
      );
      return false;
    }
  }

  /// Change Password securely
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (newPassword.length < 6) return false;

    final client = _client;
    if (SupabaseConfig.isConfigured && client != null) {
      try {
        await client.auth.updateUser(UserAttributes(password: newPassword));
        return true;
      } catch (e) {
        debugPrint(
          '⚠️ [ProfileService] Error updating password in Supabase Auth: $e',
        );
        return false;
      }
    }

    return false;
  }
}
