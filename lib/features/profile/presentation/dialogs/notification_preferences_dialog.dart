import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/notification_preferences_model.dart';
import '../../providers/profile_provider.dart';

class NotificationPreferencesDialog extends StatelessWidget {
  const NotificationPreferencesDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const NotificationPreferencesDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileProv = context.watch<ProfileProvider>();
    final prefs = profileProv.profile?.notificationPreferences ?? const NotificationPreferences();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.notifications_active_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ),
                      SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          'Qindaa\'ina Beeksisaa',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary(context),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded),
                ),
              ],
            ),
            SizedBox(height: 6),
            Text(
              'Beeksisa kam akka isin dhaqqabu filadhaa:',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context)),
            ),
            SizedBox(height: 14),

            // Toggles
            Material(
              color: const Color(0xFFF8FAFC),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: AppColors.border(context)),
              ),
              child: Column(
                children: [
                  _buildSwitch(
                    title: 'Darsiilee fi Barnoota Haaraa',
                    subtitle: 'Yeroo darsiin haaraan fe\'amu beeksisa argadhu',
                    icon: Icons.menu_book_rounded,
                    value: prefs.learningMaterials,
                    onChanged: (val) => profileProv.toggleNotificationPreference('learningMaterials', val),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildSwitch(
                    title: 'Deebii Gaaffii fi Deebii (Q&A)',
                    subtitle: 'Yeroo barsiisaan deebii kennu beeksisa argadhu',
                    icon: Icons.question_answer_rounded,
                    value: prefs.qaReplies,
                    onChanged: (val) => profileProv.toggleNotificationPreference('qaReplies', val),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildSwitch(
                    title: 'Qormaata fi Qabxiiwwan',
                    subtitle: 'Yeroo qormaataa fi gabaasa qabxii hordofi',
                    icon: Icons.assignment_turned_in_rounded,
                    value: prefs.examAnnouncements,
                    onChanged: (val) => profileProv.toggleNotificationPreference('examAnnouncements', val),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildSwitch(
                    title: 'Walga\'ii fi Sagantaalee Dhaabbataa',
                    subtitle: 'Sagantaalee idilee fi gorsa Sheekh Dawid Shune',
                    icon: Icons.event_available_rounded,
                    value: prefs.meetingAnnouncements,
                    onChanged: (val) => profileProv.toggleNotificationPreference('meetingAnnouncements', val),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildSwitch(
                    title: 'Kaffaltii fi Haaromsa Waggaa',
                    subtitle: 'Mirkaneessa kaffaltii fi xumura miseensummaa',
                    icon: Icons.payment_rounded,
                    value: prefs.paymentNotifications,
                    onChanged: (val) => profileProv.toggleNotificationPreference('paymentNotifications', val),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildSwitch(
                    title: 'Beeksisa Waliigalaa',
                    subtitle: 'Oduuwwan ijoo dhaabbata Maaddaa Haraashii',
                    icon: Icons.campaign_rounded,
                    value: prefs.generalAnnouncements,
                    onChanged: (val) => profileProv.toggleNotificationPreference('generalAnnouncements', val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Filannoo Olkaa\'i', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitch({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Builder(
      builder: (context) => SwitchListTile(
        dense: true,
        secondary: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppColors.accent(context).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.accent(context), size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary(context)),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary(context)),
        ),
        value: value,
        activeColor: AppColors.accent(context),
        onChanged: onChanged,
      ),
    );
  }
}
