import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/student_profile_model.dart';
import '../../../core/models/user_model.dart';

class AuthResult {
  final bool success;
  final String? errorMessage;
  final UserModel? user;
  final StudentProfileModel? profile;

  const AuthResult({
    required this.success,
    this.errorMessage,
    this.user,
    this.profile,
  });

  factory AuthResult.success(UserModel user, [StudentProfileModel? profile]) {
    return AuthResult(success: true, user: user, profile: profile);
  }

  factory AuthResult.failure(String message) {
    return AuthResult(success: false, errorMessage: message);
  }
}

class SupabaseAuthService {
  SupabaseClient? get _client => SupabaseConfig.client;

  /// Legacy phone formatter retained for the future phone-auth rollout.
  static String formatPhoneNumber(String phone) {
    String cleaned = phone.trim().replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.startsWith('09') || cleaned.startsWith('07')) {
      return '+251${cleaned.substring(1)}';
    }
    if (cleaned.startsWith('251')) {
      return '+$cleaned';
    }
    return cleaned;
  }

  static bool isValidEmail(String email) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim());

  static bool isValidEthiopianPhone(String phoneNumber) {
    final phone = formatPhoneNumber(phoneNumber);
    return RegExp(r'^\+251[97]\d{8}$').hasMatch(phone);
  }

  static String registrationErrorMessage(AuthException error) {
    switch (error.code) {
      case 'user_already_exists':
      case 'email_exists':
      case 'phone_exists':
        return 'Herregni lakkoofsa kanaan duraan jira. Maaloo seenaa ykn lakkoofsa biraa fayyadamaa.';
      case 'weak_password':
      case 'password_too_short':
        return 'Jecha icciitii cimaa, yoo xiqqaate dheerina 6 qabu galchaa.';
      case 'phone_provider_disabled':
        return 'Galmeen lakkoofsa bilbilaan Supabase keessatti hin banamne.';
      case 'email_provider_disabled':
        return 'Tajaajilli galmee yeroo ammaa hin qophoofne. Bulchaa qunnamaa.';
      case 'over_email_send_rate_limit':
      case 'over_sms_send_rate_limit':
        return "Mirkaneessi baay'ee yaalameera. Mee yeroo muraasa booda deebisaa yaalaa.";
      default:
        final detail = _safeAuthMessage(error.message);
        return 'Galmeen hin milkoofne (${error.code}). $detail';
    }
  }

  static String _safeAuthMessage(String message) {
    final normalized = message.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalized.isEmpty) {
      return "Odeeffannoo Supabase sakatta'aa, achiis deebisaa yaalaa.";
    }
    return normalized.length <= 180
        ? normalized
        : '${normalized.substring(0, 177)}...';
  }

  Future<AuthResult> login({
    required String phoneNumber,
    required String password,
  }) async {
    final email = phoneNumber.trim();
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      debugPrint(
        '[SupabaseAuthService] Login unavailable (backend not initialized).',
      );
      return AuthResult.failure('Tajaajilli seensaa amma hin argamu.');
    }

    try {
      final response = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final authUser = response.user;
      if (authUser == null) {
        return AuthResult.failure(
          'Imeelii ykn jechi icciitii dogoggora.',
        );
      }
      return await loadUser(authUser);
    } on AuthException catch (error) {
      debugPrint(
        '[SupabaseAuthService] Authentication failed (${error.runtimeType}).',
      );
      return AuthResult.failure('Imeelii ykn jechi icciitii dogoggora.');
    } on PostgrestException catch (error) {
      debugPrint(
        '[SupabaseAuthService] Profile/subscription load failed: '
        'code=${error.code}, message=${error.message}',
      );
      return AuthResult.failure(
        'Odeeffannoo herregaa argachuun hin danda\'amne '
        '(${error.code}). ${_safeDatabaseMessage(error.message)}',
      );
    } catch (error) {
      debugPrint(
        '[SupabaseAuthService] Login request failed (${error.runtimeType}).',
      );
      return AuthResult.failure('Rakkoon network uumameera. Deebisaa yaalaa.');
    }
  }

  /// Loads a persisted Supabase identity and its database-authorized profile.
  Future<AuthResult> loadUser(User authUser) async {
    final client = _client;
    if (client == null) {
      return AuthResult.failure('Tajaajilli seensaa amma hin argamu.');
    }

    try {
      final profileData = await client
          .from('profiles')
          .select(
            '*, kebeles(name), villages(name), academic_levels(name), academic_years(name)',
          )
          .eq('id', authUser.id)
          .maybeSingle();
      if (profileData == null) {
        debugPrint(
          '[SupabaseAuthService] Authenticated account has no profile.',
        );
        return AuthResult.failure('Odeeffannoon herregaa hin argamne.');
      }

      final profile = StudentProfileModel.fromJson(profileData);
      final subscription = await client
          .from('annual_subscriptions')
          .select('status, expiry_date')
          .eq('student_id', authUser.id)
          .maybeSingle();
      final expiryDate = DateTime.tryParse(
        subscription?['expiry_date'] as String? ?? '',
      );
      var subscriptionStatus = UserModel.parseSubStatus(
        subscription?['status'] as String?,
      );
      if (subscriptionStatus == SubscriptionStatus.approved &&
          expiryDate != null &&
          !expiryDate.isAfter(DateTime.now())) {
        subscriptionStatus = SubscriptionStatus.expired;
      }

      return AuthResult.success(
        UserModel(
          id: authUser.id,
          fullName: profile.fullName,
          phoneNumber: profile.phoneNumber,
          role: _mapRole(profile.role),
          subscriptionStatus: subscriptionStatus,
          subscriptionExpiresAt: expiryDate,
        ),
        profile,
      );
    } catch (error) {
      debugPrint(
        '[SupabaseAuthService] Profile load failed (${error.runtimeType}).',
      );
      return AuthResult.failure(
        'Odeeffannoo herregaa argachuun hin danda\'amne.',
      );
    }
  }

  /// Temporary development path: email/password is used until SMS Auth is
  /// configured. Phone authentication must be restored before production.
  Future<AuthResult> registerStudent({
    required String fullName,
    required String phoneNumber,
    required String password,
    required String academicLevelId,
    required String academicYearId,
    required String kebeleId,
    required String villageId,
  }) async {
    final email = phoneNumber.trim();
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      debugPrint(
        '[SupabaseAuthService] Registration unavailable (backend not initialized).',
      );
      return AuthResult.failure('Galmeen amma hin argamu.');
    }

    if (!isValidEmail(email)) {
      return AuthResult.failure(
        'Imeelii sirrii galchaa (fakkeenyaaf maqaa@example.com).',
      );
    }

    try {
      final yearCheck = await client
          .from('academic_years')
          .select('id, is_active, start_date, end_date')
          .eq('id', academicYearId)
          .eq('is_active', true)
          .maybeSingle();
      if (yearCheck == null) {
        return AuthResult.failure(
          'Bara barnootaa filatame hin jiru ykn hin banamne.',
        );
      }

      final levelCheck = await client
          .from('academic_levels')
          .select('id, is_active')
          .eq('id', academicLevelId)
          .eq('is_active', true)
          .maybeSingle();
      if (levelCheck == null) {
        return AuthResult.failure(
          'Sadarkaan barnootaa filatame hin jiru ykn hin banamne.',
        );
      }

      final kebeleCheck = await client
          .from('kebeles')
          .select('id, is_active')
          .eq('id', kebeleId)
          .eq('is_active', true)
          .maybeSingle();
      if (kebeleCheck == null) {
        return AuthResult.failure('Gandi filatame hin jiru ykn cufameera.');
      }
      final villageCheck = await client
          .from('villages')
          .select('id, kebele_id, is_active')
          .eq('id', villageId)
          .maybeSingle();
      if (villageCheck == null ||
          villageCheck['kebele_id'] != kebeleId ||
          villageCheck['is_active'] != true) {
        return AuthResult.failure('Gandi fi Mandheen filataman wal hin simne.');
      }

      final userMetadata = {
        'full_name': fullName,
        'phone_number': '',
        'email': email,
        'academic_level_id': academicLevelId,
        'academic_year_id': academicYearId,
        'kebele_id': kebeleId,
        'village_id': villageId,
        'role': 'student',
      };
      final response = await client.auth.signUp(
        email: email,
        password: password,
        data: userMetadata,
      );

      final authUser = response.user;
      if (authUser == null) {
        debugPrint(
          '[SupabaseAuthService] Registration returned no user or session.',
        );
        return AuthResult.failure(
          "Galmeen deebii mirkanaa'aa hin argamsiifne. Mirkaneessa email/phone Supabase sakatta'aa.",
        );
      }
      if (response.session == null) {
        debugPrint(
          '[SupabaseAuthService] Signup awaits provider confirmation.',
        );
        return AuthResult.failure(
          'Galmeen fudhatameera. Ergaa mirkaneessaa ilaalaa; erga mirkaneessitanii booda seenaa.',
        );
      }

      final result = await loadUser(authUser);
      if (result.success) return result;

      final existingProfile = await client
          .from('profiles')
          .select('id')
          .eq('id', authUser.id)
          .maybeSingle();
      if (existingProfile != null) return result;

      // Older deployments may not yet have the auth.users profile trigger.
      // The migration makes the normal signup path atomic.
      try {
        await client.from('profiles').insert({
          'id': authUser.id,
          'full_name': fullName,
          'phone_number': '',
          'academic_level_id': academicLevelId,
          'academic_year_id': academicYearId,
          'kebele_id': kebeleId,
          'village_id': villageId,
          'role': 'student',
        });
        return await loadUser(authUser);
      } catch (error) {
        debugPrint(
          '[SupabaseAuthService] Profile recovery failed (${error.runtimeType}); '
          'signup account may need administrator recovery.',
        );
        return AuthResult.failure(
          'Herregni uumameera, garuu odeeffannoon isaa hin guutamne. Bulchaa qunnamaa.',
        );
      }
    } on AuthException catch (error) {
      debugPrint(
        '[SupabaseAuthService] Registration failed: '
        'code=${error.code}, status=${error.statusCode}, message=${error.message}',
      );
      return AuthResult.failure(registrationErrorMessage(error));
    } on PostgrestException catch (error) {
      debugPrint(
        '[SupabaseAuthService] Registration database request failed: '
        'code=${error.code}, message=${error.message}',
      );
      return AuthResult.failure(
        'Galmeen gara kuusdeetaa hin geenye (${error.code}). '
        '${_safeDatabaseMessage(error.message)}',
      );
    } catch (error) {
      debugPrint(
        '[SupabaseAuthService] Registration failed '
        '(${error.runtimeType}): $error',
      );
      return AuthResult.failure(
        "Galmeen hin milkoofne. Supabase fi interneetii sakatta'aa, achiis deebisaa yaalaa.",
      );
    }
  }

  String _safeDatabaseMessage(String message) {
    final normalized = message.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalized.isEmpty) return 'Supabase/RLS fi filannoo galmee sakatta\'aa.';
    return normalized.length <= 180
        ? normalized
        : '${normalized.substring(0, 177)}...';
  }

  /// Temporary email/password development recovery path.
  Future<bool> requestPasswordReset(String email) async {
    final client = _client;
    if (client == null || !isValidEmail(email)) return false;
    try {
      await client.auth.resetPasswordForEmail(email.trim());
      return true;
    } on AuthException catch (error) {
      debugPrint(
        '[SupabaseAuthService] Password reset failed: '
        'code=${error.code}, message=${error.message}',
      );
      return false;
    } catch (error) {
      debugPrint(
        '[SupabaseAuthService] Password reset failed (${error.runtimeType}).',
      );
      return false;
    }
  }

  UserRole _mapRole(String? role) {
    switch (role) {
      case 'teacher':
        return UserRole.teacher;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.student;
    }
  }
}
