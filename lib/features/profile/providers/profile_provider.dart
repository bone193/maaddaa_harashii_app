import 'package:flutter/material.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/models/notification_preferences_model.dart';
import '../../../core/models/profile_change_request_model.dart';
import '../../../core/models/student_profile_model.dart';
import '../services/profile_service.dart';

class ProfileProvider with ChangeNotifier {
  final ProfileService _profileService = ProfileService();

  StudentProfileModel? _profile;
  List<ProfileChangeRequestModel> _changeRequests = [];
  bool _isLoading = false;
  String? _errorMessage;

  StudentProfileModel? get profile => _profile;
  List<ProfileChangeRequestModel> get changeRequests => _changeRequests;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Initialize or refresh profile
  Future<void> loadProfile(String studentId, [StudentProfileModel? initialProfile]) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    if (initialProfile != null) {
      _profile = initialProfile;
    }

    try {
      final fetched = await _profileService.getStudentProfile(studentId);
      if (fetched != null) {
        _profile = fetched;
      }
      _profile ??= StudentProfileModel(
        id: studentId,
        fullName: 'Barataa (Maaddaa Haraashii)',
        phoneNumber: '+251911223344',
        studentIdNumber: 'MH-2026-0001',
        accountStatus: 'Active',
        avatarPreset: 'avatar_student_green',
        kebeleName: 'Ganda 01 (Tuula Magaalaa)',
        villageName: 'Mandhee A',
        academicLevelName: 'Sadarkaa 1ffaa - Bu\'uura',
      );

      _changeRequests = await _profileService.getStudentChangeRequests(studentId);
    } catch (e) {
      _errorMessage = 'Rakkoo profaayilii fiduu: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Choose Preset Avatar
  Future<bool> selectAvatarPreset(String avatarId) async {
    if (_profile == null) return false;

    _profile = _profile!.copyWith(
      avatarPreset: avatarId,
      profilePhotoUrl: null, // Clear custom photo if preset avatar selected
    );
    notifyListeners();

    return _profileService.updatePermittedFields(
      studentId: _profile!.id,
      avatarPreset: avatarId,
      profilePhotoUrl: '',
    );
  }

  /// Alias for selectAvatarPreset
  Future<bool> selectAvatar(String avatarId) => selectAvatarPreset(avatarId);

  /// Set Custom Uploaded Photo
  Future<bool> setCustomPhoto(String photoUrl) async {
    if (_profile == null) return false;

    _profile = _profile!.copyWith(
      profilePhotoUrl: photoUrl,
    );
    notifyListeners();

    return _profileService.updatePermittedFields(
      studentId: _profile!.id,
      profilePhotoUrl: photoUrl,
    );
  }

  /// Remove Custom Photo
  Future<bool> removeCustomPhoto() async {
    if (_profile == null) return false;

    _profile = _profile!.copyWith(
      profilePhotoUrl: null,
      avatarPreset: 'avatar_student_green',
    );
    notifyListeners();

    return _profileService.updatePermittedFields(
      studentId: _profile!.id,
      avatarPreset: 'avatar_student_green',
      profilePhotoUrl: '',
    );
  }

  /// Submit Location (Kebele & Village) Change Request
  Future<bool> submitLocationChangeRequest({
    required String oldKebeleId,
    required String oldKebeleName,
    required String newKebeleId,
    required String newKebeleName,
    required String oldVillageId,
    required String oldVillageName,
    required String newVillageId,
    required String newVillageName,
    required String reason,
  }) async {
    if (_profile == null) return false;

    final request = ProfileChangeRequestModel(
      id: 'req_${DateTime.now().millisecondsSinceEpoch}',
      studentId: _profile!.id,
      studentName: _profile!.fullName,
      requestType: ChangeRequestType.kebeleVillage,
      oldKebeleId: oldKebeleId,
      oldKebeleName: oldKebeleName,
      newKebeleId: newKebeleId,
      newKebeleName: newKebeleName,
      oldVillageId: oldVillageId,
      oldVillageName: oldVillageName,
      newVillageId: newVillageId,
      newVillageName: newVillageName,
      reason: reason,
      status: ChangeRequestStatus.pending,
      createdAt: DateTime.now(),
    );

    final success = await _profileService.submitChangeRequest(request);
    if (success) {
      _changeRequests.insert(0, request);
      notifyListeners();
    }
    return success;
  }

  /// Submit Name or Phone Change Request
  Future<bool> submitNameOrPhoneChangeRequest({
    required ChangeRequestType type,
    required String newValue,
    required String reason,
  }) async {
    if (_profile == null) return false;

    final request = ProfileChangeRequestModel(
      id: 'req_${DateTime.now().millisecondsSinceEpoch}',
      studentId: _profile!.id,
      studentName: _profile!.fullName,
      requestType: type,
      requestedValue: newValue,
      reason: reason,
      status: ChangeRequestStatus.pending,
      createdAt: DateTime.now(),
    );

    final success = await _profileService.submitChangeRequest(request);
    if (success) {
      _changeRequests.insert(0, request);
      notifyListeners();
    }
    return success;
  }

  /// Toggle Notification Preference
  Future<bool> toggleNotificationPreference(String key, bool enabled) async {
    if (_profile == null) return false;

    NotificationPreferences current = _profile!.notificationPreferences;
    NotificationPreferences updated;

    switch (key) {
      case 'learningMaterials':
        updated = current.copyWith(learningMaterials: enabled);
        break;
      case 'qaReplies':
        updated = current.copyWith(qaReplies: enabled);
        break;
      case 'examAnnouncements':
        updated = current.copyWith(examAnnouncements: enabled);
        break;
      case 'meetingAnnouncements':
        updated = current.copyWith(meetingAnnouncements: enabled);
        break;
      case 'paymentNotifications':
        updated = current.copyWith(paymentNotifications: enabled);
        break;
      case 'generalAnnouncements':
        updated = current.copyWith(generalAnnouncements: enabled);
        break;
      default:
        updated = current;
    }

    _profile = _profile!.copyWith(notificationPreferences: updated);
    notifyListeners();

    return _profileService.saveNotificationPreferences(
      studentId: _profile!.id,
      preferences: updated,
    );
  }

  /// Bulk Update Notification Preferences
  Future<bool> updatePreferences(NotificationPreferences prefs) async {
    if (_profile == null) return false;
    _profile = _profile!.copyWith(notificationPreferences: prefs);
    notifyListeners();
    return _profileService.saveNotificationPreferences(
      studentId: _profile!.id,
      preferences: prefs,
    );
  }

  /// Change Password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    String? confirmPassword,
  }) async {
    if (confirmPassword != null && newPassword != confirmPassword) {
      return false;
    }
    if (newPassword.length < 6) return false;
    return _profileService.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  /// Administrator Approval Simulation / Execution
  Future<bool> adminApproveChangeRequest(String requestId, String reviewerId) async {
    final success = await _profileService.adminReviewChangeRequest(
      requestId: requestId,
      approve: true,
      reviewerId: reviewerId,
    );
    if (success && _profile != null) {
      await loadProfile(_profile!.id);
    }
    return success;
  }

  /// Administrator Rejection Simulation / Execution
  Future<bool> adminRejectChangeRequest(
    String requestId,
    String reason,
    String reviewerId,
  ) async {
    final success = await _profileService.adminReviewChangeRequest(
      requestId: requestId,
      approve: false,
      adminNotes: reason,
      reviewerId: reviewerId,
    );
    if (success && _profile != null) {
      await loadProfile(_profile!.id);
    }
    return success;
  }

  /// Advances student to the next academic level and resets subscription status
  /// so the new level requires its own subscription payment.
  Future<bool> advanceToNextAcademicLevel({
    required String nextLevelId,
    required String nextLevelName,
  }) async {
    if (_profile == null) return false;
    final client = SupabaseConfig.client;
    if (SupabaseConfig.isBackendReady && client != null) {
      try {
        await client
            .from('profiles')
            .update({
              'academic_level_id': nextLevelId,
              'subscription_status': 'none',
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', _profile!.id);
      } catch (e) {
        _errorMessage = 'Sadarkaa jijjiiruun hin milkoofne: $e';
        notifyListeners();
        return false;
      }
    }

    _profile = _profile!.copyWith(
      academicLevelId: nextLevelId,
      academicLevelName: nextLevelName,
    );
    notifyListeners();
    return true;
  }
}
