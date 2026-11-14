import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/payment_model.dart';
import '../../../core/models/payment_method_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/subscription_provider.dart';

class AdminPaymentDashboardScreen extends StatefulWidget {
  const AdminPaymentDashboardScreen({super.key});

  @override
  State<AdminPaymentDashboardScreen> createState() =>
      _AdminPaymentDashboardScreenState();
}

class _AdminPaymentDashboardScreenState
    extends State<AdminPaymentDashboardScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SubscriptionProvider>().loadAdminData();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showConfigureFeeDialog(BuildContext context, AppLocalizations loc) {
    final subProv = context.read<SubscriptionProvider>();
    final feeCtrl = TextEditingController(
      text: (subProv.settings.annualFee ?? 500.0).toInt().toString(),
    );
    final monthsCtrl = TextEditingController(
      text: subProv.settings.durationMonths.toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Qindeesaa Kaffaltii Waggaa (Set Annual Fee)',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: feeCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Gatii Kaffaltii Waggaa (Amount)',
                suffixText: 'ETB',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: monthsCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Turtii Ji\'ootaa (Duration Months)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('close')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF15803D),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final newFee = double.tryParse(feeCtrl.text.trim()) ?? 500.0;
              final newMonths = int.tryParse(monthsCtrl.text.trim()) ?? 12;

              final newSettings = subProv.settings.copyWith(
                annualFee: newFee,
                isConfigured: true,
                durationMonths: newMonths,
              );

              await subProv.adminUpdateSettings(newSettings);
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Qindeesaan kaffaltii waggaa haaromfameera!'),
                  ),
                );
              }
            },
            child: Text(loc.translate('submit')),
          ),
        ],
      ),
    );
  }

  void _showPaymentMethodDialog(
    BuildContext context,
    AppLocalizations loc, {
    PaymentMethodModel? existing,
  }) {
    final provider = context.read<SubscriptionProvider>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final codeCtrl = TextEditingController(text: existing?.code ?? '');
    final numberCtrl = TextEditingController(text: existing?.accountNumber ?? '');
    final holderCtrl = TextEditingController(text: existing?.accountHolder ?? '');
    final bankCtrl = TextEditingController(text: existing?.bankName ?? '');
    final instructionsCtrl = TextEditingController(text: existing?.instructions ?? '');
    final referenceCtrl = TextEditingController(text: existing?.referenceInstructions ?? '');
    var active = existing?.isActive ?? true;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setState) => AlertDialog(
          title: Text(existing == null ? 'Mala kaffaltii dabaluu' : 'Mala kaffaltii sirreessuu'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Maqaa')),
                TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Code')),
                TextField(controller: numberCtrl, decoration: const InputDecoration(labelText: 'Account / Phone number')),
                TextField(controller: holderCtrl, decoration: const InputDecoration(labelText: 'Account holder')),
                TextField(controller: bankCtrl, decoration: const InputDecoration(labelText: 'Bank / service')),
                TextField(controller: instructionsCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Instructions')),
                TextField(controller: referenceCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Reference instructions')),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Active'),
                  value: active,
                  onChanged: (value) => setState(() => active = value),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(loc.translate('close'))),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty || codeCtrl.text.trim().isEmpty) return;
                final method = PaymentMethodModel(
                  id: existing?.id ?? '',
                  name: nameCtrl.text.trim(),
                  code: codeCtrl.text.trim(),
                  accountNumber: numberCtrl.text.trim().isEmpty ? null : numberCtrl.text.trim(),
                  accountHolder: holderCtrl.text.trim().isEmpty ? null : holderCtrl.text.trim(),
                  bankName: bankCtrl.text.trim().isEmpty ? null : bankCtrl.text.trim(),
                  instructions: instructionsCtrl.text.trim().isEmpty ? null : instructionsCtrl.text.trim(),
                  referenceInstructions: referenceCtrl.text.trim().isEmpty ? null : referenceCtrl.text.trim(),
                  isActive: active,
                  displayOrder: existing?.displayOrder ?? provider.paymentMethods.length + 1,
                );
                final ok = await provider.adminSavePaymentMethod(method);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(ok ? 'Malli kaffaltii kuufameera.' : (provider.errorMessage ?? 'Kuusuun hin milkoofne.')),
                  ));
                }
              },
              child: Text(loc.translate('save')),
            ),
          ],
        ),
      ),
    );
  }

  void _showPaymentReviewModal(
    BuildContext context,
    PaymentModel payment,
    AppLocalizations loc,
  ) {
    final subProv = context.read<SubscriptionProvider>();
    final authProv = context.read<AuthProvider>();
    final adminUser = authProv.currentUser;
    final reasonCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalCtx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    loc.translate('receiptReview'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  _buildStatusPill(payment.status, loc),
                ],
              ),
              const Divider(height: 24),
              _buildDetailRow('Barataa', payment.studentName ?? 'Barataa'),
              _buildDetailRow('Bilbila', payment.studentPhone ?? '-'),
              _buildDetailRow('Mala Kaffaltii', payment.paymentMethodName),
              _buildDetailRow(
                'Maallaqa',
                '${payment.amount.toInt()} ${payment.currency}',
                isBold: true,
              ),
              _buildDetailRow('Nagahee (Ref ID)', payment.transactionReference),
              _buildDetailRow(
                'Guyyaa',
                '${payment.paymentDate.day}/${payment.paymentDate.month}/${payment.paymentDate.year}',
              ),
              if (payment.studentNote != null &&
                  payment.studentNote!.isNotEmpty)
                _buildDetailRow('Yaada Barataa', payment.studentNote!),
              const SizedBox(height: 16),

              // Uploaded receipt thumbnail / preview
              Container(
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.image_outlined,
                      color: Color(0xFF64748B),
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      payment.receiptStoragePath != null
                          ? 'Fakkii Nagahee (Storage Verified)'
                          : 'Fakkiin hin dhiyaanne (No image attached)',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Action Buttons: Approve or Reject
              if (payment.isPending) ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFDC2626),
                          side: const BorderSide(color: Color(0xFFDC2626)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: Text(loc.translate('rejectPayment')),
                        onPressed: () {
                          Navigator.of(modalCtx).pop();
                          _showRejectDialog(
                            context,
                            payment,
                            reasonCtrl,
                            adminUser?.id ?? 'admin_001',
                            loc,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF15803D),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: Text(loc.translate('approvePayment')),
                        onPressed: () async {
                          Navigator.of(modalCtx).pop();
                          final success = await subProv.adminApprovePayment(
                            paymentId: payment.id,
                            studentId: payment.studentId,
                            adminId: adminUser?.id ?? 'admin_001',
                          );
                          if (success && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Kaffaltiin mirkanaa\'eera! Darsiileen barataaf banamaniiru.',
                                ),
                              ),
                            );
                          } else if (!success && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  subProv.errorMessage ??
                                      'Mirkaaneessaan kaffaltii hin milkoofne. Deebisaa yaalaa.',
                                ),
                                backgroundColor: Colors.red.shade700,
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Text(
                  payment.isApproved
                      ? 'Kaffaltiin kun mirkanaa\'ee subscription-n barataa banameera.'
                      : 'Kaffaltiin kun kufaa ta\'eera: ${payment.rejectionReason ?? ""}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: payment.isApproved
                        ? const Color(0xFF15803D)
                        : const Color(0xFFDC2626),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showRejectDialog(
    BuildContext context,
    PaymentModel payment,
    TextEditingController reasonCtrl,
    String adminId,
    AppLocalizations loc,
  ) {
    final subProv = context.read<SubscriptionProvider>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('rejectPayment')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.translate('enterRejectionReason'),
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: reasonCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText:
                    'Fkn: Nagaheen baankii ifa miti ykn maallaqni wal hin simne.',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('close')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (reasonCtrl.text.trim().isEmpty) return;
              Navigator.of(ctx).pop();
              final success = await subProv.adminRejectPayment(
                paymentId: payment.id,
                studentId: payment.studentId,
                adminId: adminId,
                reason: reasonCtrl.text.trim(),
              );
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Kaffaltiin kufaa godhamee barataatti ergameera.'),
                  ),
                );
              } else if (!success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      subProv.errorMessage ??
                          'Didu kaffaltii hin milkoofne. Deebisaa yaalaa.',
                    ),
                    backgroundColor: Colors.red.shade700,
                  ),
                );
              }
            },
            child: Text(loc.translate('rejectPayment')),
          ),
        ],
      ),
    );
  }

  static Widget _buildDetailRow(String label, String value,
      {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildStatusPill(PaymentStatus status, AppLocalizations loc) {
    Color bg;
    Color fg;
    String label;

    switch (status) {
      case PaymentStatus.approved:
        bg = const Color(0xFFDCFCE7);
        fg = const Color(0xFF15803D);
        label = loc.translate('approved');
        break;
      case PaymentStatus.pending:
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFD97706);
        label = loc.translate('pending');
        break;
      case PaymentStatus.rejected:
        bg = const Color(0xFFFEE2E2);
        fg = const Color(0xFFDC2626);
        label = loc.translate('rejected');
        break;
      case PaymentStatus.expired:
        bg = const Color(0xFFF1F5F9);
        fg = const Color(0xFF64748B);
        label = loc.translate('statusExpired');
        break;
      case PaymentStatus.unpaid:
        bg = const Color(0xFFF8FAFC);
        fg = const Color(0xFF94A3B8);
        label = loc.translate('statusNotPaid');
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final authProv = context.watch<AuthProvider>();
    final subProv = context.watch<SubscriptionProvider>();

    // Access protection: Admin only
    if (authProv.currentUser?.role != UserRole.admin) {
      return Scaffold(
        appBar: AppBar(title: Text(loc.translate('adminPaymentDashboard'))),
        body: Center(
          child: Text(loc.translate('accessDeniedAdmin')),
        ),
      );
    }

    final payments = subProv.adminPayments;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          loc.translate('adminPaymentDashboard'),
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_rounded, color: Color(0xFF15803D)),
            tooltip: 'Payment methods',
            onPressed: () => _showPaymentMethodsDialog(context, loc),
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded, color: Color(0xFF15803D)),
            tooltip: 'Configure Fee',
            onPressed: () => _showConfigureFeeDialog(context, loc),
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Stats Summary Cards
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _buildStatCard(
                  'Pending',
                  subProv.pendingPaymentsCount.toString(),
                  const Color(0xFFFFFBEB),
                  const Color(0xFFD97706),
                ),
                const SizedBox(width: 8),
                _buildStatCard(
                  'Approved',
                  subProv.approvedPaymentsCount.toString(),
                  const Color(0xFFECFDF5),
                  const Color(0xFF15803D),
                ),
                const SizedBox(width: 8),
                _buildStatCard(
                  'Rejected',
                  subProv.rejectedPaymentsCount.toString(),
                  const Color(0xFFFEF2F2),
                  const Color(0xFFDC2626),
                ),
                const SizedBox(width: 8),
                _buildStatCard(
                  'Revenue',
                  '${subProv.totalRevenue.toInt()} ETB',
                  const Color(0xFFF1F5F9),
                  const Color(0xFF0F172A),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // 2. Search & Filter Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: loc.translate('searchStudentPlaceholder'),
                    hintStyle: const TextStyle(fontSize: 12),
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                  onChanged: (val) => subProv.setAdminSearchQuery(val),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All', null, subProv),
                      const SizedBox(width: 6),
                      _buildFilterChip('Pending', PaymentStatus.pending, subProv),
                      const SizedBox(width: 6),
                      _buildFilterChip('Approved', PaymentStatus.approved, subProv),
                      const SizedBox(width: 6),
                      _buildFilterChip('Rejected', PaymentStatus.rejected, subProv),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // 3. Payments List
          Expanded(
            child: payments.isEmpty
                ? const Center(
                    child: Text(
                      'Kaffaltiin barbaadame hin argamne.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: payments.length,
                    itemBuilder: (context, index) {
                      final p = payments[index];
                      return InkWell(
                        onTap: () =>
                            _showPaymentReviewModal(context, p, loc),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    p.studentName ?? 'Barataa',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  _buildStatusPill(p.status, loc),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${p.paymentMethodName} • ${p.studentPhone ?? ""}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  Text(
                                    '${p.amount.toInt()} ${p.currency}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Color(0xFF15803D),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.tag_rounded,
                                    size: 13,
                                    color: Color(0xFF94A3B8),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    p.transactionReference,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                  const Spacer(),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 12,
                                    color: Color(0xFFCBD5E1),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showPaymentMethodsDialog(BuildContext context, AppLocalizations loc) {
    final provider = context.read<SubscriptionProvider>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mala kaffaltii fi account'),
        content: SizedBox(
          width: 420,
          child: provider.paymentMethods.isEmpty
              ? const Text('Malli kaffaltii hin jiru.')
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: provider.paymentMethods.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (_, index) {
                    final method = provider.paymentMethods[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(method.name),
                      subtitle: Text('${method.accountNumber ?? '-'}\n${method.accountHolder ?? ''}'),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          _showPaymentMethodDialog(context, loc, existing: method);
                        },
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(loc.translate('close'))),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _showPaymentMethodDialog(context, loc);
            },
            icon: const Icon(Icons.add),
            label: const Text('Dabali'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    Color bg,
    Color fg,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: fg.withOpacity(0.8),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    PaymentStatus? status,
    SubscriptionProvider prov,
  ) {
    final isSelected = prov.adminFilterStatus == status;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFF15803D),
      labelStyle: TextStyle(
        fontSize: 11,
        color: isSelected ? Colors.white : const Color(0xFF475569),
        fontWeight: FontWeight.bold,
      ),
      backgroundColor: const Color(0xFFF1F5F9),
      onSelected: (val) => prov.setAdminFilterStatus(status),
    );
  }
}
