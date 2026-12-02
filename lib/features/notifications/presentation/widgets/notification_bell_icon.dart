import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../providers/notifications_provider.dart';
import '../notification_center_screen.dart';

class NotificationBellIcon extends StatelessWidget {
  final Color iconColor;
  final double size;

  const NotificationBellIcon({
    super.key,
    this.iconColor = Colors.white,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    final notifProv = context.watch<NotificationsProvider>();
    final unreadCount = notifProv.unreadCount;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: Icon(
            unreadCount > 0
                ? Icons.notifications_active_rounded
                : Icons.notifications_none_rounded,
            color: iconColor,
            size: size,
          ),
          tooltip: AppLocalizations.of(context).translate('notifications'),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const NotificationCenterScreen(),
              ),
            );
          },
        ),
        if (unreadCount > 0)
          PositionedDirectional(
            end: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFC5A059),
                shape: unreadCount < 10 ? BoxShape.circle : BoxShape.rectangle,
                borderRadius: unreadCount >= 10
                    ? BorderRadius.circular(10)
                    : null,
                border: Border.all(color: const Color(0xFF0D3823), width: 1.5),
              ),
              constraints: const BoxConstraints(
                minWidth: 18,
                minHeight: 18,
              ),
              child: Center(
                child: Text(
                  unreadCount > 99 ? '99+' : '$unreadCount',
                  style: const TextStyle(
                    color: Color(0xFF0D3823),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
