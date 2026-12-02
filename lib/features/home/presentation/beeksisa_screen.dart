import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/models/announcement_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../courses/presentation/courses_list_screen.dart';
import '../../notifications/presentation/admin_announcements_screen.dart';
import '../../notifications/services/announcements_service.dart';

enum _AnnouncementFilter { all, unread, important, acknowledged }

class BeeksisaScreen extends StatefulWidget {
  final bool guestOnly;

  const BeeksisaScreen({super.key, this.guestOnly = false});

  @override
  State<BeeksisaScreen> createState() => _BeeksisaScreenState();
}

class _BeeksisaScreenState extends State<BeeksisaScreen> {
  final AnnouncementsService _service = AnnouncementsService();
  final TextEditingController _searchCtrl = TextEditingController();
  List<AnnouncementModel> _announcements = [];
  bool _isLoading = true;
  String _searchQuery = '';
  _AnnouncementFilter _filter = _AnnouncementFilter.all;

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAnnouncements() async {
    setState(() => _isLoading = true);
    final list = await _service.getStudentAnnouncements();

    if (mounted) {
      setState(() {
        _announcements = list.where((a) => !a.isExpired).toList();
        _isLoading = false;
      });
    }
  }

  Map<String, Color> _getBadgeColors(AnnouncementAudienceType type) {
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

  String _audienceLabel(AnnouncementModel item, AppLocalizations loc) {
    if (item.audienceReferenceName != null &&
        item.audienceReferenceName!.trim().isNotEmpty) {
      return item.audienceReferenceName!;
    }
    switch (item.audienceType) {
      case AnnouncementAudienceType.all:
        return loc.translate('announcementAudienceAll');
      case AnnouncementAudienceType.studentGroup:
        return loc.translate('announcementAudienceGroup');
      default:
        return item.audienceType.value;
    }
  }

  List<AnnouncementModel> _filteredAnnouncements(
    String studentId,
    String langCode,
  ) {
    final q = _searchQuery.trim().toLowerCase();
    return _announcements.where((item) {
      if (q.isNotEmpty) {
        final title = item.getLocalizedTitle(langCode).toLowerCase();
        final msg = item.getLocalizedMessage(langCode).toLowerCase();
        if (!title.contains(q) && !msg.contains(q)) return false;
      }
      switch (_filter) {
        case _AnnouncementFilter.all:
          return true;
        case _AnnouncementFilter.unread:
          return !_service.isReadByStudent(item.id, studentId);
        case _AnnouncementFilter.important:
          return item.isImportant || item.requiresAcknowledgement;
        case _AnnouncementFilter.acknowledged:
          return _service.isAcknowledgedByStudent(item.id, studentId);
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final langProv = context.watch<LanguageProvider>();
    final loc = AppLocalizations.of(context);
    final authProv = context.watch<AuthProvider>();
    final user = authProv.currentUser;
    final bool isAdmin =
        !widget.guestOnly && user != null && user.role == UserRole.admin;
    final studentId = user?.id ?? 'student_demo';
    final langCode = langProv.currentLocale.languageCode;
    final isRtl = langProv.textDirection == TextDirection.rtl;
    final filtered = _filteredAnnouncements(studentId, langCode);

    return Directionality(
      textDirection: langProv.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg(context),
        body: Column(
          children: [
            // Modern 2030 Header Banner
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.22),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.campaign_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.translate('announcementsHeaderTitle'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          loc.translate('announcementsHeaderSubtitle'),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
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
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppColors.goldAccent,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        loc.translate('adminAnnouncementsManager'),
                        style: const TextStyle(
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
                      child: Text(
                        loc.translate('openBtn'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Search & Filter Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: loc.translate('announcementSearchHint'),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
              ),
            ),

            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildFilterChip(
                    label: loc.translate('announcementFilterAll'),
                    selected: _filter == _AnnouncementFilter.all,
                    onTap: () =>
                        setState(() => _filter = _AnnouncementFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: loc.translate('announcementFilterUnread'),
                    selected: _filter == _AnnouncementFilter.unread,
                    onTap: () =>
                        setState(() => _filter = _AnnouncementFilter.unread),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: loc.translate('announcementFilterImportant'),
                    selected: _filter == _AnnouncementFilter.important,
                    onTap: () =>
                        setState(() => _filter = _AnnouncementFilter.important),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: loc.translate('announcementFilterAcknowledged'),
                    selected: _filter == _AnnouncementFilter.acknowledged,
                    onTap: () => setState(
                      () => _filter = _AnnouncementFilter.acknowledged,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),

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
                    : filtered.isEmpty
                    ? ListView(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(40),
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
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary(context),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  loc.translate('noAnnouncementsEmptyHint'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final badgeColors = _getBadgeColors(
                            item.audienceType,
                          );
                          final isAck = _service.isAcknowledgedByStudent(
                            item.id,
                            studentId,
                          );
                          final isRead = _service.isReadByStudent(
                            item.id,
                            studentId,
                          );
                          final title = item.getLocalizedTitle(langCode);
                          final message = item.getLocalizedMessage(langCode);

                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _openAnnouncementDetail(item),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: AppColors.cardBg(context),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: item.isImportant
                                      ? AppColors.amberGold.withValues(
                                          alpha: 0.7,
                                        )
                                      : !isRead
                                      ? AppColors.primary.withValues(alpha: 0.5)
                                      : AppColors.border(context),
                                  width: item.isImportant || !isRead
                                      ? 1.5
                                      : 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: AppColors.isDark(context)
                                          ? 0.25
                                          : 0.04,
                                    ),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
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
                                                _audienceLabel(item, loc),
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w800,
                                                  color: badgeColors['text'],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (item.isImportant) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: item.priority == 'urgent'
                                                  ? AppColors.rubyBg
                                                  : AppColors.amberBg,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              item.priority == 'urgent'
                                                  ? loc.translate(
                                                      'announcementUrgentBadge',
                                                    )
                                                  : loc.translate(
                                                      'announcementImportantBadge',
                                                    ),
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w800,
                                                color: item.priority == 'urgent'
                                                    ? AppColors.rubyRed
                                                    : AppColors.amberGold,
                                              ),
                                            ),
                                          ),
                                        ],
                                        if (!isRead) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.statusApprovedBg,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              loc.translate(
                                                'announcementNewBadge',
                                              ),
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                        const Spacer(),
                                        if (item.publishedAt != null)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.surfaceBg(
                                                context,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.calendar_today_rounded,
                                                  size: 10,
                                                  color:
                                                      AppColors.textSecondary(
                                                        context,
                                                      ),
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '${item.publishedAt!.day}/${item.publishedAt!.month}/${item.publishedAt!.year}',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        AppColors.textSecondary(
                                                          context,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      title,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        height: isRtl ? 1.45 : 1.3,
                                        color: AppColors.textPrimary(context),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      message,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: isRtl ? 1.6 : 1.45,
                                        color: AppColors.textSecondary(context),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Text(
                                          isAck
                                              ? loc.translate(
                                                  'announcementReadAck',
                                                )
                                              : loc.translate(
                                                  'announcementTapToRead',
                                                ),
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: isAck
                                                ? AppColors.primary
                                                : AppColors.textSecondary(
                                                    context,
                                                  ),
                                          ),
                                        ),
                                        if (!isAck) ...[
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 13,
                                            color: AppColors.textSecondary(
                                              context,
                                            ),
                                          ),
                                        ],
                                      ],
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

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? AppColors.primary : AppColors.textSecondary(context),
      ),
    );
  }

  Future<void> _openAnnouncementDetail(AnnouncementModel item) async {
    final user = context.read<AuthProvider>().currentUser;
    final loc = AppLocalizations.of(context);
    final langProv = context.read<LanguageProvider>();
    final langCode = langProv.currentLocale.languageCode;
    final isRtl = langProv.textDirection == TextDirection.rtl;
    final studentId = user?.id ?? 'student_demo';
    final studentName = user?.fullName ?? 'Student';

    await _service.markAsRead(
      announcementId: item.id,
      studentId: studentId,
      studentName: studentName,
    );
    if (mounted) setState(() {});
    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBg(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        var acknowledged = _service.isAcknowledgedByStudent(
          item.id,
          studentId,
        );
        return Directionality(
          textDirection: langProv.textDirection,
          child: StatefulBuilder(
            builder: (ctx, setModalState) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Chip(
                          label: Text(
                            _audienceLabel(item, loc),
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.getLocalizedTitle(langCode),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        height: isRtl ? 1.45 : 1.3,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    if (item.publishedAt != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${item.publishedAt!.day}/${item.publishedAt!.month}/${item.publishedAt!.year}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                    ],
                    if (item.imageUrl != null &&
                        item.imageUrl!.trim().isNotEmpty) ...[
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.network(
                          item.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      item.getLocalizedMessage(langCode),
                      style: TextStyle(
                        fontSize: 14,
                        height: isRtl ? 1.65 : 1.55,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    if (item.attachmentUrl != null &&
                        item.attachmentUrl!.trim().isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceBg(context),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border(context)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.attach_file_rounded,
                              color: AppColors.primary,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.attachmentName ??
                                    loc.translate('announcementAttachment'),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (item.relatedCourseId != null &&
                        item.relatedCourseId!.trim().isNotEmpty) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.menu_book_rounded),
                          label: Text(loc.translate('announcementOpenCourse')),
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => CoursesListScreen(
                                  guestOnly: widget.guestOnly,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: acknowledged
                              ? Colors.grey.shade600
                              : AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: Icon(
                          acknowledged
                              ? Icons.check_circle_rounded
                              : Icons.verified_outlined,
                        ),
                        label: Text(
                          acknowledged
                              ? loc.translate('announcementAckDone')
                              : loc.translate('announcementAckAction'),
                        ),
                        onPressed: acknowledged
                            ? null
                            : () async {
                                await _service.acknowledgeAnnouncement(
                                  announcementId: item.id,
                                  studentId: studentId,
                                  studentName: studentName,
                                );
                                setModalState(() => acknowledged = true);
                                if (mounted) setState(() {});
                              },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
