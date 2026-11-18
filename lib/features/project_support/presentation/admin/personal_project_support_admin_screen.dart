import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/models/project_support_models.dart';
import '../../providers/project_support_admin_provider.dart';

class PersonalProjectSupportAdminScreen extends StatefulWidget {
  const PersonalProjectSupportAdminScreen({super.key});

  @override
  State<PersonalProjectSupportAdminScreen> createState() =>
      _PersonalProjectSupportAdminScreenState();
}

class _PersonalProjectSupportAdminScreenState
    extends State<PersonalProjectSupportAdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final user = context.watch<AuthProvider>().currentUser;
    if (user?.role != UserRole.admin && !SupabaseConfig.demoDataEnabled) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          title: const Text('Bulchiinsa Deeggarsa Pirojektii Dhuunfaa'),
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
    final adminProv = context.watch<ProjectSupportAdminProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bulchiinsa Deeggarsa Pirojektii Dhuunfaa',
              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: adminProv.pageSettings.lifecycleStatus == PageLifecycleStatus.active
                        ? AppColors.emeraldGreen
                        : AppColors.amberGold,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'Haala: ${adminProv.pageSettings.lifecycleStatus.name.toUpperCase()} • Qopheessaa Qofa',
                  style: const TextStyle(color: Color(0xFFDDF5E6), fontSize: 10.5),
                ),
              ],
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.goldAccent,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: const Color(0xFFB4D8C2),
          tabs: [
            Tab(
              icon: const Icon(Icons.dashboard_rounded, size: 18),
              text: 'Overview (${adminProv.newRequestsCount} New)',
            ),
            const Tab(
              icon: const Icon(Icons.account_balance_rounded, size: 18),
              text: 'Payment Setup',
            ),
            const Tab(
              icon: const Icon(Icons.assignment_rounded, size: 18),
              text: 'Project Requests',
            ),
            const Tab(
              icon: const Icon(Icons.rate_review_rounded, size: 18),
              text: 'Reviews Moderation',
            ),
            const Tab(
              icon: const Icon(Icons.tune_rounded, size: 18),
              text: 'Page & Lifecycle',
            ),
            const Tab(
              icon: const Icon(Icons.history_rounded, size: 18),
              text: 'Backups & Milestones',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(context, adminProv, loc),
          _buildPaymentSetupTab(context, adminProv, loc),
          _buildRequestsTab(context, adminProv, loc),
          _buildReviewsTab(context, adminProv, loc),
          _buildPageSettingsTab(context, adminProv, loc),
          _buildBackupsAndMilestonesTab(context, adminProv, loc),
        ],
      ),
    );
  }

  // TAB 1: OVERVIEW & METRICS
  Widget _buildOverviewTab(
    BuildContext context,
    ProjectSupportAdminProvider adminProv,
    AppLocalizations loc,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Security & Privacy Disclaimer
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFCD34D)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield_rounded, color: Color(0xFFD97706), size: 22),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Kutaan kun qopheessaa pirojektii dhuunfaaf qofa murtaa\'e dha. Daataan maamiltootaa fi herregni baankii as keessatti qofa qindeeffama.',
                        style: TextStyle(fontSize: 11.5, color: Color(0xFF92400E), height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // KPI Metric Cards
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      'Pirojektoota Haaraa',
                      '${adminProv.newRequestsCount}',
                      Icons.assignment_turned_in_rounded,
                      const Color(0xFF3B82F6),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      'Yaada Eegamu',
                      '${adminProv.pendingReviewsCount}',
                      Icons.rate_review_rounded,
                      const Color(0xFFF59E0B),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      'Baankota Qindaa\'an',
                      '${adminProv.configuredPaymentMethodsCount}/${adminProv.paymentMethods.length}',
                      Icons.account_balance_rounded,
                      const Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Progress Card
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Sadarkaa Misooma Pirojektichaa (Calculated Progress)',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${(adminProv.calculatedProgress * 100).toInt()}%',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: adminProv.calculatedProgress,
                          minHeight: 10,
                          backgroundColor: const Color(0xFFE2E8F0),
                          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Hammamtaan kun taaskota xumuraman (Completed) fi ulfaatina (weights) isaanii waliigalaa ${adminProv.totalStageWeights.toInt()}% irraa herreegama.',
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondaryLight),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TAB 2: PAYMENT SETUP (CBE, Awash, Oromia, Telebirr, EBirr)
  Widget _buildPaymentSetupTab(
    BuildContext context,
    ProjectSupportAdminProvider adminProv,
    AppLocalizations loc,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: Color(0xFF2563EB), size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Odeeffannoo herrega baankii dhuunfaa qopheessaa asitti qindeessaa. Hanga qindeessitanitti fuula gubbaatti bifa qullaa (empty state) ta\'ee mul\'ata.',
                        style: TextStyle(fontSize: 11.5, color: Color(0xFF1E40AF)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              ...adminProv.paymentMethods.map((method) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: method.isConfigured ? AppColors.emeraldGreen : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              method.providerName,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: method.isConfigured
                                    ? const Color(0xFFECFDF5)
                                    : const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                method.isConfigured ? 'QINDAA\'EERA (Active)' : 'HIN QINDOOFNE (Empty)',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: method.isConfigured ? AppColors.emeraldGreen : AppColors.rubyRed,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (method.isConfigured) ...[
                          Text('Abbaa Herregaa: ${method.accountHolderName ?? "—"}', style: const TextStyle(fontSize: 12)),
                          Text('Lakkoofsa Herregaa: ${method.accountNumberOrId ?? "—"}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ] else ...[
                          const Text(
                            'Herregni baankii kun ammayyuu hin mirkanoofne. Fake numbers mul\'isuun dhorkaa dha.',
                            style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF94A3B8)),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (method.isConfigured)
                              TextButton(
                                onPressed: () => adminProv.resetPaymentMethod(method.providerId),
                                child: const Text('Qulleessi (Reset)', style: TextStyle(color: AppColors.rubyRed, fontSize: 11.5)),
                              ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              onPressed: () => _showEditPaymentDialog(context, method, adminProv),
                              child: Text(method.isConfigured ? 'Fooyyessi' : 'Herrega Galchi', style: const TextStyle(fontSize: 11.5)),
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
        ),
      ),
    );
  }

  // TAB 3: PROJECT REQUESTS MANAGEMENT
  Widget _buildRequestsTab(
    BuildContext context,
    ProjectSupportAdminProvider adminProv,
    AppLocalizations loc,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: adminProv.allRequests.length,
      itemBuilder: (context, index) {
        final req = adminProv.allRequests[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          child: ExpansionTile(
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    req.clientName,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: req.status.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    loc.translate(req.status.key),
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: req.status.color),
                  ),
                ),
              ],
            ),
            subtitle: Text(
              '${req.projectType} • Bilbila: ${req.clientPhone}',
              style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondaryLight),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ibsa: ${req.projectDescription}', style: const TextStyle(fontSize: 12.5)),
                    const SizedBox(height: 6),
                    Text('Yeroo: ${req.expectedDeliveryTime} • Bajata: ${req.budget ?? "Hin ibsamne (Open)"}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569))),
                    const SizedBox(height: 10),

                    // Actions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Portal Invite
                        if (!req.isPortalInvited)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6366F1),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.vpn_key_rounded, size: 14),
                            label: const Text('Poortaaliif Afeeri', style: TextStyle(fontSize: 11)),
                            onPressed: () async {
                              final code = await adminProv.inviteClientToPortal(req.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Afeerameera! Koodiin seensaa: $code')),
                              );
                            },
                          )
                        else
                          Text(
                            'Koodii Poortaalii: ${req.portalAccessCode}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4F46E5)),
                          ),

                        // Change Status Dropdown
                        DropdownButton<RequestStatus>(
                          value: req.status,
                          items: RequestStatus.values.map((s) {
                            return DropdownMenuItem(
                              value: s,
                              child: Text(loc.translate(s.key), style: TextStyle(fontSize: 11.5, color: s.color)),
                            );
                          }).toList(),
                          onChanged: (newStatus) {
                            if (newStatus != null) {
                              adminProv.updateRequestStatus(requestId: req.id, newStatus: newStatus);
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // TAB 4: REVIEWS MODERATION
  Widget _buildReviewsTab(
    BuildContext context,
    ProjectSupportAdminProvider adminProv,
    AppLocalizations loc,
  ) {
    if (adminProv.allReviews.isEmpty) {
      return const Center(child: Text('Yaanni maamilaa ammayyuu hin dhiyaanne.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: adminProv.allReviews.length,
      itemBuilder: (context, index) {
        final rev = adminProv.allReviews[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(rev.clientName, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    Row(
                      children: List.generate(
                        rev.rating,
                        (_) => const Icon(Icons.star_rounded, size: 16, color: AppColors.goldAccent),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(rev.writtenFeedback, style: const TextStyle(fontSize: 12.5)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: rev.status == ReviewStatus.approved
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        rev.status.name.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: rev.status == ReviewStatus.approved ? AppColors.emeraldGreen : AppColors.amberGold,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        if (rev.status != ReviewStatus.approved)
                          IconButton(
                            icon: const Icon(Icons.check_circle_rounded, color: AppColors.emeraldGreen, size: 20),
                            tooltip: 'Mirkaneessi (Approve)',
                            onPressed: () => adminProv.approveReview(rev.id),
                          ),
                        if (rev.status != ReviewStatus.rejected)
                          IconButton(
                            icon: const Icon(Icons.cancel_rounded, color: AppColors.rubyRed, size: 20),
                            tooltip: 'Kufisi (Reject)',
                            onPressed: () => adminProv.rejectReview(rev.id),
                          ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFF64748B), size: 20),
                          tooltip: 'Haqi (Delete)',
                          onPressed: () => adminProv.deleteReview(rev.id),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // TAB 5: PAGE SETTINGS & LIFECYCLE
  Widget _buildPageSettingsTab(
    BuildContext context,
    ProjectSupportAdminProvider adminProv,
    AppLocalizations loc,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Lifecycle Status Selector
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Haala Fuulaa (Page Lifecycle Status)',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      ...PageLifecycleStatus.values.map((status) {
                        return RadioListTile<PageLifecycleStatus>(
                          value: status,
                          groupValue: adminProv.pageSettings.lifecycleStatus,
                          title: Text(
                            status.name.toUpperCase(),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            status == PageLifecycleStatus.active
                                ? 'Fuulli banaa ta\'ee deeggarsa fi gaaffii simata.'
                                : status == PageLifecycleStatus.maintenance
                                    ? 'Yeroof fooyya\'iinsaaf cufama.'
                                    : 'Read-only ta\'ee seenaa qofa mul\'isa.',
                            style: const TextStyle(fontSize: 11),
                          ),
                          onChanged: (val) {
                            if (val != null) adminProv.setPageLifecycle(val);
                          },
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Section Visibility Toggles
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kutaalee Fuulaa Mul\'isi / Dhoksi (Section Visibility)',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      ...adminProv.pageSettings.sectionVisibility.entries.map((entry) {
                        return SwitchListTile(
                          value: entry.value,
                          title: Text(entry.key, style: const TextStyle(fontSize: 12.5)),
                          activeColor: AppColors.primary,
                          onChanged: (val) => adminProv.toggleSection(entry.key, val),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TAB 6: BACKUPS & MILESTONES
  Widget _buildBackupsAndMilestonesTab(
    BuildContext context,
    ProjectSupportAdminProvider adminProv,
    AppLocalizations loc,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Create Backup Button
              SizedBox(
                height: 44,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.backup_rounded, size: 18),
                  label: const Text('Backup Haaraa Uumi (Take Snapshot)'),
                  onPressed: () async {
                    await adminProv.createBackup('Manual snapshot by creator');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Backup snapshot milkaa\'inaan qabameera!')),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Seenaa Backup & Version History',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              ...adminProv.backups.map((b) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: const Icon(Icons.history_rounded, color: AppColors.primary),
                    title: Text(b.versionId, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    subtitle: Text('${b.changeSummary}\n${b.timestamp.toLocal()}', style: const TextStyle(fontSize: 11)),
                    trailing: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      ),
                      onPressed: () async {
                        await adminProv.restoreVersion(b.versionId);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Version ${b.versionId} deebifameera!')),
                        );
                      },
                      child: const Text('Restore', style: TextStyle(fontSize: 11)),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditPaymentDialog(
    BuildContext context,
    ProjectSupportPaymentMethod method,
    ProjectSupportAdminProvider adminProv,
  ) {
    final holderCtrl = TextEditingController(text: method.accountHolderName ?? '');
    final numCtrl = TextEditingController(text: method.accountNumberOrId ?? '');
    final instCtrl = TextEditingController(text: method.instructions);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${method.providerName} Qindeessi', style: const TextStyle(fontSize: 15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: holderCtrl,
              decoration: const InputDecoration(labelText: 'Maqaa Abbaa Herregaa *'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: numCtrl,
              decoration: const InputDecoration(labelText: 'Lakkoofsa Herregaa / ID *'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: instCtrl,
              decoration: const InputDecoration(labelText: 'Qajeelfama Kaffaltii'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Dhiisi')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              if (holderCtrl.text.trim().isNotEmpty && numCtrl.text.trim().isNotEmpty) {
                adminProv.configurePaymentMethod(
                  providerId: method.providerId,
                  accountHolderName: holderCtrl.text,
                  accountNumberOrId: numCtrl.text,
                  instructions: instCtrl.text,
                );
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('Olkaawi (Save)', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(title, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondaryLight)),
          ],
        ),
      ),
    );
  }
}
