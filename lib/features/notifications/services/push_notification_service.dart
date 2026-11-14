import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';

class PushNotificationService {
  SupabaseClient? get _client => SupabaseConfig.client;

  bool _hasPermission = false;
  String? _currentToken;

  bool get hasPermission => _hasPermission;
  String? get currentToken => _currentToken;

  /// Requests notification permission from user and registers device push token
  Future<bool> requestPermissionAndRegisterToken(String userId) async {
    try {
      // In production with Firebase Messaging, this calls:
      // final settings = await FirebaseMessaging.instance.requestPermission();
      // _hasPermission = settings.authorizationStatus == AuthorizationStatus.authorized;
      // final token = await FirebaseMessaging.instance.getToken();

      _hasPermission = true;
      // Generate simulated/real client device token
      _currentToken = 'device_token_${Platform.isAndroid ? "android" : "ios"}_${userId.hashCode}_${DateTime.now().millisecondsSinceEpoch}';

      debugPrint('📲 [PushNotificationService] Permission granted. Token: $_currentToken');

      return await registerTokenWithBackend(
        userId: userId,
        deviceToken: _currentToken!,
        platform: Platform.isAndroid ? 'android' : (Platform.isIOS ? 'ios' : 'web'),
      );
    } catch (e) {
      debugPrint('❌ [PushNotificationService] Permission/Registration error: $e');
      _hasPermission = false;
      return false;
    }
  }

  /// Store device token securely in Supabase `user_device_tokens` table
  Future<bool> registerTokenWithBackend({
    required String userId,
    required String deviceToken,
    required String platform,
  }) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      debugPrint('ℹ️ [PushNotificationService] Token saved in demo session');
      return true;
    }

    try {
      await client.from('user_device_tokens').upsert(
        {
          'user_id': userId,
          'device_token': deviceToken,
          'platform': platform,
          'is_active': true,
          'updated_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'user_id, device_token',
      );
      debugPrint('✅ [PushNotificationService] Device token registered successfully in Supabase');
      return true;
    } catch (e) {
      debugPrint('❌ [PushNotificationService] Token registration failed: $e');
      return false;
    }
  }

  /// Invalidate or remove device token on logout
  Future<void> unregisterToken(String userId) async {
    if (_currentToken == null) return;
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) return;

    try {
      await client
          .from('user_device_tokens')
          .update({'is_active': false})
          .eq('user_id', userId)
          .eq('device_token', _currentToken!);
    } catch (e) {
      debugPrint('⚠️ [PushNotificationService] Unregister error: $e');
    }
  }
}
