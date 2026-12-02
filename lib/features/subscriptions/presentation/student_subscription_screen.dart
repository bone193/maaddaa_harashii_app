import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/annual_subscription_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/widgets/auth_required_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../../courses/providers/courses_provider.dart';
import '../providers/subscription_provider.dart';
import 'payment_method_selection_screen.dart';
import 'student_payment_history_screen.dart';

class StudentSubscriptionScreen extends StatefulWidget {
  const StudentSubscriptionScreen({super.key});

  @override
  State<StudentSubscriptionScreen> createState() =>
      _StudentSubscriptionScreenState();
}

class _StudentSubscriptionScreenState extends State<StudentSubscriptionScreen> {
  int _selectedPlanMonths = 12; // 12 = Annual, 3 = Quarterly (3 Months)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().currentUser;
      if (user != null && !context.read<AuthProvider>().isVisitor) {
        context.read<SubscriptionProvider>().loadStudentData(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final authProv = context.watch<AuthProvider>();
    if (authProv.isVisitor &&
        !(SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady)) {
      return const AuthRequiredPage();
    }
    final subProv = context.watch<SubscriptionProvider>();
    final coursesProv = context.watch<CoursesProvider>();

    final user = authProv.currentUser;
    final sub = subProv.currentSubscription;
    final status =
        user?.subscriptionStatus ?? sub?.status ?? SubscriptionStatus.none;

    final feeSetting = subProv.settings;
    final isFeeConfigured = feeSetting.isConfigured;
    final feeAmount = feeSetting.annualFee;
    final canStartPayment =
        user?.role == UserRole.student &&
        isFeeConfigured &&
        feeAmount != null &&
        feeAmount > 0 &&
        subProv.paymentMethods.any((method) => method.isActive);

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
          loc.translate('annualSubscriptionTitle'),
          style: TextStyle(
            color: AppColors.textPrimary(context),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.history_rounded,
              color: AppColors.accent(context),
            ),
            tooltip: loc.translate('paymentHistory'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const StudentPaymentHistoryScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: subProv.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF15803D)),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Status Overview Card
                  _buildStatusBanner(context, loc, status, sub),

                  SizedBox(height: 16),

                  // 2. Annual Fee Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border(context)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              loc.translate('subscriptionOverview'),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceBg(context),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${feeSetting.durationMonths} ${loc.translate('monthTab')}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textSecondary(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (isFeeConfigured &&
                            feeAmount != null &&
                            feeAmount > 0) ...[
                          // Plan Toggle: Annual (12 Months) vs Quarterly (3 Months)
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedPlanMonths = 12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _selectedPlanMonths == 12
                                          ? AppColors.accent(
                                              context,
                                            ).withOpacity(0.16)
                                          : AppColors.surfaceBg(context),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _selectedPlanMonths == 12
                                            ? AppColors.accent(context)
                                            : AppColors.border(context),
                                        width: _selectedPlanMonths == 12
                                            ? 1.5
                                            : 1,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          'Waggaa (12 Ji\'a)',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary(
                                              context,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${feeAmount.toInt()} ${feeSetting.currency}',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.accent(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedPlanMonths = 3),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _selectedPlanMonths == 3
                                          ? AppColors.accent(
                                              context,
                                            ).withOpacity(0.16)
                                          : AppColors.surfaceBg(context),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _selectedPlanMonths == 3
                                            ? AppColors.accent(context)
                                            : AppColors.border(context),
                                        width: _selectedPlanMonths == 3
                                            ? 1.5
                                            : 1,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          'Ji\'a 3 (Quarterly)',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary(
                                              context,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${(feeSetting.effectiveQuarterlyFee ?? feeAmount).toInt()} ${feeSetting.currency}',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.accent(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '${(_selectedPlanMonths == 3 ? (feeSetting.effectiveQuarterlyFee ?? feeAmount) : feeAmount).toInt()}',
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary(context),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  _selectedPlanMonths == 3
                                      ? '${feeSetting.currency} (Ji\'a 3)'
                                      : '${feeSetting.currency} (${loc.translate('annualSubscriptionTitle')})',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary(context),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  size: 20,
                                  color: Color(0xFFB45309),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    loc.translate('annualFeeNotConfigured'),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF92400E),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: 12),
                        Text(
                          'Kaffaltiin waggaa kun darsiilee, barreeffamoota, sagalee, fi viidiyoolee sadarkaa keessaniif qophaa\'an hunda kan hammate dha.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary(context),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // 3. Courses Included Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.menu_book_rounded,
                              size: 18,
                              color: Color(0xFF15803D),
                            ),
                            SizedBox(width: 8),
                            Text(
                              loc.translate('coursesIncluded'),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary(context),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...coursesProv.courses.map((course) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 16,
                                  color: Color(0xFF16A34A),
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    course.title,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // 4. Subscription Benefits
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.translate('subscriptionBenefitsTitle'),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildBenefitItem(
                          'Darsiilee hunda (Aqidah, Fiqh, Siiraa) daangaa malee dhaggeeffachuu',
                        ),
                        _buildBenefitItem(
                          'Sagalee (Audio) fi Kitaabota PDF bilbilatti fe\'achuu (Offline)',
                        ),
                        _buildBenefitItem(
                          'Barsiisotaaf gaaffii dhiyeessuu fi deebii argachuu (Q&A)',
                        ),
                        _buildBenefitItem(
                          'Qormaata seera qabeessa fudhachuu fi ragaa xumuraa argachuu',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 5. Action Buttons
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF15803D),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.payment_rounded, size: 20),
                      label: Text(
                        status == SubscriptionStatus.approved
                            ? loc.translate('renewAnnualBtn')
                            : loc.translate('selectPaymentMethod'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: canStartPayment
                          ? () {
                              final selectedAmount = _selectedPlanMonths == 3
                                  ? feeSetting.effectiveQuarterlyFee
                                  : feeAmount;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => PaymentMethodSelectionScreen(
                                    planMonths: _selectedPlanMonths,
                                    planAmount: selectedAmount,
                                  ),
                                ),
                              );
                            }
                          : null,
                    ),
                  ),
                  if (isFeeConfigured && subProv.paymentMethods.isEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      loc.translate('paymentMethodUnavailable'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFB45309),
                        fontSize: 12,
                      ),
                    ),
                  ],

                  const SizedBox(height: 10),

                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0F172A),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.receipt_long_rounded, size: 18),
                      label: Text(
                        loc.translate('paymentHistory'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const StudentPaymentHistoryScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildBenefitItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            size: 16,
            color: Color(0xFF15803D),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary(context),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBanner(
    BuildContext context,
    AppLocalizations loc,
    SubscriptionStatus status,
    AnnualSubscriptionModel? sub,
  ) {
    Color bg;
    Color border;
    Color iconColor;
    IconData icon;
    String title;
    String subtitle;

    switch (status) {
      case SubscriptionStatus.approved:
        bg = const Color(0xFFECFDF5);
        border = const Color(0xFFA7F3D0);
        iconColor = const Color(0xFF059669);
        icon = Icons.verified_rounded;
        title = loc.translate('statusApproved');
        final days = sub?.daysRemaining ?? 312;
        subtitle =
            '${loc.translate('daysRemaining', params: {'days': '$days'})} • ${loc.translate('statusApproved')}';
        break;
      case SubscriptionStatus.pending:
        bg = const Color(0xFFFFFBEB);
        border = const Color(0xFFFDE68A);
        iconColor = const Color(0xFFD97706);
        icon = Icons.hourglass_top_rounded;
        title = loc.translate('statusPendingVerification');
        subtitle = loc.translate('statusPendingVerification');
        break;
      case SubscriptionStatus.rejected:
        bg = const Color(0xFFFEF2F2);
        border = const Color(0xFFFECACA);
        iconColor = const Color(0xFFDC2626);
        icon = Icons.cancel_rounded;
        title = loc.translate('statusRejected');
        subtitle = sub?.rejectionReason != null
            ? '${loc.translate('rejectionReasonLabel')}: ${sub!.rejectionReason}'
            : loc.translate('statusRejected');
        break;
      case SubscriptionStatus.expired:
        bg = const Color(0xFFF8FAFC);
        border = const Color(0xFFE2E8F0);
        iconColor = const Color(0xFF64748B);
        icon = Icons.history_rounded;
        title = loc.translate('statusExpired');
        subtitle = loc.translate('renewInstruction');
        break;
      case SubscriptionStatus.none:
        bg = const Color(0xFFFEF2F2);
        border = const Color(0xFFFECACA);
        iconColor = const Color(0xFFDC2626);
        icon = Icons.lock_outline_rounded;
        title = loc.translate('statusNotPaid');
        subtitle = loc.translate('contentLockedAnnualPayment');
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.cardBg(context),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4),
              ],
            ),
            child: Icon(icon, size: 24, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary(context),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
