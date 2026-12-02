import 'package:flutter/material.dart';
import '../../../core/models/notification_model.dart';
import '../services/notifications_service.dart';

class NotificationsProvider with ChangeNotifier {
  final NotificationsService _service = NotificationsService();

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _errorMessage;

  // Filtering & Pagination
  NotificationCategory? _selectedCategory;
  bool _unreadOnly = false;
  String _searchQuery = '';
  int _currentPage = 1;
  bool _hasMore = true;
  String? _currentUserId;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  NotificationCategory? get selectedCategory => _selectedCategory;
  bool get unreadOnly => _unreadOnly;
  String get searchQuery => _searchQuery;
  bool get hasMore => _hasMore;

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    fetchNotifications(refresh: true);
  }

  /// Initialize and load notifications for user
  Future<void> initialize(String userId) async {
    _currentUserId = userId;
    _currentPage = 1;
    _hasMore = true;
    await fetchNotifications(refresh: true);
    await updateUnreadCount();

    // Subscribe to Supabase Realtime updates
    _service.subscribeToRealtime(
      userId: userId,
      onNewNotification: (newNotif) {
        if (_notifications.any((n) => n.id == newNotif.id)) return;
        _notifications.insert(0, newNotif);
        if (!newNotif.isRead) _unreadCount++;
        notifyListeners();
      },
      onUpdated: () {
        updateUnreadCount();
        fetchNotifications(refresh: true);
      },
    );
  }

  /// Fetch notifications with current filters
  Future<void> fetchNotifications({bool refresh = false}) async {
    if (_currentUserId == null) return;
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final list = await _service.getNotifications(
        userId: _currentUserId!,
        page: _currentPage,
        pageSize: 15,
        category: _selectedCategory,
        unreadOnly: _unreadOnly,
        searchQuery: _searchQuery,
      );

      if (refresh) {
        _notifications = list;
      } else {
        _notifications.addAll(list);
      }

      _hasMore = list.length >= 15;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load next page for pagination
  Future<void> loadMore() async {
    if (_isLoading || !_hasMore) return;
    _currentPage++;
    await fetchNotifications(refresh: false);
  }

  /// Update unread badge count
  Future<void> updateUnreadCount() async {
    if (_currentUserId == null) return;
    _unreadCount = await _service.getUnreadCount(_currentUserId!);
    notifyListeners();
  }

  /// Set category filter
  void setCategoryFilter(NotificationCategory? category) {
    _selectedCategory = category;
    _unreadOnly = false;
    fetchNotifications(refresh: true);
  }

  /// Toggle unread-only filter
  void setUnreadOnly(bool unreadOnly) {
    _unreadOnly = unreadOnly;
    if (unreadOnly) _selectedCategory = null;
    fetchNotifications(refresh: true);
  }

  /// Mark single notification as read
  Future<void> markAsRead(String notificationId) async {
    final success = await _service.markAsRead(notificationId);
    if (success) {
      final idx = _notifications.indexWhere((n) => n.id == notificationId);
      if (idx != -1 && !_notifications[idx].isRead) {
        _notifications[idx] = _notifications[idx].copyWith(
          isRead: true,
          readAt: DateTime.now(),
        );
        if (_unreadCount > 0) _unreadCount--;
        notifyListeners();
      }
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    if (_currentUserId == null) return;
    final success = await _service.markAllAsRead(_currentUserId!);
    if (success) {
      for (int i = 0; i < _notifications.length; i++) {
        _notifications[i] = _notifications[i].copyWith(
          isRead: true,
          readAt: DateTime.now(),
        );
      }
      _unreadCount = 0;
      notifyListeners();
    }
  }

  /// Delete notification
  Future<void> deleteNotification(String notificationId) async {
    final success = await _service.deleteNotification(notificationId);
    if (success) {
      final removed = _notifications.firstWhere(
        (n) => n.id == notificationId,
        orElse: () => _notifications.first,
      );
      if (!removed.isRead && _unreadCount > 0) _unreadCount--;
      _notifications.removeWhere((n) => n.id == notificationId);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _service.unsubscribeRealtime();
    super.dispose();
  }
}
