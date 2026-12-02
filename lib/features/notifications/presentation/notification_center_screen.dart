import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/models/notification_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../courses/presentation/courses_list_screen.dart';
import '../../exams/presentation/exams_list_screen.dart';
import '../../home/presentation/beeksisa_screen.dart';
import '../../qa/presentation/qa_list_screen.dart';
import '../../subscriptions/presentation/subscription_plans_screen.dart';
import '../providers/notifications_provider.dart';
import '../services/notifications_service.dart';

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  State<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null && userId.isNotEmpty) {
        // Refresh on entry so notifications created while the app was open
        // appear even if Realtime delivery was delayed or unavailable.
        context.read<NotificationsProvider>().initialize(userId);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<NotificationsProvider>().loadMore();
    }
  }

  void _showNotificationDetailModal(
    BuildContext context,
    NotificationModel notif,
    AppLocalizations loc,
  ) {
    // Mark as read
    if (!notif.isRead) {
      context.read<NotificationsProvider>().markAsRead(notif.id);
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final langProv = context.read<LanguageProvider>();
        return Directionality(
          textDirection: langProv.textDirection,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _getCategoryIconBadge(notif.category, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _getCategoryLabel(notif.category, loc),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                    ),
                    Text(
                      _formatDate(notif.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  _notificationText(notif.title, loc),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary(context),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  _notificationText(notif.message, loc),
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 24),
                if (_hasDestination(notif)) ...[
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D3823),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(loc.translate('openDestination')),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _navigateToDestination(context, notif);
                    },
                  ),
                  const SizedBox(height: 10),
                ],
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(loc.translate('close')),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _hasDestination(NotificationModel notif) {
    return notif.category == NotificationCategory.qaReply ||
        notif.category == NotificationCategory.learningMaterial ||
        notif.category == NotificationCategory.examMeeting ||
        notif.category == NotificationCategory.payment ||
        notif.category == NotificationCategory.announcement;
  }

  String _notificationText(String value, AppLocalizations loc) {
    const localizedKeys = {
      'qaAssignmentNotificationTitle',
      'qaAssignmentNotificationMessage',
      'qaAnswerNotificationTitle',
      'qaAnswerNotificationMessage',
    };
    return localizedKeys.contains(value) ? loc.translate(value) : value;
  }

  void _navigateToDestination(BuildContext context, NotificationModel notif) {
    switch (notif.category) {
      case NotificationCategory.qaReply:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF0D3823),
                title: Text(AppLocalizations.of(context).translate('qa')),
              ),
              body: QaListScreen(initialQuestionId: notif.relatedEntityId),
            ),
          ),
        );
        break;
      case NotificationCategory.learningMaterial:
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const CoursesListScreen()));
        break;
      case NotificationCategory.examMeeting:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF0D3823),
                title: const Text('Qormaata'),
              ),
              body: const ExamsListScreen(),
            ),
          ),
        );
        break;
      case NotificationCategory.payment:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SubscriptionPlansScreen()),
        );
        break;
      case NotificationCategory.announcement:
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const BeeksisaScreen()));
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bakki kun ammaaf hin argamu.')),
        );
        break;
    }
  }

  Widget _getCategoryIconBadge(
    NotificationCategory category, {
    double size = 16,
  }) {
    IconData icon;
    Color color;

    switch (category) {
      case NotificationCategory.qaReply:
        icon = Icons.question_answer_rounded;
        color = const Color(0xFF0D3823);
        break;
      case NotificationCategory.learningMaterial:
        icon = Icons.menu_book_rounded;
        color = const Color(0xFF10B981);
        break;
      case NotificationCategory.examMeeting:
        icon = Icons.event_note_rounded;
        color = const Color(0xFF6366F1);
        break;
      case NotificationCategory.payment:
        icon = Icons.account_balance_wallet_rounded;
        color = const Color(0xFFC5A059);
        break;
      case NotificationCategory.announcement:
        icon = Icons.campaign_rounded;
        color = const Color(0xFFEA580C);
        break;
      case NotificationCategory.community:
        icon = Icons.forum_rounded;
        color = const Color(0xFF0D3823);
        break;
      case NotificationCategory.general:
        icon = Icons.notifications_rounded;
        color = const Color(0xFF64748B);
        break;
    }

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: size),
    );
  }

  String _getCategoryLabel(
    NotificationCategory category,
    AppLocalizations loc,
  ) {
    switch (category) {
      case NotificationCategory.qaReply:
        return loc.translate('filterQaReply');
      case NotificationCategory.learningMaterial:
        return loc.translate('filterLearningMaterial');
      case NotificationCategory.examMeeting:
        return loc.translate('filterExamMeeting');
      case NotificationCategory.payment:
        return loc.translate('filterPayment');
      case NotificationCategory.announcement:
        return loc.translate('filterAnnouncement');
      case NotificationCategory.community:
        return loc.translate('communityFeedTitle');
      case NotificationCategory.general:
        return 'General';
    }
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m dura';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h dura';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d dura';
    } else {
      return DateFormat('dd/MM/yyyy').format(dt);
    }
  }

  Future<void> _showPreferencesSheet(BuildContext context) async {
    final userId =
        context.read<AuthProvider>().currentUser?.id ?? 'student_001';
    final service = NotificationsService();
    final prefs = await service.getPreferences(userId);
    if (!context.mounted) return;
    await showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBg(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Filannoo Ergaalee (Preferences)',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary(context),
                ),
              ),
              const SizedBox(height: 8),
              ...prefs.entries.map(
                (entry) => SwitchListTile(
                  dense: true,
                  activeColor: AppColors.primary,
                  title: Text(entry.key.replaceAll('_', ' ').toUpperCase()),
                  value: entry.value,
                  onChanged: (val) =>
                      setModalState(() => prefs[entry.key] = val),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  await service.savePreferences(userId, prefs);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Olkaa\'i (Save)'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifProv = context.watch<NotificationsProvider>();
    final langProv = context.watch<LanguageProvider>();
    final loc = AppLocalizations.of(context);

    final filters = [
      {'label': loc.translate('filterAll'), 'type': 'all', 'cat': null},
      {'label': loc.translate('filterUnread'), 'type': 'unread', 'cat': null},
      {
        'label': loc.translate('filterQaReply'),
        'type': 'cat',
        'cat': NotificationCategory.qaReply,
      },
      {
        'label': loc.translate('filterLearningMaterial'),
        'type': 'cat',
        'cat': NotificationCategory.learningMaterial,
      },
      {
        'label': loc.translate('filterExamMeeting'),
        'type': 'cat',
        'cat': NotificationCategory.examMeeting,
      },
      {
        'label': loc.translate('filterPayment'),
        'type': 'cat',
        'cat': NotificationCategory.payment,
      },
      {
        'label': loc.translate('filterAnnouncement'),
        'type': 'cat',
        'cat': NotificationCategory.announcement,
      },
    ];

    return Directionality(
      textDirection: langProv.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg(context),
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            loc.translate('notificationsTitle'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Preferences',
              icon: const Icon(Icons.tune_rounded, color: Colors.white),
              onPressed: () => _showPreferencesSheet(context),
            ),
            if (notifProv.unreadCount > 0)
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFC5A059),
                ),
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: Text(
                  loc.translate('markAllAsRead'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () => notifProv.markAllAsRead(),
              ),
          ],
        ),
        body: Column(
          children: [
            // Search Bar
            Container(
              color: AppColors.cardBg(context),
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Barbaadi (Search notifications)...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.surfaceBg(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.border(context)),
                  ),
                ),
                onChanged: (val) => notifProv.setSearchQuery(val),
              ),
            ),
            // Filter Pills Bar
            Container(
              height: 48,
              color: AppColors.cardBg(context),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                itemCount: filters.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final f = filters[idx];
                  final isAll = f['type'] == 'all';
                  final isUnread = f['type'] == 'unread';

                  final isSelected = isAll
                      ? (notifProv.selectedCategory == null &&
                            !notifProv.unreadOnly)
                      : isUnread
                      ? notifProv.unreadOnly
                      : notifProv.selectedCategory == f['cat'];

                  return ChoiceChip(
                    label: Text(
                      f['label'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondary(context),
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surfaceBg(context),
                    onSelected: (val) {
                      if (isAll) {
                        notifProv.setCategoryFilter(null);
                      } else if (isUnread) {
                        notifProv.setUnreadOnly(true);
                      } else {
                        notifProv.setCategoryFilter(
                          f['cat'] as NotificationCategory?,
                        );
                      }
                    },
                  );
                },
              ),
            ),
            Divider(
              height: 1,
              thickness: 0.8,
              color: AppColors.border(context),
            ),

            // Notifications List
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => notifProv.fetchNotifications(refresh: true),
                child: notifProv.isLoading && notifProv.notifications.isEmpty
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : notifProv.notifications.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEAF1EC),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.notifications_off_outlined,
                                  size: 36,
                                  color: Color(0xFF0D3823),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                loc.translate('noNotifications'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0D3823),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                loc.translate('noNotificationsSubtitle'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(14),
                        itemCount:
                            notifProv.notifications.length +
                            (notifProv.hasMore ? 1 : 0),
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          if (index == notifProv.notifications.length) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF0D3823),
                                  ),
                                ),
                              ),
                            );
                          }

                          final item = notifProv.notifications[index];
                          return Dismissible(
                            key: Key(item.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDC2626),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.white,
                              ),
                            ),
                            onDismissed: (_) {
                              notifProv.deleteNotification(item.id);
                            },
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => _showNotificationDetailModal(
                                context,
                                item,
                                loc,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: item.isRead
                                      ? Colors.white
                                      : const Color(0xFFF0FDF4),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: item.isRead
                                        ? const Color(0xFFE2E8F0)
                                        : const Color(0xFF86EFAC),
                                    width: item.isRead ? 1.0 : 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.02),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _getCategoryIconBadge(item.category),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                _getCategoryLabel(
                                                  item.category,
                                                  loc,
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF0D3823),
                                                ),
                                              ),
                                              Row(
                                                children: [
                                                  Text(
                                                    _formatDate(item.createdAt),
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      color: Color(0xFF94A3B8),
                                                    ),
                                                  ),
                                                  if (!item.isRead) ...[
                                                    const SizedBox(width: 6),
                                                    Container(
                                                      width: 8,
                                                      height: 8,
                                                      decoration:
                                                          const BoxDecoration(
                                                            color: Color(
                                                              0xFF22C55E,
                                                            ),
                                                            shape:
                                                                BoxShape.circle,
                                                          ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 4),
                                          Text(
                                            _notificationText(item.title, loc),
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: item.isRead
                                                  ? FontWeight.w600
                                                  : FontWeight.bold,
                                              color: AppColors.textPrimary(
                                                context,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _notificationText(
                                              item.message,
                                              loc,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              height: 1.4,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
