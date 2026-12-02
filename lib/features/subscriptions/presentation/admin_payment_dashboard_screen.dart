import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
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
  String _selectedMethodFilter = 'ALL';
  String _dateFilter = 'ALL'; // ALL, TODAY, 7DAYS, 30DAYS
  bool _sortOldestFirst = false;
  bool _duplicatesOnly = false;

  void _copyRefId(BuildContext context, String refId) {
    Clipboard.setData(ClipboardData(text: refId));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ref ID ($refId) waraabameera!'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _exportCsvSummary(BuildContext context, List<PaymentModel> list) {
    final buffer = StringBuffer(
      'Student,Phone,Method,Amount,Currency,RefID,Status,Date\n',
    );
    for (final p in list) {
      final dateStr =
          '${p.paymentDate.year}-${p.paymentDate.month.toString().padLeft(2, '0')}-${p.paymentDate.day.toString().padLeft(2, '0')}';
      final name = (p.studentName ?? 'Barataa').replaceAll(',', ' ');
      buffer.writeln(
        '$name,${p.studentPhone ?? ''},${p.paymentMethodName},${p.amount.toInt()},${p.currency},${p.transactionReference},${p.status.name},$dateStr',
      );
    }
    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gabaasni kaffaltii ${list.length} CSV tiin waraabameera!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showZoomableReceipt(BuildContext context, String path) {
    final isUrl = path.startsWith('http://') || path.startsWith('https://');
    final file = File(path);
    final hasLocalFile = !isUrl && file.existsSync();
    if (!isUrl && !hasLocalFile) return;

    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: Center(
                child: isUrl
                    ? Image.network(path, fit: BoxFit.contain)
                    : Image.file(file, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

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

  Future<void> _showConfigureFeeDialog(
    BuildContext context,
    AppLocalizations loc,
  ) async {
    final subProv = context.read<SubscriptionProvider>();
    final admin = context.read<AuthProvider>().currentUser;
    final feeCtrl = TextEditingController(
      text: subProv.settings.annualFee?.toStringAsFixed(0) ?? '',
    );
    final quarterlyCtrl = TextEditingController(
      text: subProv.settings.quarterlyFee?.toStringAsFixed(0) ?? '',
    );
    final monthsCtrl = TextEditingController(
      text: subProv.settings.durationMonths.toString(),
    );
    var isSaving = false;
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Qindeesaa Kaffaltii (Set Fees)',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: feeCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Gatii Waggaa (Annual Fee)',
                  suffixText: 'ETB',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: quarterlyCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Gatii Ji\'a 3 (Quarterly Fee - Optional)',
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
              if (errorText != null) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    errorText!,
                    style: TextStyle(color: Theme.of(ctx).colorScheme.error),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.of(ctx).pop(),
              child: Text(loc.translate('close')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF15803D),
                foregroundColor: Colors.white,
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      final newFee = double.tryParse(feeCtrl.text.trim());
                      final newQuarterlyFee = double.tryParse(
                        quarterlyCtrl.text.trim(),
                      );
                      final newMonths = int.tryParse(monthsCtrl.text.trim());
                      if (newFee == null || newFee <= 0) {
                        setDialogState(() {
                          errorText = 'Gatiin kaffaltii 0 ol ta\'uu qaba.';
                        });
                        return;
                      }
                      if (newMonths == null || newMonths <= 0) {
                        setDialogState(() {
                          errorText =
                              'Turtiin subscription ji\'a 0 ol ta\'uu qaba.';
                        });
                        return;
                      }
                      if (admin == null || admin.role != UserRole.admin) {
                        setDialogState(() {
                          errorText = loc.translate('accessDeniedAdmin');
                        });
                        return;
                      }

                      setDialogState(() {
                        isSaving = true;
                        errorText = null;
                      });
                      final newSettings = subProv.settings.copyWith(
                        annualFee: newFee,
                        quarterlyFee: newQuarterlyFee,
                        isConfigured: true,
                        durationMonths: newMonths,
                        updatedBy: admin.id,
                        updatedAt: DateTime.now(),
                      );
                      final saved = await subProv.adminUpdateSettings(
                        newSettings,
                      );
                      if (!ctx.mounted) return;
                      if (saved) {
                        Navigator.of(ctx).pop();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Qindeesaan kaffaltii waggaa haaromfameera!',
                              ),
                            ),
                          );
                        }
                      } else {
                        setDialogState(() {
                          isSaving = false;
                          errorText =
                              subProv.errorMessage ??
                              'Kaffaltii kuusuun hin milkoofne.';
                        });
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(loc.translate('submit')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPaymentMethodDialog(
    BuildContext context,
    AppLocalizations loc, {
    PaymentMethodModel? existing,
  }) async {
    final provider = context.read<SubscriptionProvider>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final codeCtrl = TextEditingController(text: existing?.code ?? '');
    final numberCtrl = TextEditingController(
      text: existing?.accountNumber ?? '',
    );
    final holderCtrl = TextEditingController(
      text: existing?.accountHolder ?? '',
    );
    final bankCtrl = TextEditingController(text: existing?.bankName ?? '');
    final instructionsCtrl = TextEditingController(
      text: existing?.instructions ?? '',
    );
    final referenceCtrl = TextEditingController(
      text: existing?.referenceInstructions ?? '',
    );
    var active = existing?.isActive ?? true;
    var isSaving = false;
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setState) => AlertDialog(
          title: Text(
            existing == null
                ? 'Mala kaffaltii dabaluu'
                : 'Mala kaffaltii sirreessuu',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Maqaa'),
                ),
                TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(labelText: 'Code'),
                ),
                TextField(
                  controller: numberCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Account / Phone number',
                  ),
                ),
                TextField(
                  controller: holderCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Account holder',
                  ),
                ),
                TextField(
                  controller: bankCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Bank / service',
                  ),
                ),
                TextField(
                  controller: instructionsCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Instructions'),
                ),
                TextField(
                  controller: referenceCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Reference instructions',
                  ),
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      errorText!,
                      style: TextStyle(
                        color: Theme.of(dialogContext).colorScheme.error,
                      ),
                    ),
                  ),
                ],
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
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
              child: Text(loc.translate('close')),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (nameCtrl.text.trim().isEmpty ||
                          codeCtrl.text.trim().isEmpty) {
                        setState(() => errorText = 'Maqaa fi code guuti.');
                        return;
                      }
                      final method = PaymentMethodModel(
                        id: existing?.id ?? '',
                        name: nameCtrl.text.trim(),
                        code: codeCtrl.text.trim(),
                        accountNumber: numberCtrl.text.trim().isEmpty
                            ? null
                            : numberCtrl.text.trim(),
                        accountHolder: holderCtrl.text.trim().isEmpty
                            ? null
                            : holderCtrl.text.trim(),
                        bankName: bankCtrl.text.trim().isEmpty
                            ? null
                            : bankCtrl.text.trim(),
                        instructions: instructionsCtrl.text.trim().isEmpty
                            ? null
                            : instructionsCtrl.text.trim(),
                        referenceInstructions: referenceCtrl.text.trim().isEmpty
                            ? null
                            : referenceCtrl.text.trim(),
                        isActive: active,
                        displayOrder:
                            existing?.displayOrder ??
                            provider.paymentMethods.length + 1,
                      );
                      setState(() {
                        isSaving = true;
                        errorText = null;
                      });
                      final ok = await provider.adminSavePaymentMethod(method);
                      if (!dialogContext.mounted) return;
                      if (ok) {
                        Navigator.pop(dialogContext);
                      } else {
                        setState(() {
                          isSaving = false;
                          errorText =
                              provider.errorMessage ?? 'Kuusuun hin milkoofne.';
                        });
                      }
                      if (ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              provider.errorMessage ??
                                  'Malli kaffaltii kuufameera.',
                            ),
                          ),
                        );
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(loc.translate('save')),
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
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary(context),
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
              Row(
                children: [
                  Expanded(
                    child: _buildDetailRow(
                      'Nagahee (Ref ID)',
                      payment.transactionReference,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: AppColors.accent(context),
                    ),
                    tooltip: 'Copy Ref ID',
                    onPressed: () =>
                        _copyRefId(context, payment.transactionReference),
                  ),
                ],
              ),
              _buildDetailRow(
                'Guyyaa',
                '${payment.paymentDate.day}/${payment.paymentDate.month}/${payment.paymentDate.year}',
              ),
              if (payment.studentNote != null &&
                  payment.studentNote!.isNotEmpty)
                _buildDetailRow('Yaada Barataa', payment.studentNote!),
              if (subProv.isDuplicateReference(payment)) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDC2626).withOpacity(0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFDC2626).withOpacity(0.45),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Color(0xFFEF4444),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Akeekkachiisa: Lakkoofsi Nagahee (Ref ID) kun kaffaltii biraa irratti argameera!',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Uploaded receipt thumbnail / preview (tap to zoom, supports Supabase Storage signed URLs)
              Builder(
                builder: (ctx) {
                  final path = payment.receiptStoragePath;
                  if (path == null || path.isEmpty) {
                    return Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceBg(ctx),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border(ctx)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_outlined,
                            color: AppColors.textSecondary(ctx),
                            size: 28,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Fakkiin hin dhiyaanne (No image attached)',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary(ctx),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final isUrl =
                      path.startsWith('http://') || path.startsWith('https://');
                  final hasLocal = !isUrl && File(path).existsSync();
                  if (isUrl || hasLocal) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _showZoomableReceipt(ctx, path),
                      child: Container(
                        height: 130,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceBg(ctx),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border(ctx)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: isUrl
                              ? Image.network(
                                  path,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                )
                              : Image.file(
                                  File(path),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                        ),
                      ),
                    );
                  }

                  return FutureBuilder<String?>(
                    future: subProv.getReceiptSignedUrl(path),
                    builder: (fCtx, snap) {
                      final signedUrl = snap.data;
                      if (snap.connectionState == ConnectionState.waiting) {
                        return Container(
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceBg(ctx),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border(ctx)),
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      }
                      if (signedUrl != null) {
                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _showZoomableReceipt(ctx, signedUrl),
                          child: Container(
                            height: 130,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceBg(ctx),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border(ctx)),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                signedUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                            ),
                          ),
                        );
                      }
                      return Container(
                        height: 100,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceBg(ctx),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border(ctx)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_outlined,
                              color: AppColors.textSecondary(ctx),
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Nagahee: $path',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary(ctx),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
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
                        onPressed: adminUser == null
                            ? null
                            : () {
                                Navigator.of(modalCtx).pop();
                                _showRejectDialog(
                                  context,
                                  payment,
                                  adminUser.id,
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
                        onPressed: adminUser == null
                            ? null
                            : () async {
                                Navigator.of(modalCtx).pop();
                                final qFee =
                                    subProv.settings.effectiveQuarterlyFee;
                                final durationMonths =
                                    (qFee != null &&
                                        payment.amount <= qFee + 1)
                                    ? 3
                                    : subProv.settings.durationMonths;
                                final success = await subProv
                                    .adminApprovePayment(
                                      paymentId: payment.id,
                                      studentId: payment.studentId,
                                      adminId: adminUser.id,
                                      durationMonths: durationMonths,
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
                                        subProv.errorMessage ?? 'Mirkaaneessaan kaffaltii hin milkoofne. Deebisaa yaalaa.',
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

  Future<void> _showRejectDialog(
    BuildContext context,
    PaymentModel payment,
    String adminId,
    AppLocalizations loc,
  ) async {
    final subProv = context.read<SubscriptionProvider>();
    final reasonCtrl = TextEditingController();
    var isSubmitting = false;
    String? errorText;

    final presetReasons = [
      'Maallaqni sirrii miti (Wrong amount)',
      'Nagaheen baankii ifa miti (Unclear receipt)',
      'Lakkoofsi Nagahee dogoggora / irra deebi\'ame',
      'Akkaawuntii baankii dogoggoraatti ergame',
    ];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(loc.translate('rejectPayment')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.translate('enterRejectionReason'),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: presetReasons.map((preset) {
                    return ActionChip(
                      label: Text(
                        preset,
                        style: const TextStyle(fontSize: 11),
                      ),
                      onPressed: () {
                        setDialogState(() {
                          reasonCtrl.text = preset;
                          errorText = null;
                        });
                      },
                    );
                  }).toList(),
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
                if (errorText != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorText!,
                    style: TextStyle(color: Theme.of(ctx).colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Navigator.of(ctx).pop(),
              child: Text(loc.translate('close')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      final reason = reasonCtrl.text.trim();
                      if (reason.isEmpty) {
                        setDialogState(
                          () => errorText = 'Sababa diddaa barreessi.',
                        );
                        return;
                      }
                      setDialogState(() {
                        isSubmitting = true;
                        errorText = null;
                      });
                      final success = await subProv.adminRejectPayment(
                        paymentId: payment.id,
                        studentId: payment.studentId,
                        adminId: adminId,
                        reason: reason,
                      );
                      if (!ctx.mounted) return;
                      if (success) {
                        Navigator.of(ctx).pop();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Kaffaltiin kufaa godhamee barataatti ergameera.',
                              ),
                            ),
                          );
                        }
                      } else {
                        setDialogState(() {
                          isSubmitting = false;
                          errorText =
                              subProv.errorMessage ??
                              'Didu kaffaltii hin milkoofne. Deebisaa yaalaa.';
                        });
                      }
                    },
              child: isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(loc.translate('rejectPayment')),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildDetailRow(
    String label,
    String value, {
    bool isBold = false,
  }) {
    return Builder(
      builder: (context) => Padding(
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
                color: AppColors.textPrimary(context),
              ),
            ),
          ],
        ),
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
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: fg),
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
        body: Center(child: Text(loc.translate('accessDeniedAdmin'))),
      );
    }

    final rawPayments = subProv.adminPayments;
    final methodNames = <String>{
      ...subProv.paymentMethods.map((m) => m.name),
      ...rawPayments.map((p) => p.paymentMethodName),
    }.where((n) => n.trim().isNotEmpty).toList()
      ..sort();

    final now = DateTime.now();
    final todayApprovedTotal = rawPayments
        .where(
          (p) =>
              p.isApproved &&
              p.paymentDate.year == now.year &&
              p.paymentDate.month == now.month &&
              p.paymentDate.day == now.day,
        )
        .fold<double>(0, (sum, p) => sum + p.amount);

    final payments = rawPayments.where((p) {
      if (_selectedMethodFilter != 'ALL' &&
          p.paymentMethodName != _selectedMethodFilter) {
        return false;
      }
      if (_duplicatesOnly && !subProv.isDuplicateReference(p)) {
        return false;
      }
      if (_dateFilter == 'TODAY') {
        final sameDay = p.paymentDate.year == now.year &&
            p.paymentDate.month == now.month &&
            p.paymentDate.day == now.day;
        if (!sameDay) return false;
      } else if (_dateFilter == '7DAYS') {
        if (now.difference(p.paymentDate).inDays > 7) return false;
      } else if (_dateFilter == '30DAYS') {
        if (now.difference(p.paymentDate).inDays > 30) return false;
      }
      return true;
    }).toList();

    if (_sortOldestFirst) {
      payments.sort((a, b) => a.paymentDate.compareTo(b.paymentDate));
    }

    final isDark = AppColors.isDark(context);
    final accent = AppColors.accent(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        backgroundColor: AppColors.cardBg(context),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary(context),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          loc.translate('adminPaymentDashboard'),
          style: TextStyle(
            color: AppColors.textPrimary(context),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.download_rounded, color: accent),
            tooltip: 'Export CSV',
            onPressed: payments.isEmpty
                ? null
                : () => _exportCsvSummary(context, payments),
          ),
          IconButton(
            icon: Icon(Icons.account_balance_rounded, color: accent),
            tooltip: 'Payment methods',
            onPressed: () => _showPaymentMethodsDialog(context, loc),
          ),
          IconButton(
            icon: Icon(Icons.settings_rounded, color: accent),
            tooltip: 'Configure Fee',
            onPressed: () => _showConfigureFeeDialog(context, loc),
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Stats Summary Cards + Today's Approved
          Container(
            color: AppColors.cardBg(context),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                Row(
                  children: [
                    _buildStatCard(
                      'Pending',
                      subProv.pendingPaymentsCount.toString(),
                      isDark
                          ? const Color(0xFFF59E0B).withOpacity(0.14)
                          : const Color(0xFFFFFBEB),
                      isDark
                          ? const Color(0xFFFBBF24)
                          : const Color(0xFFD97706),
                    ),
                    const SizedBox(width: 8),
                    _buildStatCard(
                      'Approved',
                      subProv.approvedPaymentsCount.toString(),
                      isDark
                          ? AppColors.cyberEmerald.withOpacity(0.14)
                          : const Color(0xFFECFDF5),
                      isDark
                          ? AppColors.cyberEmerald
                          : const Color(0xFF15803D),
                    ),
                    const SizedBox(width: 8),
                    _buildStatCard(
                      'Rejected',
                      subProv.rejectedPaymentsCount.toString(),
                      isDark
                          ? const Color(0xFFDC2626).withOpacity(0.16)
                          : const Color(0xFFFEF2F2),
                      isDark
                          ? const Color(0xFFFB7185)
                          : const Color(0xFFDC2626),
                    ),
                    const SizedBox(width: 8),
                    _buildStatCard(
                      'Revenue',
                      '${subProv.totalRevenue.toInt()} ETB',
                      AppColors.surfaceBg(context),
                      AppColors.textPrimary(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Har\'a Mirkanaa\'e (Today): ${todayApprovedTotal.toInt()} ETB',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.border(context)),

          // 2. Search & Filter Bar
          Container(
            color: AppColors.cardBg(context),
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
                    fillColor: AppColors.surfaceBg(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border(context)),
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
                      _buildFilterChip(
                        'Pending',
                        PaymentStatus.pending,
                        subProv,
                      ),
                      const SizedBox(width: 6),
                      _buildFilterChip(
                        'Approved',
                        PaymentStatus.approved,
                        subProv,
                      ),
                      const SizedBox(width: 6),
                      _buildFilterChip(
                        'Rejected',
                        PaymentStatus.rejected,
                        subProv,
                      ),
                      const SizedBox(width: 6),
                      FilterChip(
                        label: const Text(
                          'Duplicates',
                          style: TextStyle(fontSize: 11),
                        ),
                        selected: _duplicatesOnly,
                        onSelected: (v) => setState(() => _duplicatesOnly = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      PopupMenuButton<String>(
                        onSelected: (v) =>
                            setState(() => _selectedMethodFilter = v),
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'ALL',
                            child: Text('All Methods'),
                          ),
                          ...methodNames.map(
                            (m) => PopupMenuItem(value: m, child: Text(m)),
                          ),
                        ],
                        child: Chip(
                          avatar: Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 15,
                            color: accent,
                          ),
                          label: Text(
                            _selectedMethodFilter == 'ALL'
                                ? 'Bank: All'
                                : _selectedMethodFilter,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      PopupMenuButton<String>(
                        onSelected: (v) => setState(() => _dateFilter = v),
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'ALL', child: Text('All Time')),
                          PopupMenuItem(value: 'TODAY', child: Text('Today')),
                          PopupMenuItem(
                            value: '7DAYS',
                            child: Text('Last 7 Days'),
                          ),
                          PopupMenuItem(
                            value: '30DAYS',
                            child: Text('Last 30 Days'),
                          ),
                        ],
                        child: Chip(
                          avatar: Icon(
                            Icons.date_range_rounded,
                            size: 15,
                            color: accent,
                          ),
                          label: Text(
                            _dateFilter == 'ALL'
                                ? 'Date: All'
                                : _dateFilter == 'TODAY'
                                ? 'Today'
                                : _dateFilter == '7DAYS'
                                ? '7 Days'
                                : '30 Days',
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ActionChip(
                        avatar: Icon(
                          _sortOldestFirst
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          size: 15,
                          color: accent,
                        ),
                        label: Text(
                          _sortOldestFirst ? 'Oldest First' : 'Newest First',
                          style: const TextStyle(fontSize: 11),
                        ),
                        onPressed: () => setState(
                          () => _sortOldestFirst = !_sortOldestFirst,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.border(context)),

          if (subProv.errorMessage != null)
            Material(
              color: const Color(0xFFFEF2F2),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        subProv.errorMessage!,
                        style: const TextStyle(
                          color: Color(0xFFB91C1C),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: subProv.isLoading
                          ? null
                          : () => subProv.loadAdminData(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),

          // 3. Payments List
          Expanded(
            child: payments.isEmpty
                ? Center(
                    child: subProv.isLoading
                        ? const CircularProgressIndicator()
                        : subProv.errorMessage != null
                        ? const Text(
                            'Kaffaltii fe\'uun hin milkoofne. Dogoggora armaan ol jiru ilaali.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                            ),
                          )
                        : const Text(
                            'Kaffaltiin barbaadame hin argamne.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                            ),
                          ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: payments.length,
                    itemBuilder: (context, index) {
                      final p = payments[index];
                      return InkWell(
                        onTap: () => _showPaymentReviewModal(context, p, loc),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.cardBg(context),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border(context)),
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
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: AppColors.textPrimary(context),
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
                                  Icon(
                                    Icons.tag_rounded,
                                    size: 13,
                                    color: Color(0xFF94A3B8),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    p.transactionReference,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary(context),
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
                      subtitle: Text(
                        '${method.accountNumber ?? '-'}\n${method.accountHolder ?? ''}',
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          _showPaymentMethodDialog(
                            context,
                            loc,
                            existing: method,
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(loc.translate('close')),
          ),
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

  Widget _buildStatCard(String label, String value, Color bg, Color fg) {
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
                fontSize: 11,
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
