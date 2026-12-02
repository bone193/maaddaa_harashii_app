import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/theme/app_theme.dart';

class DeggersaScreen extends StatefulWidget {
  const DeggersaScreen({super.key});

  @override
  State<DeggersaScreen> createState() => _DeggersaScreenState();
}

class _DeggersaScreenState extends State<DeggersaScreen> {
  final _amountController = TextEditingController();
  final _amountFormKey = GlobalKey<FormState>();
  final _amountSectionKey = GlobalKey();

  String _selectedPurpose = 'generalSupport';
  String _frequency = 'oneTime';
  bool _isAnonymous = true;

  static const _purposes = <(String, IconData)>[
    ('generalSupport', Icons.volunteer_activism_rounded),
    ('islamicEducationSupport', Icons.menu_book_rounded),
    ('studentSupport', Icons.school_rounded),
    ('booksMaterialsSupport', Icons.auto_stories_rounded),
    ('educationProjectsSupport', Icons.lightbulb_rounded),
    ('technologySupport', Icons.devices_rounded),
    ('infrastructureSupport', Icons.domain_rounded),
    ('sponsorshipSupport', Icons.handshake_rounded),
    ('partnershipSupport', Icons.groups_rounded),
    ('otherSupport', Icons.more_horiz_rounded),
  ];

