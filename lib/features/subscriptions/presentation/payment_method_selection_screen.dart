import '../../../core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/payment_method_model.dart';
import '../../../core/constants/app_colors.dart';
import '../providers/subscription_provider.dart';
import '../../../core/constants/app_colors.dart';
import 'payment_submission_screen.dart';

class PaymentMethodSelectionScreen extends StatefulWidget {
  final int planMonths;
  final double? planAmount;

  const PaymentMethodSelectionScreen({
    super.key,
    this.planMonths = 12,
    this.planAmount,
  });

  @override
  State<PaymentMethodSelectionScreen> createState() =>
      _PaymentMethodSelectionScreenState();
}

class _PaymentMethodSelectionScreenState
    extends State<PaymentMethodSelectionScreen> {
  PaymentMethodModel? _selectedMethod;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<SubscriptionProvider>();
      if (prov.paymentMethods.isNotEmpty) {
        setState(() => _selectedMethod = prov.paymentMethods.first);
      }
    });
  }

  IconData _getMethodIcon(String code) {
    switch (code.toLowerCase()) {
      case 'telebirr':
        return Icons.phone_android_rounded;
      case 'cbe':
      case 'awash':
        return Icons.account_balance_rounded;
      case 'cbe_birr':
        return Icons.mobile_friendly_rounded;
      case 'cash':
        return Icons.payments_rounded;
      default:
        return Icons.credit_card_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final subProv = context.watch<SubscriptionProvider>();
    final methods = subProv.paymentMethods;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          loc.translate('selectPaymentMethod'),
          style: TextStyle(
            color: AppColors.textPrimary(context),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBg(context),
          border: Border(top: BorderSide(color: AppColors.border(context))),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF15803D),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: Text(
                '${loc.translate('continueBtn')} (${_selectedMethod?.name ?? ""})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              onPressed: _selectedMethod == null
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PaymentSubmissionScreen(
                            method: _selectedMethod!,
                            planMonths: widget.planMonths,
                            planAmount: widget.planAmount,
                          ),
                        ),
                      );
                    },
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // How to pay instructions banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceBg(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: Color(0xFF15803D),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Akkaataa Kaffaltii (Payment Guide)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF166534),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '1. Mala kaffaltii mijatu filadhaa.\n2. Lakkoofsa herregaatti maallaqa ergaa.\n3. Lakkoofsa nagahee (Transaction No.) galchaa.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF14532D),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            Text(
              loc.translate('paymentMethods'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary(context),
              ),
            ),
            const SizedBox(height: 12),

            // Payment Methods List
            ...methods.map((method) {
              final isSelected = _selectedMethod?.id == method.id;

              return InkWell(
                onTap: () => setState(() => _selectedMethod = method),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF15803D)
                          : const Color(0xFFE2E8F0),
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isSelected ? 0.04 : 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _getMethodIcon(method.code),
                              color: isSelected
                                  ? const Color(0xFF15803D)
                                  : const Color(0xFF475569),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  method.name,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? const Color(0xFF15803D)
                                        : const Color(0xFF0F172A),
                                  ),
                                ),
                                if (method.bankName != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    method.bankName!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Radio<PaymentMethodModel>(
                            value: method,
                            groupValue: _selectedMethod,
                            activeColor: const Color(0xFF15803D),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedMethod = val);
                              }
                            },
                          ),
                        ],
                      ),
                      if (method.accountNumber != null) ...[
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  loc.translate('accountNumber'),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  method.accountNumber!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                    color: AppColors.textPrimary(context),
                                  ),
                                ),
                              ],
                            ),
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                backgroundColor: const Color(0xFFF1F5F9),
                              ),
                              icon: const Icon(
                                Icons.copy_rounded,
                                size: 14,
                                color: Color(0xFF15803D),
                              ),
                              label: const Text(
                                'Koppii',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF15803D),
                                ),
                              ),
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: method.accountNumber!),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${method.accountNumber} ${loc.translate('copiedSuccess')}',
                                    ),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                      if (method.accountHolder != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              '${loc.translate('accountHolder')}: ',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            Text(
                              method.accountHolder!,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (method.instructions != null &&
                          method.instructions!.isNotEmpty) ...[
                        SizedBox(height: 8),
                        Text(
                          method.instructions!,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary(context),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
