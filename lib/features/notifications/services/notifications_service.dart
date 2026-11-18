import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/notification_model.dart';

class NotificationsService {
  SupabaseClient? get _client => SupabaseConfig.client;
  RealtimeChannel? _realtimeChannel;

  /// Fetch notifications for student with pagination and category filtering
  Future<List<NotificationModel>> getNotifications({
    required String userId,
    int page = 1,
    int pageSize = 15,
    NotificationCategory? category,
    bool unreadOnly = false,
  }) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return [];
      return _getDemoNotifications(
        category: category,
        unreadOnly: unreadOnly,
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

      final response = await query
          .order('created_at', ascending: false)
          .range(from, to);

      return (response as List<dynamic>)
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('⚠️ [NotificationsService] Failed to load notifications: $e');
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
  Future<bool> createNotification({
    required String recipientUserId,
    required String title,
    required String message,
    required NotificationCategory category,
    String? relatedEntityType,
    String? relatedEntityId,
  }) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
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

    final from = (page - 1) * pageSize;
    if (from >= filtered.length) return [];
    final to = (from + pageSize > filtered.length)
        ? filtered.length
        : from + pageSize;
    return filtered.sublist(from, to);
  }
}
