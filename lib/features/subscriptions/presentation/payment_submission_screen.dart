import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/payment_method_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/widgets/auth_required_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/subscription_provider.dart';
import '../services/receipt_image_optimizer.dart';
import 'student_payment_history_screen.dart';

class PaymentSubmissionScreen extends StatefulWidget {
  final PaymentMethodModel method;
  final int planMonths;
  final double? planAmount;

  const PaymentSubmissionScreen({
    super.key,
    required this.method,
    this.planMonths = 12,
    this.planAmount,
  });

  @override
  State<PaymentSubmissionScreen> createState() =>
      _PaymentSubmissionScreenState();
}

class _PaymentSubmissionScreenState extends State<PaymentSubmissionScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _refCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();
  DateTime _paymentDate = DateTime.now();

  Uint8List? _receiptBytes;
  String? _receiptFileName;
  bool _isOptimizingReceipt = false;

  @override
  void dispose() {
    _refCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickReceiptImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      if (file.bytes == null || file.bytes!.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).translate('receiptFileUnreadable'),
            ),
          ),
        );
        return;
      }
      setState(() => _isOptimizingReceipt = true);
      final optimizedBytes = await compute(
        ReceiptImageOptimizer.optimize,
        file.bytes!,
      );
      if (!mounted) return;
      setState(() {
        _receiptBytes = optimizedBytes;
        _receiptFileName =
            '${file.name.replaceFirst(RegExp(r'\.[^.]+$'), '')}.jpg';
        _isOptimizingReceipt = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isOptimizingReceipt = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fakkii filachuun hin milkoofne: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _copyAccountNumber(String accountNumber) {
    Clipboard.setData(ClipboardData(text: accountNumber));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Lakkoofsi herregaa ($accountNumber) waraabameera!'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _pickDate() async {
    final isDark = AppColors.isDark(context);
    final accent = AppColors.accent(context);
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime.now().subtract(const Duration(days: 60)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? ColorScheme.dark(
                    primary: accent,
                    onPrimary: const Color(0xFF060A14),
                    surface: AppColors.cardDark,
                    onSurface: AppColors.textPrimaryDark,
                  )
                : const ColorScheme.light(
                    primary: AppColors.primary,
                    onPrimary: Colors.white,
                    onSurface: Color(0xFF0F172A),
                  ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _paymentDate = picked);
    }
  }

  void _showConfirmDialog(BuildContext context, AppLocalizations loc) {
    if (!_formKey.currentState!.validate()) return;
    final fee =
        widget.planAmount ??
        context.read<SubscriptionProvider>().settings.annualFee;
    final accent = AppColors.accent(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.help_outline_rounded, color: accent, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                loc.translate('confirmPaymentSubmission'),
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '• Mala: ${widget.method.name}',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              '• Maallaqa: ${fee?.toStringAsFixed(0) ?? '-'} ${context.read<SubscriptionProvider>().settings.currency}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '• Nagahee ID: ${_refCtrl.text.trim()}',
              style: const TextStyle(fontSize: 13),
            ),
            if (_receiptFileName != null) ...[
              const SizedBox(height: 4),
              Text(
                '• Fakkii Nagahee: $_receiptFileName',
                style: const TextStyle(fontSize: 13),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              'Hubachiisa: Kaffaltiin ergamee bulchiinsaan erga mirkanaa\'ee booda darsiileen isiniif banamu.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary(context),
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
              backgroundColor: accent,
              foregroundColor: AppColors.isDark(context)
                  ? const Color(0xFF060A14)
                  : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _submit();
            },
            child: Text(loc.translate('submitPaymentBtn')),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final authProv = context.read<AuthProvider>();
    final subProv = context.read<SubscriptionProvider>();
    final user = authProv.currentUser;
    final settings = subProv.settings;
    final amount = widget.planAmount ?? settings.annualFee;

    if (user == null || user.role != UserRole.student || user.id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).translate('studentPaymentOnly'),
          ),
        ),
      );
      return;
    }
    if (!settings.isConfigured || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).translate('annualFeeNotConfigured'),
          ),
        ),
      );
      return;
    }

    final success = await subProv.submitPayment(
      studentId: user.id,
      studentName: user.fullName,
      studentPhone: user.phoneNumber,
      paymentMethodId: widget.method.id,
      paymentMethodName: widget.method.name,
      amount: amount,
      currency: subProv.settings.currency,
      transactionReference: _refCtrl.text.trim(),
      paymentDate: _paymentDate,
      receiptBytes: _receiptBytes,
      receiptFileName: _receiptFileName,
      studentNote: _noteCtrl.text.trim(),
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            subProv.errorMessage ??
                'Kaffaltii erguun hin milkoofne. Maaloo irra deebi\'i.',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    if (success && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.cyberEmerald.withOpacity(0.16),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.cyberEmerald,
                  size: 34,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Kaffaltiin Keessan Ergameera!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Kaffaltiin keessan bulchiinsaan mirkaneessa eegaa jira. Darsiileen akkuma mirkanaa\'een banamu.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary(context),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => const StudentPaymentHistoryScreen(),
                  ),
                );
              },
              child: const Text('Seenaa Kaffaltii Ilaali'),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildStepHeader(
    BuildContext context, {
    required String stepNumber,
    required String title,
  }) {
    final accent = AppColors.accent(context);
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: accent.withOpacity(0.16),
            shape: BoxShape.circle,
            border: Border.all(color: accent.withOpacity(0.5)),
          ),
          child: Center(
            child: Text(
              stepNumber,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary(context),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final subProv = context.watch<SubscriptionProvider>();
    final authProv = context.watch<AuthProvider>();
    final user = authProv.currentUser;
    final isDark = AppColors.isDark(context);
    final accent = AppColors.accent(context);

    if (user == null || user.role != UserRole.student || user.id.isEmpty) {
      if (authProv.isVisitor) return const AuthRequiredPage();
      return Scaffold(
        backgroundColor: AppColors.scaffoldBg(context),
        appBar: AppBar(
          title: Text(loc.translate('submitPaymentBtn')),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              loc.translate('studentPaymentOnly'),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final annualFee = widget.planAmount ?? subProv.settings.annualFee;
    final feeConfigured =
        subProv.settings.isConfigured && annualFee != null && annualFee > 0;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        backgroundColor: AppColors.cardBg(context),
        foregroundColor: AppColors.textPrimary(context),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary(context),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          loc.translate('submitPaymentBtn'),
          style: TextStyle(
            color: AppColors.textPrimary(context),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!feeConfigured) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withOpacity(0.14),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFF59E0B).withOpacity(0.4),
                        ),
                      ),
                      child: Text(
                        loc.translate('annualFeeNotConfigured'),
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFFFDE68A)
                              : const Color(0xFF92400E),
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // STEP 1: Bank / Account & Amount Summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStepHeader(
                          context,
                          stepNumber: '1',
                          title: 'Kaffaltii Ergaa (Send Payment)',
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceBg(context),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.border(context),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: accent.withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.account_balance_rounded,
                                  color: accent,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.method.name,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary(context),
                                      ),
                                    ),
                                    if (widget.method.accountNumber != null &&
                                        widget
                                            .method
                                            .accountNumber!
                                            .isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        widget.method.accountNumber!,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: accent,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (widget.method.accountNumber != null &&
                                  widget.method.accountNumber!.isNotEmpty)
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: accent,
                                    side: BorderSide(
                                      color: accent.withOpacity(0.45),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () => _copyAccountNumber(
                                    widget.method.accountNumber!,
                                  ),
                                  icon: const Icon(
                                    Icons.copy_rounded,
                                    size: 15,
                                  ),
                                  label: const Text(
                                    'Copy',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Maallaqa Kaffaltame (Amount Paid)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          key: ValueKey('annual-fee-${annualFee ?? 'unset'}'),
                          initialValue: feeConfigured
                              ? annualFee.toStringAsFixed(2)
                              : '',
                          readOnly: true,
                          enableInteractiveSelection: false,
                          decoration: InputDecoration(
                            suffixText: subProv.settings.currency,
                            prefixIcon: const Icon(
                              Icons.monetization_on_outlined,
                              size: 20,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          validator: (_) {
                            if (!feeConfigured) {
                              return loc.translate('annualFeeNotConfigured');
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // STEP 2: Upload Receipt Photo
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildStepHeader(
                          context,
                          stepNumber: '2',
                          title: 'Fakkii Nagahee Olkaa\'aa (Upload Receipt)',
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: _isOptimizingReceipt
                              ? null
                              : _pickReceiptImage,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceBg(context),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                    _receiptBytes != null ||
                                        _receiptFileName != null
                                    ? AppColors.cyberEmerald
                                    : accent.withOpacity(0.45),
                                width: 1.4,
                              ),
                            ),
                            child: _isOptimizingReceipt
                                ? const Padding(
                                    padding: EdgeInsets.all(24),
                                    child: CircularProgressIndicator(),
                                  )
                                : _receiptBytes != null
                                ? Column(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.memory(
                                          _receiptBytes!,
                                          height: 180,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            color: AppColors.cyberEmerald,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              _receiptFileName ?? 'Receipt',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textPrimary(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: _pickReceiptImage,
                                            child: Text(
                                              'Jijjiiri',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: accent,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  )
                                : Column(
                                    children: [
                                      Container(
                                        width: 54,
                                        height: 54,
                                        decoration: BoxDecoration(
                                          color: accent.withOpacity(0.14),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.add_photo_alternate_rounded,
                                          color: accent,
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        'Fakkii nagahee galchuuf as tuqaa',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary(context),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Suuraa nagahee baankii ykn screenshot filadhaa',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.textSecondary(
                                            context,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // STEP 3: Reference Number & Date
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStepHeader(
                          context,
                          stepNumber: '3',
                          title: 'Odeeffannoo Nagahee (Receipt Details)',
                        ),
                        const SizedBox(height: 14),
                        Text(
                          loc.translate('transactionReference'),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _refCtrl,
                          decoration: InputDecoration(
                            hintText: 'Fkn: TB26110599182 ykn FT26110512345',
                            hintStyle: const TextStyle(fontSize: 12),
                            prefixIcon: const Icon(
                              Icons.receipt_outlined,
                              size: 20,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Lakkoofsi nagahee dirqama.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        Text(
                          loc.translate('paymentDate'),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: _pickDate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceBg(context),
                              border: Border.all(
                                color: AppColors.border(context),
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${_paymentDate.day}/${_paymentDate.month}/${_paymentDate.year}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary(context),
                                  ),
                                ),
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 18,
                                  color: AppColors.textSecondary(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          loc.translate('studentNoteOptional'),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _noteCtrl,
                          maxLines: 2,
                          decoration: InputDecoration(
                            hintText: 'Yaada dabalataa yoo qabaattan...',
                            hintStyle: const TextStyle(fontSize: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Submit Button
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: isDark
                            ? const Color(0xFF060A14)
                            : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      onPressed: subProv.isSubmitting || !feeConfigured
                          ? null
                          : () => _showConfirmDialog(context, loc),
                      child: subProv.isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                              ),
                            )
                          : Text(
                              loc.translate('submitPaymentBtn'),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
