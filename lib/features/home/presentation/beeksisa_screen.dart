import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/models/announcement_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../notifications/presentation/admin_announcements_screen.dart';
import '../../notifications/services/announcements_service.dart';

class BeeksisaScreen extends StatefulWidget {
  final bool guestOnly;

  const BeeksisaScreen({super.key, this.guestOnly = false});

  @override
  State<BeeksisaScreen> createState() => _BeeksisaScreenState();
}

class _BeeksisaScreenState extends State<BeeksisaScreen> {
  final AnnouncementsService _service = AnnouncementsService();
  List<AnnouncementModel> _announcements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  Future<void> _loadAnnouncements() async {
    setState(() => _isLoading = true);
    final authProv = context.read<AuthProvider>();
    final profile = authProv.currentProfile;

    final list = await _service.getStudentAnnouncements(
      academicLevelId: profile?.academicLevelId,
      kebeleId: profile?.kebeleId,
      villageId: profile?.villageId,
    );

    if (mounted) {
      setState(() {
        _announcements = list;
        _isLoading = false;
      });
    }
  }

  Map<String, Color> _getBadgeColors(AnnouncementAudienceType type, int index) {
    switch (type) {
      case AnnouncementAudienceType.all:
        return {
          'text': AppColors.sapphireBlue,
          'bg': AppColors.sapphireBg,
          'border': AppColors.sapphireBorder,
        };
      case AnnouncementAudienceType.academicLevel:
      case AnnouncementAudienceType.course:
      case AnnouncementAudienceType.studentGroup:
        return {
          'text': AppColors.emeraldGreen,
          'bg': AppColors.emeraldBg,
          'border': AppColors.emeraldBorder,
        };
      case AnnouncementAudienceType.kebele:
      case AnnouncementAudienceType.village:
        return {
          'text': AppColors.amberGold,
          'bg': AppColors.amberBg,
          'border': AppColors.amberBorder,
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final langProv = context.watch<LanguageProvider>();
    final loc = AppLocalizations.of(context);
    final authProv = context.watch<AuthProvider>();
    final user = authProv.currentUser;
    final bool isAdmin = !widget.guestOnly &&
        user != null &&
        user.role == UserRole.admin;

    return Directionality(
      textDirection: langProv.textDirection,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Column(
          children: [
            // Decorative Header Banner
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF15803D), Color(0xFF166534)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF15803D).withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.campaign_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Beeksisa fi Ergaawwan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Odeeffannoo dhaabbataa fi beeksisa darsiilee',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Admin Shortcut Banner if administrator is logged in
            if (isAdmin)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.goldAccent, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppColors.goldAccent,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Bulchiinsa Beeksisaa (Admin Manager)',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.goldAccent,
                        foregroundColor: const Color(0xFF0F172A),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AdminAnnouncementsScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Bani',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Announcements List
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _loadAnnouncements,
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : _announcements.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: AppColors.sapphireBg,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.sapphireBorder,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.campaign_outlined,
                                  size: 38,
                                  color: AppColors.sapphireBlue,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                loc.translate('noNotifications'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimaryLight,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Beeksisni haaraan yeroo ba\'u asitti mul\'ata.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: _announcements.length,
                        itemBuilder: (context, index) {
                          final item = _announcements[index];
                          final badgeColors = _getBadgeColors(
                            item.audienceType,
                            index,
                          );

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                                width: 1.1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: badgeColors['bg'],
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: badgeColors['border']!,
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.tag_rounded,
                                              size: 11,
                                              color: badgeColors['text'],
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              item.audienceType ==
                                                      AnnouncementAudienceType
                                                          .all
                                                  ? 'Waliigala'
                                                  : item.audienceType.value,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w900,
                                                color: badgeColors['text'],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (item.publishedAt != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF1F5F9),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.calendar_today_rounded,
                                                size: 10,
                                                color: AppColors
                                                    .textSecondaryLight,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${item.publishedAt!.day}/${item.publishedAt!.month}/${item.publishedAt!.year}',
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors
                                                      .textSecondaryLight,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textPrimaryLight,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.message,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      height: 1.45,
                                      color: AppColors.textSecondaryLight,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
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
