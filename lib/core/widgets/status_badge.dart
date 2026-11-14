import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/user_model.dart';
import '../localization/app_localizations.dart';

class StatusBadge extends StatelessWidget {
  final SubscriptionStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    Color bg;
    Color fg;
    IconData icon;
    String text;

    switch (status) {
      case SubscriptionStatus.approved:
        bg = AppColors.statusApprovedBg;
        fg = AppColors.statusApproved;
        icon = Icons.verified_rounded;
        text = loc.translate('approved');
        break;
      case SubscriptionStatus.pending:
        bg = AppColors.statusPendingBg;
        fg = AppColors.statusPending;
        icon = Icons.hourglass_top_rounded;
        text = loc.translate('pending');
        break;
      case SubscriptionStatus.rejected:
        bg = AppColors.statusRejectedBg;
        fg = AppColors.statusRejected;
        icon = Icons.cancel_outlined;
        text = loc.translate('rejected');
        break;
      case SubscriptionStatus.expired:
        bg = AppColors.statusRejectedBg;
        fg = AppColors.statusRejected;
        icon = Icons.event_busy_rounded;
        text = loc.translate('statusExpired');
        break;
      case SubscriptionStatus.none:
        bg = AppColors.dividerLight;
        fg = AppColors.statusLocked;
        icon = Icons.lock_outline_rounded;
        text = loc.translate('visitor');
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
