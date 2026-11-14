import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/payment_method_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/subscription_provider.dart';
import 'student_payment_history_screen.dart';

class PaymentSubmissionScreen extends StatefulWidget {
  final PaymentMethodModel method;

  const PaymentSubmissionScreen({
    super.key,
    required this.method,
  });

  @override
  State<PaymentSubmissionScreen> createState() =>
      _PaymentSubmissionScreenState();
}

class _PaymentSubmissionScreenState extends State<PaymentSubmissionScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountCtrl;
  final TextEditingController _refCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();
  DateTime _paymentDate = DateTime.now();
  String? _uploadedReceiptName;

  @override
  void initState() {
    super.initState();
    final fee = context.read<SubscriptionProvider>().settings.annualFee ?? 500.0;
    _amountCtrl = TextEditingController(text: fee.toInt().toString());
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime.now().subtract(const Duration(days: 60)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF15803D),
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

  void _simulateReceiptUpload() {
    setState(() {
      _uploadedReceiptName =
          'nagahee_${widget.method.code}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fakkii nagahee filatameera (Receipt attached).'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _showConfirmDialog(BuildContext context, AppLocalizations loc) {
    if (!_formKey.currentState!.validate()) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(
              Icons.help_outline_rounded,
              color: Color(0xFF15803D),
              size: 24,
            ),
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
            Text('• Mala: ${widget.method.name}',
                style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 4),
            Text('• Maallaqa: ${_amountCtrl.text.trim()} ETB',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('• Nagahee ID: ${_refCtrl.text.trim()}',
                style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
            const Text(
              'Hubachiisa: Kaffaltiin ergamee bulchiinsaan erga mirkanaa\'ee booda darsiileen isiniif banamu.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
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

    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 500.0;
    final success = await subProv.submitPayment(
      studentId: user?.id ?? 'temp_student',
      studentName: user?.fullName ?? 'Barataa',
      studentPhone: user?.phoneNumber ?? '',
      paymentMethodId: widget.method.id,
      paymentMethodName: widget.method.name,
      amount: amount,
      currency: subProv.settings.currency,
      transactionReference: _refCtrl.text.trim(),
      paymentDate: _paymentDate,
      receiptStoragePath: _uploadedReceiptName != null
          ? 'receipts/${user?.id}/$_uploadedReceiptName'
          : null,
      studentNote: _noteCtrl.text.trim(),
    );

    if (success && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF15803D),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Kaffaltiin Keessan Ergamerra!',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Kaffaltiin keessan bulchiinsaan mirkaneessa eegaa jira. Darsiileen akkuma mirkanaa\'een banamu.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF15803D),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.of(ctx).pop(); // pop dialog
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

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final subProv = context.watch<SubscriptionProvider>();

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
          loc.translate('submitPaymentBtn'),
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Selected Method Header Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.payments_rounded,
                        color: Color(0xFF15803D),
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
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          if (widget.method.accountNumber != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              '${loc.translate('accountNumber')}: ${widget.method.accountNumber}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Form Container Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Amount Paid
                    const Text(
                      'Maallaqa Kaffaltame (Amount Paid)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        suffixText: subProv.settings.currency,
                        prefixIcon: const Icon(
                          Icons.monetization_on_outlined,
                          size: 20,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Maaloo maallaqa galchaa.';
                        }
                        if (double.tryParse(val.trim()) == null) {
                          return 'Lakkoofsa sirrii galchaa.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 14),

                    // Transaction Reference
                    Text(
                      loc.translate('transactionReference'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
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
                          borderRadius: BorderRadius.circular(10),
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

                    // Payment Date
                    Text(
                      loc.translate('paymentDate'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_paymentDate.day}/${_paymentDate.month}/${_paymentDate.year}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 18,
                              color: Color(0xFF64748B),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Optional Receipt Image Attachment
                    Text(
                      loc.translate('uploadReceiptOptional'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _simulateReceiptUpload,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          border: Border.all(
                            color: _uploadedReceiptName != null
                                ? const Color(0xFF15803D)
                                : const Color(0xFFE2E8F0),
                            style: BorderStyle.solid,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _uploadedReceiptName != null
                                  ? Icons.image_rounded
                                  : Icons.add_photo_alternate_outlined,
                              color: _uploadedReceiptName != null
                                  ? const Color(0xFF15803D)
                                  : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _uploadedReceiptName ??
                                    'Fakkii nagahee filadhaa (Click to attach)',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _uploadedReceiptName != null
                                      ? const Color(0xFF15803D)
                                      : const Color(0xFF64748B),
                                  fontWeight: _uploadedReceiptName != null
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            if (_uploadedReceiptName != null)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: Color(0xFF15803D),
                                size: 18,
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Optional Student Note
                    Text(
                      loc.translate('studentNoteOptional'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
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
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Verification Notice Banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(
                      Icons.shield_outlined,
                      size: 20,
                      color: Color(0xFFD97706),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Kaffaltiin ergamee bulchaan mirkaneessuun dirqama. Darsiileen akkuma mirkanaa\'een banamu.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF92400E),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Submit Button
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF15803D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: subProv.isSubmitting
                      ? null
                      : () => _showConfirmDialog(context, loc),
                  child: subProv.isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.2,
                          ),
                        )
                      : Text(
                          loc.translate('submitPaymentBtn'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