  static const _paymentMethods = <(String, IconData)>[
    ('Commercial Bank of Ethiopia (CBE)', Icons.account_balance_rounded),
    ('Awash Bank', Icons.account_balance_rounded),
    ('Oromia Bank', Icons.account_balance_rounded),
    ('Telebirr', Icons.phone_android_rounded),
    ('E-Birr', Icons.phone_android_rounded),
  ];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _scrollToAmount() {
    Scrollable.ensureVisible(
      _amountSectionKey.currentContext ?? context,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _showSupportProposal(
    BuildContext context,
    AppLocalizations loc,
  ) async {
    final formKey = GlobalKey<FormState>();
    final contactController = TextEditingController();
    final offerController = TextEditingController();
    final itemController = TextEditingController();
    final quantityController = TextEditingController();
    final organizationController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final additionalInfoController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.viewInsetsOf(sheetContext).bottom + 20,
        ),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  loc.translate('nonFinancialSupport'),
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                _PrototypeNotice(text: loc.translate('proposalPreviewOnly')),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: loc.translate(_selectedPurpose),
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: loc.translate('supportCategory'),
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: contactController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: loc.translate('contactPerson'),
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? loc.translate('contactPerson')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: offerController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: loc.translate('offerDetails'),
                    alignLabelWithHint: true,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? loc.translate('offerDetails')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: itemController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: loc.translate('offeredItem'),
                    prefixIcon: const Icon(Icons.inventory_2_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: loc.translate('quantityOptional'),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: organizationController,
                  decoration: InputDecoration(
                    labelText: loc.translate('organizationOptional'),
                    prefixIcon: const Icon(Icons.business_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: loc.translate('phoneOptional'),
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: loc.translate('emailOptional'),
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: additionalInfoController,
                  minLines: 2,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: loc.translate('additionalInfoOptional'),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  loc.translate('preferredContact'),
                  style: Theme.of(sheetContext).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Text(loc.translate('contactNotConfigured')),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    Navigator.of(sheetContext).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(loc.translate('proposalNotSaved')),
                        duration: const Duration(seconds: 4),
                      ),
                    );
                  },
                  icon: const Icon(Icons.visibility_outlined),
                  label: Text(loc.translate('submitProposal')),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    contactController.dispose();
    offerController.dispose();
    itemController.dispose();
    quantityController.dispose();
    organizationController.dispose();
    phoneController.dispose();
    emailController.dispose();
    additionalInfoController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    final loc = AppLocalizations.of(context);

    return Theme(
      data: AppTheme.lightTheme,
      child: Directionality(
        textDirection: language.textDirection,
        child: Scaffold(
          backgroundColor: AppColors.scaffoldBg(context),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final horizontalPadding = constraints.maxWidth >= 900
                  ? 64.0
                  : constraints.maxWidth >= 600
                  ? 32.0
                  : 16.0;

              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  16,
                  horizontalPadding,
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHero(context, loc),
                        const SizedBox(height: 18),
                        _buildPurposeSection(context, loc),
                        const SizedBox(height: 18),
                        _buildFinancialSupport(context, loc),
                        const SizedBox(height: 18),
                        _buildPaymentMethods(context, loc),
                        const SizedBox(height: 18),
                        _buildNonFinancialSupport(context, loc),
                        const SizedBox(height: 18),
                        _buildTransparencyAndFaq(context, loc),
                        const SizedBox(height: 18),
                        _buildContactEmptyState(context, loc),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context, AppLocalizations loc) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F5132), Color(0xFF087A45)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.goldAccent, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardBg(context).withValues(alpha: 0.14),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.goldAccent, width: 1.5),
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              color: AppColors.goldAccent,
              size: 34,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'MAADDAA HARAASHII SHEEKH ADAM TUULA',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            loc.translate('supportProjectTitle'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.goldAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            loc.translate('institutionalSupportIntro'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: Colors.white, height: 1.5),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _scrollToAmount,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.goldAccent,
              foregroundColor: const Color(0xFF0F5132),
            ),
            icon: const Icon(Icons.favorite_outline_rounded),
            label: Text(loc.translate('contributeBtn')),
          ),
        ],
      ),
    );
  }

  Widget _buildPurposeSection(BuildContext context, AppLocalizations loc) {
    return _sectionCard(
      context,
      title: loc.translate('supportPurposeTitle'),
      icon: Icons.flag_outlined,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _purposes.map((purpose) {
          final selected = _selectedPurpose == purpose.$1;
          return ChoiceChip(
            avatar: Icon(
              purpose.$2,
              size: 18,
              color: selected ? Colors.white : AppColors.primary,
            ),
            label: Text(loc.translate(purpose.$1)),
            selected: selected,
            showCheckmark: false,
            selectedColor: AppColors.primary,
            labelStyle: TextStyle(
              color: selected ? Colors.white : AppColors.textPrimary(context),
              fontWeight: FontWeight.w600,
            ),
            onSelected: (_) => setState(() => _selectedPurpose = purpose.$1),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFinancialSupport(BuildContext context, AppLocalizations loc) {
    return _sectionCard(
      context,
      key: _amountSectionKey,
      title: loc.translate('customAmount'),
      icon: Icons.payments_outlined,
      child: Form(
        key: _amountFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _amountController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: TextStyle(
                color: AppColors.textPrimary(context),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                labelText: loc.translate('customAmount'),
                hintText: loc.translate('amountHint'),
                prefixIcon: const Icon(Icons.currency_exchange_rounded),
                suffixText: 'ETB',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return loc.translate('amountRequired');
                }
                final amount = double.tryParse(value.trim());
                if (amount == null || amount <= 0) {
                  return loc.translate('amountPositive');
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _frequency,
              decoration: InputDecoration(
                labelText: loc.translate('contributionFrequency'),
                prefixIcon: const Icon(Icons.event_repeat_rounded),
              ),
              items:
                  [
                        ('oneTime', loc.translate('oneTime')),
                        ('monthly', loc.translate('monthly')),
                        ('yearly', loc.translate('yearly')),
                      ]
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.$1,
                          child: Text(item.$2),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _frequency = value);
              },
            ),
            if (_frequency != 'oneTime') ...[
              SizedBox(height: 8),
              Text(
                loc.translate('manualRecurringNote'),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.textSecondary(context)),
              ),
            ],
            SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _isAnonymous,
              title: Text(loc.translate('anonymousContribution')),
              onChanged: (value) => setState(() => _isAnonymous = value),
            ),
            Text(
              loc.translate('privacySummary'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.textSecondary(context)),
            ),
            const SizedBox(height: 14),
            _PrototypeNotice(
              text: loc.translate('paymentConfigurationPending'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: null,
              icon: const Icon(Icons.lock_outline_rounded),
              label: Text(loc.translate('noPaymentMethods')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethods(BuildContext context, AppLocalizations loc) {
    return _sectionCard(
      context,
      title: loc.translate('paymentMethods'),
      icon: Icons.account_balance_wallet_outlined,
      child: Column(
        children: [
          Text(
            loc.translate('noPaymentMethods'),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary(context)),
          ),
          const SizedBox(height: 12),
          ..._paymentMethods.map(
            (method) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(method.$2, color: AppColors.primary),
              title: Text(method.$1),
              subtitle: Text(loc.translate('accountNotConfigured')),
              trailing: const Icon(Icons.info_outline_rounded),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNonFinancialSupport(BuildContext context, AppLocalizations loc) {
    return _sectionCard(
      context,
      title: loc.translate('nonFinancialSupport'),
      icon: Icons.volunteer_activism_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            loc.translate('nonFinancialSupportDescription'),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary(context), height: 1.5),
          ),
          const SizedBox(height: 12),
          _PrototypeNotice(text: loc.translate('proposalPreviewOnly')),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _showSupportProposal(context, loc),
            icon: const Icon(Icons.edit_note_rounded),
            label: Text(loc.translate('submitProposal')),
          ),
        ],
      ),
    );
  }

  Widget _buildTransparencyAndFaq(BuildContext context, AppLocalizations loc) {
    return Column(
      children: [
        _sectionCard(
          context,
          title: loc.translate('transparencyReports'),
          icon: Icons.fact_check_outlined,
          child: Text(
            loc.translate('noPublishedReports'),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary(context)),
          ),
        ),
        SizedBox(height: 18),
        _sectionCard(
          context,
          title: loc.translate('faqSection'),
          icon: Icons.help_outline_rounded,
          child: Text(
            loc.translate('noPublishedFaqs'),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary(context)),
          ),
        ),
      ],
    );
  }

  Widget _buildContactEmptyState(BuildContext context, AppLocalizations loc) {
    return _sectionCard(
      context,
      title: loc.translate('institutionalContact'),
      icon: Icons.contact_support_outlined,
      child: Text(
        loc.translate('contactNotConfigured'),
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: AppColors.textSecondary(context)),
      ),
    );
  }

  Widget _sectionCard(
    BuildContext context, {
    Key? key,
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      key: key,
      color: AppColors.cardBg(context),
      elevation: AppColors.isDark(context) ? 0 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AppColors.border(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.accent(context).withOpacity(0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(icon, color: AppColors.accent(context)),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textPrimary(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _PrototypeNotice extends StatelessWidget {
  const _PrototypeNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD8B45A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: Color(0xFF815E16),
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFF563F10), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
