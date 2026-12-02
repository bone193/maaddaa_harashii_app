import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/notification_model.dart';

class NotificationsService {
  SupabaseClient? get _client => SupabaseConfig.client;
  RealtimeChannel? _realtimeChannel;

  static final Map<String, Map<String, bool>> _demoPreferences = {};

  /// Fetch notifications for user with pagination, category, unread, and search filtering
  Future<List<NotificationModel>> getNotifications({
    required String userId,
    int page = 1,
    int pageSize = 15,
    NotificationCategory? category,
    bool unreadOnly = false,
    String? searchQuery,
  }) async {
    final client = _client;
    final trimmedQuery = searchQuery?.trim() ?? '';

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return [];
      return _getDemoNotifications(
        category: category,
        unreadOnly: unreadOnly,
        searchQuery: trimmedQuery,
        page: page,
        pageSize: pageSize,
      );
    }

    try {
      final from = (page - 1) * pageSize;
      final to = from + pageSize - 1;

      var query = client
          .from('notifications')
          .select()
          .eq('recipient_user_id', userId);

      if (unreadOnly) {
        query = query.eq('is_read', false);
      }

      if (category != null) {
        query = query.eq('category', category.value);
      }

      if (trimmedQuery.isNotEmpty) {
        query = query.or(
          'title.ilike.%$trimmedQuery%,message.ilike.%$trimmedQuery%',
        );
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(from, to);

      final items = (response as List<dynamic>)
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
      if (page == 1 && !unreadOnly && category == null && trimmedQuery.isEmpty) {
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(
            'cached_notifications_$userId',
            jsonEncode(items.map((e) => e.toJson()).toList()),
          );
        } catch (_) {}
      }
      return items;
    } catch (e) {
      debugPrint('⚠️ [NotificationsService] Failed to load notifications: $e');
      if (page == 1 && !unreadOnly && category == null && trimmedQuery.isEmpty) {
        try {
          final prefs = await SharedPreferences.getInstance();
          final cached = prefs.getString('cached_notifications_$userId');
          if (cached != null && cached.isNotEmpty) {
            final decoded = jsonDecode(cached) as List<dynamic>;
            return decoded
                .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
                .toList();
          }
        } catch (_) {}
      }
      return [];
    }
  }

  /// Get unread notification count for badge
  Future<int> getUnreadCount(String userId) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return 0;
      return _demoNotifications.where((n) => !n.isRead).length;
    }

    try {
      final response = await client
          .from('notifications')
          .select('id')
          .eq('recipient_user_id', userId)
          .eq('is_read', false);

      return (response as List<dynamic>).length;
    } catch (e) {
      debugPrint('⚠️ [NotificationsService] Failed to get unread count: $e');
      return 0;
    }
  }

  /// Mark single notification as read
  Future<bool> markAsRead(String notificationId) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      final idx = _demoNotifications.indexWhere((n) => n.id == notificationId);
      if (idx != -1) {
        _demoNotifications[idx] = _demoNotifications[idx].copyWith(
          isRead: true,
          readAt: DateTime.now(),
        );
      }
      return true;
    }

    try {
      await client
          .from('notifications')
          .update({
            'is_read': true,
            'read_at': DateTime.now().toIso8601String(),
          })
          .eq('id', notificationId);
      return true;
    } catch (e) {
      debugPrint('❌ [NotificationsService] Failed to mark as read: $e');
      return false;
    }
  }

  /// Mark all notifications as read for current student
  Future<bool> markAllAsRead(String userId) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      for (int i = 0; i < _demoNotifications.length; i++) {
        _demoNotifications[i] = _demoNotifications[i].copyWith(
          isRead: true,
          readAt: DateTime.now(),
        );
      }
      return true;
    }

    try {
      await client
          .from('notifications')
          .update({
            'is_read': true,
            'read_at': DateTime.now().toIso8601String(),
          })
          .eq('recipient_user_id', userId)
          .eq('is_read', false);
      return true;
    } catch (e) {
      debugPrint('❌ [NotificationsService] Failed to mark all as read: $e');
      return false;
    }
  }

  /// Delete notification
  Future<bool> deleteNotification(String notificationId) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      _demoNotifications.removeWhere((n) => n.id == notificationId);
      return true;
    }

    try {
      await client.from('notifications').delete().eq('id', notificationId);
      return true;
    } catch (e) {
      debugPrint('❌ [NotificationsService] Failed to delete notification: $e');
      return false;
    }
  }

  /// Create notification (Q&A reply, payment, new course material, etc.)
  /// Deduplicates automatically when [preventDuplicate] is true and both
  /// [relatedEntityType] and [relatedEntityId] are provided.
  Future<bool> createNotification({
    required String recipientUserId,
    required String title,
    required String message,
    required NotificationCategory category,
    String? relatedEntityType,
    String? relatedEntityId,
    bool preventDuplicate = true,
  }) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      if (preventDuplicate &&
          relatedEntityType != null &&
          relatedEntityId != null) {
        final exists = _demoNotifications.any(
          (n) =>
              n.recipientUserId == recipientUserId &&
              n.category == category &&
              n.relatedEntityType == relatedEntityType &&
              n.relatedEntityId == relatedEntityId,
        );
        if (exists) return true;
      }
      final newNotif = NotificationModel(
        id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
        recipientUserId: recipientUserId,
        title: title,
        message: message,
        category: category,
        relatedEntityType: relatedEntityType,
        relatedEntityId: relatedEntityId,
        isRead: false,
        createdAt: DateTime.now(),
      );
      _demoNotifications.insert(0, newNotif);
      return true;
    }

    try {
      if (preventDuplicate &&
          relatedEntityType != null &&
          relatedEntityId != null) {
        final existing = await client
            .from('notifications')
            .select('id')
            .eq('recipient_user_id', recipientUserId)
            .eq('category', category.value)
            .eq('related_entity_type', relatedEntityType)
            .eq('related_entity_id', relatedEntityId)
            .limit(1);
        if ((existing as List<dynamic>).isNotEmpty) {
          return true;
        }
      }
      await client.from('notifications').insert({
        'recipient_user_id': recipientUserId,
        'title': title,
        'message': message,
        'category': category.value,
        'related_entity_type': relatedEntityType,
        'related_entity_id': relatedEntityId,
        'is_read': false,
      });
      return true;
    } catch (e) {
      debugPrint('❌ [NotificationsService] Failed to create notification: $e');
      return false;
    }
  }

  /// Fetch notification preferences for a user (with safe defaults)
  Future<Map<String, bool>> getPreferences(String userId) async {
    const defaults = {
      'qa_replies': true,
      'learning_materials': true,
      'exams_meetings': true,
      'payments': true,
      'announcements': true,
      'community': true,
    };
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      return {...defaults, ...?_demoPreferences[userId]};
    }
    try {
      final row = await client
          .from('notification_preferences')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      if (row == null) return Map<String, bool>.from(defaults);
      return {
        'qa_replies': row['qa_replies'] as bool? ?? true,
        'learning_materials': row['learning_materials'] as bool? ?? true,
        'exams_meetings': row['exams_meetings'] as bool? ?? true,
        'payments': row['payments'] as bool? ?? true,
        'announcements': row['announcements'] as bool? ?? true,
        'community': row['community'] as bool? ?? true,
      };
    } catch (e) {
      debugPrint('⚠️ [NotificationsService] Preferences fetch error: $e');
      return Map<String, bool>.from(defaults);
    }
  }

  /// Persist notification preferences for a user
  Future<bool> savePreferences(
    String userId,
    Map<String, bool> preferences,
  ) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      _demoPreferences[userId] = Map<String, bool>.from(preferences);
      return true;
    }
    try {
      await client.from('notification_preferences').upsert({
        'user_id': userId,
        'qa_replies': preferences['qa_replies'] ?? true,
        'learning_materials': preferences['learning_materials'] ?? true,
        'exams_meetings': preferences['exams_meetings'] ?? true,
        'payments': preferences['payments'] ?? true,
        'announcements': preferences['announcements'] ?? true,
        'community': preferences['community'] ?? true,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id');
      return true;
    } catch (e) {
      debugPrint('❌ [NotificationsService] Preferences save error: $e');
      return false;
    }
  }

  /// Admin only: Fetch recent notifications across users for delivery monitoring
  Future<List<NotificationModel>> getAdminRecentNotifications({
    NotificationCategory? category,
    String? searchQuery,
    int limit = 50,
  }) async {
    final client = _client;
    final trimmed = searchQuery?.trim().toLowerCase() ?? '';
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return [];
      var list = _demoNotifications.toList();
      if (category != null) {
        list = list.where((n) => n.category == category).toList();
      }
      if (trimmed.isNotEmpty) {
        list = list
            .where(
              (n) =>
                  n.title.toLowerCase().contains(trimmed) ||
                  n.message.toLowerCase().contains(trimmed),
            )
            .toList();
      }
      return list.take(limit).toList();
    }
    try {
      var query = client.from('notifications').select();
      if (category != null) {
        query = query.eq('category', category.value);
      }
      if (trimmed.isNotEmpty) {
        query = query.or('title.ilike.%$trimmed%,message.ilike.%$trimmed%');
      }
      final response = await query
          .order('created_at', ascending: false)
          .limit(limit);
      return (response as List<dynamic>)
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('⚠️ [NotificationsService] Admin fetch error: $e');
      return [];
    }
  }

  /// Subscribe to Supabase Realtime channel for live notifications
  void subscribeToRealtime({
    required String userId,
    required Function(NotificationModel) onNewNotification,
    required Function() onUpdated,
  }) {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) return;

    try {
      unsubscribeRealtime();

      _realtimeChannel = client
          .channel('public:notifications:$userId')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'notifications',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'recipient_user_id',
              value: userId,
            ),
            callback: (payload) {
              if (payload.eventType == PostgresChangeEvent.insert) {
                final notif = NotificationModel.fromJson(payload.newRecord);
                onNewNotification(notif);
              } else {
                onUpdated();
              }
            },
          )
          .subscribe();

      debugPrint(
        '📡 [NotificationsService] Subscribed to Realtime notifications for $userId',
      );
    } catch (e) {
      debugPrint('⚠️ [NotificationsService] Realtime subscription error: $e');
    }
  }

  /// Unsubscribe from Supabase Realtime channel cleanly
  void unsubscribeRealtime() {
    if (_realtimeChannel != null) {
      try {
        _client?.removeChannel(_realtimeChannel!);
        _realtimeChannel = null;
        debugPrint(
          '🔌 [NotificationsService] Unsubscribed from Realtime notifications',
        );
      } catch (_) {}
    }
  }

  // --- Demo Starter Notifications for Testing & Offline Evaluation ---
  static final List<NotificationModel> _demoNotifications = [
    NotificationModel(
      id: 'demo-notif-1',
      recipientUserId: 'student_001',
      title: 'Deebii Gaaffii: Sheekh Daawud Mohammed Shune',
      message: 'Gaaffii keessan kan waa\'ee "Bu\'uuraalee Tawhiidaa" irratti dhiheessitaniif deebiin kennameera. Seenaa ilaalaa.',
      category: NotificationCategory.qaReply,
      relatedEntityType: 'question',
      relatedEntityId: 'q-101',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(minutes: 12)),
    ),
    NotificationModel(
      id: 'demo-notif-2',
      recipientUserId: 'student_001',
      title: 'Barnoota Haaraa: Darsii Fiqhii Kutaa 4ffaa',
      message: 'Koorsoota keessatti darsiin "Sharxiiwwan Salaataa" jedhu barattoota Sadarkaa 1ffaaf banameera.',
      category: NotificationCategory.learningMaterial,
      relatedEntityType: 'course',
      relatedEntityId: 'c-201',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    NotificationModel(
      id: 'demo-notif-3',
      recipientUserId: 'student_001',
      title: 'Qormaata Semisteera 1ffaa',
      message: 'Qormaanni Fiqhii fi Seenaa Islaamaa Guyyaa Dilbata dhufu sa\'aatii 3:00 irratti eegala. Qophii godhaa.',
      category: NotificationCategory.examMeeting,
      relatedEntityType: 'exam',
      relatedEntityId: 'ex-301',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    NotificationModel(
      id: 'demo-notif-4',
      recipientUserId: 'student_001',
      title: 'Kaffaltii Mirkanaa\'e (Payment Approved)',
      message: 'Kaffaltiin waggaa 500 ETB milkaa\'inaan mirkanaa\'ee miseensummaan keessan guyyaa 365\'f haaromeera.',
      category: NotificationCategory.payment,
      relatedEntityType: 'payment',
      relatedEntityId: 'sub-401',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      readAt: DateTime.now().subtract(const Duration(hours: 22)),
    ),
    NotificationModel(
      id: 'demo-notif-5',
      recipientUserId: 'student_001',
      title: 'Beeksisa Dhaabbataa: Baga Ganna Haaraa Geessan',
      message: 'Sagantaan barnoota amantii Islaamaa MAADDAA HARAASHII SHEEKH ADAM TUULA barattoota hundaaf banameera.',
      category: NotificationCategory.announcement,
      relatedEntityType: 'announcement',
      relatedEntityId: 'anc-501',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      readAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  List<NotificationModel> _getDemoNotifications({
    NotificationCategory? category,
    bool unreadOnly = false,
    String searchQuery = '',
    int page = 1,
    int pageSize = 15,
  }) {
    var filtered = _demoNotifications.toList();

    if (unreadOnly) {
      filtered = filtered.where((n) => !n.isRead).toList();
    }

    if (category != null) {
      filtered = filtered.where((n) => n.category == category).toList();
    }

    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (n) =>
                n.title.toLowerCase().contains(q) ||
                n.message.toLowerCase().contains(q),
          )
          .toList();
    }

    final from = (page - 1) * pageSize;
    if (from >= filtered.length) return [];
    final to = (from + pageSize > filtered.length)
        ? filtered.length
        : from + pageSize;
    return filtered.sublist(from, to);
  }
}
