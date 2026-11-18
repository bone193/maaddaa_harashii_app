import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/models/announcement_model.dart';
import '../../../core/models/community_post_model.dart';
import '../../../core/models/community_report_model.dart';
import '../../../core/models/staff_permission_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/presentation/welcome_gateway_screen.dart';
import '../../community/presentation/create_post_screen.dart';
import '../../project_support/presentation/admin/personal_project_support_admin_screen.dart';
import '../../courses/presentation/admin_content_management_screen.dart';
import '../../subscriptions/presentation/admin_payment_dashboard_screen.dart';
import '../../notifications/presentation/admin_announcements_screen.dart';
import '../../qa/presentation/qa_admin_dashboard_screen.dart';
import '../../exams/presentation/teacher_exam_management_screen.dart';
import 'registration_administration_screen.dart';
import '../providers/admin_management_provider.dart';

class UnifiedAdminDashboardScreen extends StatefulWidget {
  const UnifiedAdminDashboardScreen({super.key});

  @override
  State<UnifiedAdminDashboardScreen> createState() =>
      _UnifiedAdminDashboardScreenState();
}

class _UnifiedAdminDashboardScreenState
    extends State<UnifiedAdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().currentUser;
      if (user?.role == UserRole.admin || SupabaseConfig.demoDataEnabled) {
        context.read<AdminManagementProvider>().loadDashboardData();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // --- Read Tracking Dialog for Announcements ---
  void _showReadTrackingDialog(
    AnnouncementModel ann,
    AdminManagementProvider adminProv,
    AppLocalizations loc,
  ) {
    final reads = adminProv.getAnnouncementReadRecords(ann.id);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.mark_email_read_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.translate('announcementReadTrackingTitle'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          ann.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Summary Stats
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildTrackingStat(
                      'Dubbisa',
                      '${reads.length}',
                      AppColors.primary,
                    ),
                    _buildTrackingStat(
                      'Mirkaneessa ("I Read")',
                      '${reads.where((r) => r.isAcknowledged).length}',
                      AppColors.emeraldGreen,
                    ),
                    _buildTrackingStat(
                      'Kan Hin Dubbisne',
                      '14', // Mock unread from audience
                      const Color(0xFF64748B),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Text(
                loc.translate('individualReadersList'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: reads.isEmpty
                    ? Center(
                        child: Text(
                          loc.translate('noReadersYet'),
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 13,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: reads.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final r = reads[index];
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: AppColors.primaryContainer,
                              child: const Icon(
                                Icons.person,
                                size: 16,
                                color: AppColors.primary,
                              ),
                            ),
                            title: Text(
                              r.studentName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            subtitle: Text(
                              'Dubbise: ${r.readAt.hour}:${r.readAt.minute.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            trailing: r.isAcknowledged
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDDF5E6),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      'Dubbiseera ✔',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF087A45),
                                      ),
                                    ),
                                  )
                                : const Text(
                                    'Hin Mirkaneessine',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrackingStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final langProv = context.watch<LanguageProvider>();
    final loc = AppLocalizations.of(context);
    final adminProv = context.watch<AdminManagementProvider>();
    final authProv = context.watch<AuthProvider>();
    final user = authProv.currentUser;

    if (user?.role != UserRole.admin && !SupabaseConfig.demoDataEnabled) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0F172A),
          foregroundColor: Colors.white,
          title: Text(loc.translate('unifiedAdminDashboardTitle')),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              loc.translate('accessDeniedAdmin'),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Directionality(
      textDirection: langProv.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: const Color(0xFF0F172A), // Institutional Admin Dark
          elevation: 0,
          title: Text(
            loc.translate('unifiedAdminDashboardTitle'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(
                Icons.menu_book_rounded,
                color: AppColors.goldAccent,
                size: 20,
              ),
              tooltip: 'Course and lesson management',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AdminContentManagementScreen(),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(
                Icons.payments_rounded,
                color: AppColors.goldAccent,
                size: 20,
              ),
              tooltip: 'Payment and subscription management',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AdminPaymentDashboardScreen(),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(
                Icons.campaign_rounded,
                color: AppColors.goldAccent,
                size: 20,
              ),
              tooltip: 'Announcements and notifications',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AdminAnnouncementsScreen(),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(
                Icons.question_answer_rounded,
                color: AppColors.goldAccent,
                size: 20,
              ),
              tooltip: 'Q&A management',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const QaAdminDashboardScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(
                Icons.assignment_rounded,
                color: AppColors.goldAccent,
                size: 20,
              ),
              tooltip: 'Exam management',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TeacherExamManagementScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(
                Icons.hub_outlined,
                color: AppColors.goldAccent,
                size: 20,
              ),
              tooltip: 'Registration and locations',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const RegistrationAdministrationScreen(),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(
                Icons.laptop_chromebook_rounded,
                color: AppColors.goldAccent,
                size: 20,
              ),
              tooltip: 'Deeggarsa Pirojektii Dhuunfaa',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PersonalProjectSupportAdminScreen(),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: Colors.white),
              tooltip: 'Logout',
              onPressed: () async {
                await context.read<AuthProvider>().logout();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) => const WelcomeGatewayScreen(),
                  ),
                  (route) => false,
                );
              },
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: AppColors.goldAccent,
            indicatorWeight: 3,
            labelColor: AppColors.goldAccent,
            unselectedLabelColor: Colors.white70,
            labelStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
            tabs: [
              Tab(
                icon: const Icon(Icons.groups_rounded, size: 18),
                text: loc.translate('adminTabCommunity'),
              ),
              Tab(
                icon: const Icon(Icons.campaign_rounded, size: 18),
                text: loc.translate('adminTabAnnouncements'),
              ),
              Tab(
                icon: const Icon(Icons.analytics_rounded, size: 18),
                text: loc.translate('adminTabAnalytics'),
              ),
              Tab(
                icon: const Icon(Icons.manage_accounts_rounded, size: 18),
                text: loc.translate('adminTabRoles'),
              ),
              Tab(
                icon: const Icon(Icons.shield_rounded, size: 18),
                text: loc.translate('adminTabModeration'),
              ),
              Tab(
                icon: const Icon(Icons.receipt_long_rounded, size: 18),
                text: loc.translate('adminTabAuditLogs'),
              ),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildCommunityManagementTab(adminProv, user, loc),
            _buildAnnouncementManagementTab(adminProv, user, loc),
            _buildAnalyticsTab(adminProv, user, loc),
            _buildRolesPermissionsTab(adminProv, user, loc),
            _buildModerationTab(adminProv, user, loc),
            _buildAuditLogsTab(adminProv, loc),
          ],
        ),
      ),
    );
  }

  // --- TAB 1: COMMUNITY MANAGEMENT ---
  Widget _buildCommunityManagementTab(
    AdminManagementProvider adminProv,
    UserModel? user,
    AppLocalizations loc,
  ) {
    final pending = adminProv.pendingCommunityApprovals;
    final published = adminProv.allCommunityPosts
        .where((p) => p.status == CommunityPostStatus.published)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildOverviewPanel(adminProv),
          const SizedBox(height: 16),
          // Pending Approvals Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${loc.translate('pendingApprovalsTitle')} (${pending.length})',
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: Text(
                  loc.translate('createPostBtn'),
                  style: const TextStyle(fontSize: 11),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CreatePostScreen()),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (pending.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                loc.translate('noPendingApprovals'),
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12.5,
                ),
              ),
            )
          else
            ...pending.map(
              (p) => _buildPendingApprovalCard(p, adminProv, user, loc),
            ),

          const SizedBox(height: 20),

          // Published Posts Section
          Text(
            '${loc.translate('publishedPostsTitle')} (${published.length})',
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          ...published.map(
            (p) => _buildPublishedPostRow(p, adminProv, user, loc),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewPanel(AdminManagementProvider adminProv) {
    final overview = adminProv.overview;
    if (overview == null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Row(
          children: [
            Icon(Icons.cloud_off_rounded, color: Color(0xFFD97706)),
            SizedBox(width: 8),
            Expanded(child: Text('Overview data cloud irraa hin mirkanoofne.')),
          ],
        ),
      );
    }

    final cards = <MapEntry<String, String>>[
      MapEntry('Barattoota', '${overview.students}'),
      MapEntry('Barsiisota', '${overview.teachers}'),
      MapEntry('Courses', '${overview.courses}'),
      MapEntry('Lessons', '${overview.lessons}'),
      MapEntry('Free lessons', '${overview.freeLessons}'),
      MapEntry('Paid active', '${overview.activeSubscriptions}'),
      MapEntry('Payment pending', '${overview.pendingPayments}'),
      MapEntry('Revenue', '${overview.approvedRevenue.toStringAsFixed(0)} ETB'),
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dashboard overview', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cards.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 2.7,
            ),
            itemBuilder: (_, index) => Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(cards[index].key, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                  Text(cards[index].value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingApprovalCard(
    CommunityPostModel post,
    AdminManagementProvider adminProv,
    UserModel? user,
    AppLocalizations loc,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.hourglass_top_rounded,
                  color: Color(0xFFD97706),
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  'Barsiisaa: ${post.authorName}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Text(
                  post.category.value.replaceAll('_', ' ').toUpperCase(),
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              post.title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              post.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.rubyRed,
                    side: const BorderSide(color: AppColors.rubyRed),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 16),
                  label: Text(loc.translate('rejectBtn')),
                  onPressed: () {
                    _showRejectPostDialog(post, adminProv, user, loc);
                  },
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 16),
                  label: Text(loc.translate('approveBtn')),
                  onPressed: () async {
                    await adminProv.approveCommunityPost(
                      postId: post.id,
                      adminId: user?.id ?? 'admin_001',
                      adminName: user?.fullName ?? 'Sheikh Dawid',
                      adminRole: user?.role ?? UserRole.admin,
                    );
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(loc.translate('postApprovedSuccess')),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showRejectPostDialog(
    CommunityPostModel post,
    AdminManagementProvider adminProv,
    UserModel? user,
    AppLocalizations loc,
  ) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('rejectPostTitle')),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: loc.translate('rejectionReasonHint'),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.rubyRed),
            onPressed: () async {
              final reason = reasonCtrl.text.trim();
              if (reason.isEmpty) return;
              await adminProv.rejectCommunityPost(
                postId: post.id,
                adminId: user?.id ?? 'admin_001',
                adminName: user?.fullName ?? 'Sheikh Dawid',
                adminRole: user?.role ?? UserRole.admin,
                reason: reason,
              );
              if (mounted) Navigator.of(ctx).pop();
            },
            child: Text(loc.translate('confirmReject')),
          ),
        ],
      ),
    );
  }

  Widget _buildPublishedPostRow(
    CommunityPostModel post,
    AdminManagementProvider adminProv,
    UserModel? user,
    AppLocalizations loc,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${post.authorName} • Deebii: ${post.totalReactions} • Yaada: ${post.commentsCount}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              post.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              size: 18,
              color: post.isPinned
                  ? AppColors.goldAccent
                  : const Color(0xFF64748B),
            ),
            tooltip: post.isPinned
                ? loc.translate('unpinPost')
                : loc.translate('pinPost'),
            onPressed: () {
              adminProv.togglePinPost(
                postId: post.id,
                adminId: user?.id ?? 'admin_001',
                adminName: user?.fullName ?? 'Admin',
              );
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: AppColors.rubyRed,
            ),
            tooltip: loc.translate('archivePost'),
            onPressed: () {
              adminProv.removePost(
                postId: post.id,
                adminId: user?.id ?? 'admin_001',
                adminName: user?.fullName ?? 'Admin',
                reason: 'Admin moderation removal',
              );
            },
          ),
        ],
      ),
    );
  }

  // --- TAB 2: ANNOUNCEMENT MANAGEMENT & READ TRACKING ---
  Widget _buildAnnouncementManagementTab(
    AdminManagementProvider adminProv,
    UserModel? user,
    AppLocalizations loc,
  ) {
    final list = adminProv.announcements;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${loc.translate('announcementsListTitle')} (${list.length})',
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                ),
                icon: const Icon(Icons.add_alert_rounded, size: 16),
                label: Text(
                  loc.translate('newAnnouncementBtn'),
                  style: const TextStyle(fontSize: 11),
                ),
                onPressed: () =>
                    _showCreateAnnouncementDialog(adminProv, user, loc),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ...list.map((ann) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: ListTile(
                title: Text(
                  ann.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
                subtitle: Text(
                  'Haala: ${ann.status.value.toUpperCase()} • Dubbistoota: ${ann.readCount}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF64748B),
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.query_stats_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      tooltip: loc.translate('viewReadTracking'),
                      onPressed: () =>
                          _showReadTrackingDialog(ann, adminProv, loc),
                    ),
                    if (ann.status == AnnouncementStatus.published)
                      IconButton(
                        icon: const Icon(
                          Icons.archive_outlined,
                          color: Color(0xFF64748B),
                          size: 18,
                        ),
                        tooltip: loc.translate('archiveAnnouncement'),
                        onPressed: () => adminProv.archiveAnnouncement(ann.id),
                      )
                    else
                      IconButton(
                        icon: const Icon(
                          Icons.restart_alt_rounded,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        tooltip: loc.translate('reactivateAnnouncement'),
                        onPressed: () =>
                            adminProv.reactivateAnnouncement(ann.id),
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showCreateAnnouncementDialog(
    AdminManagementProvider adminProv,
    UserModel? user,
    AppLocalizations loc,
  ) {
    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    bool requiresAck = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(loc.translate('newAnnouncementBtn')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: loc.translate('title'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: msgCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: loc.translate('message'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      loc.translate('requiresAcknowledgementLabel'),
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: requiresAck,
                    onChanged: (val) =>
                        setModalState(() => requiresAck = val ?? false),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(loc.translate('cancel')),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                onPressed: () async {
                  if (titleCtrl.text.trim().isEmpty) return;
                  await adminProv.createAnnouncement(
                    title: titleCtrl.text.trim(),
                    message: msgCtrl.text.trim(),
                    adminUserId: user?.id ?? 'admin_001',
                    status: AnnouncementStatus.published,
                    requiresAcknowledgement: requiresAck,
                  );
                  if (mounted) Navigator.of(ctx).pop();
                },
                child: Text(loc.translate('publish')),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- TAB 3: REPORTS & ANALYTICS ---
  Widget _buildAnalyticsTab(
    AdminManagementProvider adminProv,
    UserModel? user,
    AppLocalizations loc,
  ) {
    final rep = adminProv.analyticsReport;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Export Actions Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.translate('analyticsOverviewTitle'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                    ),
                    icon: const Icon(Icons.table_chart_rounded, size: 14),
                    label: const Text('CSV', style: TextStyle(fontSize: 11)),
                    onPressed: () async {
                      await adminProv.exportReportCsv(
                        exporterId: user?.id ?? 'admin_001',
                        exporterName: user?.fullName ?? 'Sheikh Dawid',
                        exporterRole: user?.role ?? UserRole.admin,
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(loc.translate('csvExportSuccess')),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                    ),
                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 14),
                    label: const Text('PDF', style: TextStyle(fontSize: 11)),
                    onPressed: () async {
                      await adminProv.exportReportPdf(
                        exporterId: user?.id ?? 'admin_001',
                        exporterName: user?.fullName ?? 'Sheikh Dawid',
                        exporterRole: user?.role ?? UserRole.admin,
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(loc.translate('pdfExportSuccess')),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // High-Level Stat Cards
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.15,
            children: [
              _buildStatCard(
                'Postiiwwan',
                '${rep?.totalPosts ?? 0}',
                AppColors.primary,
              ),
              _buildStatCard(
                'Deebii (React)',
                '${rep?.totalReactions ?? 0}',
                AppColors.rubyRed,
              ),
              _buildStatCard(
                'Yaada (Comm)',
                '${rep?.totalComments ?? 0}',
                AppColors.emeraldGreen,
              ),
              _buildStatCard(
                'Ilaalame',
                '${rep?.totalViews ?? 0}',
                AppColors.sapphireBlue,
              ),
              _buildStatCard(
                'Beeksisa',
                '${rep?.totalAnnouncements ?? 0}',
                AppColors.amberGold,
              ),
              _buildStatCard(
                'Dubbisa %',
                '${rep?.averageReadRate ?? 0}%',
                const Color(0xFF0F766E),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Breakdown Cards
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ilaalcha Sadarkaa Barnootaatiin (Views by Level)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 10),
                ...?rep?.viewsByAcademicLevel.entries.map((e) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          e.key,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF475569),
                          ),
                        ),
                        Text(
                          '${e.value} views',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB 4: USER & ROLE PERMISSIONS (RBAC) ---
  Widget _buildRolesPermissionsTab(
    AdminManagementProvider adminProv,
    UserModel? user,
    AppLocalizations loc,
  ) {
    final staff = adminProv.staffList;

    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: staff.length,
      itemBuilder: (context, index) {
        final s = staff[index];
        final isSuspended = s.status == StaffAccountStatus.suspended;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isSuspended ? AppColors.rubyRed : const Color(0xFFE2E8F0),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: isSuspended
                          ? AppColors.rubyBg
                          : AppColors.primaryContainer,
                      child: Icon(
                        s.isSuperAdmin
                            ? Icons.stars_rounded
                            : Icons.school_rounded,
                        color: isSuspended
                            ? AppColors.rubyRed
                            : AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                s.fullName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                ),
                              ),
                              if (s.isSuperAdmin) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.goldAccent.withOpacity(
                                      0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Super Admin',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFB45309),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            '${s.title ?? s.role.name.toUpperCase()} • verification: ${s.verificationStatus}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Lifecycle toggle button
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded, size: 18),
                      onSelected: (val) {
                        if (val == 'approve') {
                          adminProv.setTeacherVerification(
                            teacherId: s.id,
                            adminId: user?.id ?? '',
                            status: 'approved',
                            reason: 'Teacher verified by administrator.',
                          );
                        } else if (val == 'reject') {
                          adminProv.setTeacherVerification(
                            teacherId: s.id,
                            adminId: user?.id ?? '',
                            status: 'rejected',
                            reason: 'Teacher verification rejected by administrator.',
                          );
                        } else if (val == 'assign') {
                          _showTeacherAssignmentDialog(s, user, adminProv);
                        } else if (val == 'suspend') {
                          adminProv.setStaffAccountStatus(
                            adminId: user?.id ?? 'admin_001',
                            adminName: user?.fullName ?? 'Admin',
                            teacherId: s.id,
                            newStatus: StaffAccountStatus.suspended,
                            reason: 'Hojiin yeroof dhaabbateera.',
                          );
                        } else if (val == 'activate') {
                          adminProv.setStaffAccountStatus(
                            adminId: user?.id ?? 'admin_001',
                            adminName: user?.fullName ?? 'Admin',
                            teacherId: s.id,
                            newStatus: StaffAccountStatus.active,
                            reason: 'Herregni deebisee banameera.',
                          );
                        }
                      },
                      itemBuilder: (ctx) => [
                        if (s.verificationStatus != 'approved')
                          const PopupMenuItem(
                            value: 'approve',
                            child: Text('Teacher verify godhi'),
                          ),
                        if (s.verificationStatus == 'pending')
                          const PopupMenuItem(
                            value: 'reject',
                            child: Text('Verification diddi'),
                          ),
                        if (s.verificationStatus == 'approved')
                          const PopupMenuItem(
                            value: 'assign',
                            child: Text('Course itti ramadi'),
                          ),
                        if (s.status == StaffAccountStatus.active)
                          const PopupMenuItem(
                            value: 'suspend',
                            child: Text('Herrega Dhaabi (Suspend)'),
                          )
                        else
                          const PopupMenuItem(
                            value: 'activate',
                            child: Text('Deebisii Bani (Activate)'),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Granular Teacher Permission Switches (Section 7)
                const Text(
                  'Heeyyamoota Barsiisaa (Teacher Permissions):',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: StaffPermission.values.map((perm) {
                    final hasPerm = s.hasPermission(perm);
                    return FilterChip(
                      label: Text(
                        perm.name,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: hasPerm
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: hasPerm
                              ? Colors.white
                              : const Color(0xFF475569),
                        ),
                      ),
                      selected: hasPerm,
                      selectedColor: AppColors.primary,
                      backgroundColor: const Color(0xFFF1F5F9),
                      onSelected: s.isSuperAdmin
                          ? null // Super Admin has all permissions
                          : (selected) {
                              final updated = Set<StaffPermission>.from(
                                s.permissions,
                              );
                              if (selected) {
                                updated.add(perm);
                              } else {
                                updated.remove(perm);
                              }
                              adminProv.updateTeacherPermissions(
                                adminId: user?.id ?? 'admin_001',
                                adminName: user?.fullName ?? 'Admin',
                                teacherId: s.id,
                                newPermissions: updated,
                                reason: 'RBAC update via Admin Dashboard',
                              );
                            },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showTeacherAssignmentDialog(
    StaffMemberModel teacher,
    UserModel? admin,
    AdminManagementProvider adminProv,
  ) async {
    final courses = await adminProv.fetchAssignableCourses();
    if (!mounted) return;
    if (courses == null || courses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Course active ta’e hin argamne ykn cloud hin jiru.')),
      );
      return;
    }
    String selectedCourse = courses.first['id']!;
    final assigned = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text('Course ${teacher.fullName}tti ramadi'),
          content: DropdownButtonFormField<String>(
            value: selectedCourse,
            items: courses
                .map((course) => DropdownMenuItem(
                      value: course['id'],
                      child: Text(course['title'] ?? ''),
                    ))
                .toList(),
            onChanged: (value) {
              if (value != null) setDialogState(() => selectedCourse = value);
            },
            decoration: const InputDecoration(labelText: 'Course', border: OutlineInputBorder()),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final ok = await adminProv.assignTeacherToCourse(
                  teacherId: teacher.id,
                  courseId: selectedCourse,
                  adminId: admin?.id ?? '',
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext, ok);
              },
              child: const Text('Assign'),
            ),
          ],
        ),
      ),
    );
    if (assigned == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Teacher course irratti ramadameera.')),
      );
    }
  }

  // --- TAB 5: MODERATION & REPORTS ---
  Widget _buildModerationTab(
    AdminManagementProvider adminProv,
    UserModel? user,
    AppLocalizations loc,
  ) {
    final reports = adminProv.pendingReports;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${loc.translate('moderationQueueTitle')} (${reports.length})',
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          if (reports.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                loc.translate('noPendingReports'),
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12.5,
                ),
              ),
            )
          else
            ...reports.map((rep) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.rubyBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              rep.category.value
                                  .replaceAll('_', ' ')
                                  .toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.rubyRed,
                              ),
                            ),
                          ),
                          Text(
                            'Gabaase: ${rep.reporterName} (Protected)',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Barataa Himatame: ${rep.reportedUserName}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sababa: ${rep.reason}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              adminProv.resolveReport(
                                reportId: rep.id,
                                moderatorId: user?.id ?? 'admin_001',
                                moderatorName: user?.fullName ?? 'Admin',
                                moderatorRole: user?.role ?? UserRole.admin,
                                action: ModerationActionType.dismiss,
                                notes: 'Sababa gahaa waan hin qabneef kuffifameera.',
                              );
                            },
                            child: Text(loc.translate('dismissReport')),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.rubyRed,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                            ),
                            onPressed: () {
                              adminProv.resolveReport(
                                reportId: rep.id,
                                moderatorId: user?.id ?? 'admin_001',
                                moderatorName: user?.fullName ?? 'Admin',
                                moderatorRole: user?.role ?? UserRole.admin,
                                action: ModerationActionType.removeContent,
                                notes: 'Qabiyyee seera ala waan ta\'eef haqameera.',
                              );
                            },
                            child: Text(loc.translate('removeContentAction')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  // --- TAB 6: AUDIT LOGS ---
  Widget _buildAuditLogsTab(
    AdminManagementProvider adminProv,
    AppLocalizations loc,
  ) {
    final logs = adminProv.auditLogs;

    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: logs.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final log = logs[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.security_rounded,
                  size: 16,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${log.action} • ${log.entityType}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'HoJJetaa: ${log.userName} (${log.userRole.name})',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    if (log.reason != null && log.reason!.isNotEmpty)
                      Text(
                        'Sababa: ${log.reason}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF475569),
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                '${log.timestamp.hour}:${log.timestamp.minute.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
