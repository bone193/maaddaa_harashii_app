import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/custom_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/subscription_provider.dart';

class PaymentVerificationScreen extends StatefulWidget {
  const PaymentVerificationScreen({super.key});

  @override
  State<PaymentVerificationScreen> createState() =>
      _PaymentVerificationScreenState();
}

class _PaymentVerificationScreenState extends State<PaymentVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _refController = TextEditingController();
  final _amountController = TextEditingController(text: '1200');
  String _selectedBank = 'Commercial Bank of Ethiopia (CBE)';

  final List<String> _banks = [
    'Commercial Bank of Ethiopia (CBE)',
    'Awash Bank',
    'Telebirr',
  ];

  @override
  void dispose() {
    _refController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _onSubmit() async {
    if (_formKey.currentState!.validate()) {
      final authProv = context.read<AuthProvider>();
      final subProv = context.read<SubscriptionProvider>();
      final user = authProv.currentUser;

      final success = await subProv.submitReceipt(
        studentId: user?.id ?? 'temp_student',
        studentName: user?.fullName ?? 'Student',
        studentPhone: user?.phoneNumber ?? '',
        bankName: _selectedBank,
        transactionReference: _refController.text.trim(),
        amount: double.tryParse(_amountController.text.trim()) ?? 1200.0,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Ragaan kaffaltii keessanii ergamerra! Bulchaan sirnichaa erga mirkaneesse booda darsiileen hundi isiniif banamu.',
            ),
            backgroundColor: AppColors.statusPending,
            duration: Duration(seconds: 4),
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final subProv = context.watch<SubscriptionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('uploadReceipt')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Notice banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primaryLight.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Kaffaltii erga raawwattanii booda lakkoofsa nagahee (Transaction No.) fi ragaa asitti guutuun nuuf ergaa.',
                        style: const TextStyle(fontSize: 13, color: AppColors.primaryDark),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Bank Dropdown
              const Text('Baankii Kaffaltiin Itti Raawwatame', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedBank,
                items: _banks.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                onChanged: (val) => setState(() => _selectedBank = val!),
                decoration: const InputDecoration(prefixIcon: Icon(Icons.account_balance_rounded, color: AppColors.primary)),
              ),
              const SizedBox(height: 16),

              // Transaction Reference
              const Text('Lakkoofsa Mirkaneessa Kaffaltii (Transaction ID / Reference)', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _refController,
                decoration: const InputDecoration(
                  hintText: 'Fkn: FT260100234293 ykn TXN987654',
                  prefixIcon: Icon(Icons.receipt_long_rounded, color: AppColors.primary),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Amount
              const Text('Hanga Kaffalame (ETB)', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.monetization_on_outlined, color: AppColors.primary),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 24),

              // Simulated Receipt Image Picker
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate_rounded, size: 40, color: AppColors.primary),
                    SizedBox(height: 8),
                    Text('Suuraa Nagahee Kaffaltii Filadhu (Optional)', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              CustomButton(
                text: loc.translate('submit'),
                isLoading: subProv.isSubmitting,
                onPressed: _onSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
