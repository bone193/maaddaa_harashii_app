import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/models/project_support_models.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/project_support_provider.dart';
import 'admin/personal_project_support_admin_screen.dart';
import 'client_portal/client_portal_access_screen.dart';
import 'widgets/client_review_dialog.dart';
import 'widgets/portfolio_details_dialog.dart';
import 'widgets/project_request_dialog.dart';

class ProjectSupportScreen extends StatefulWidget {
  const ProjectSupportScreen({super.key});

  @override
  State<ProjectSupportScreen> createState() => _ProjectSupportScreenState();
}

class _ProjectSupportScreenState extends State<ProjectSupportScreen> {
  final _amountInputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _paymentSectionKey = GlobalKey();

  // Keep the support page light to match Home and improve readability.
  bool get _isDark => false;
  Color get _scaffoldBg => AppColors.backgroundLight;
  Color get _cardBg => AppColors.cardLight;
  Color get _headingColor => AppColors.textPrimaryLight;
  Color get _bodyColor => AppColors.textSecondaryLight;
  Color get _mutedColor => const Color(0xFF64748B);
  Color get _primaryAccent => AppColors.primary;
  Color get _goldAccentColor => AppColors.secondaryDark;
  Color get _cardBorder => const Color(0xFFCBD5E1);
  Color get _itemBg => const Color(0xFFF1F5F9);

  @override
  void dispose() {
    _amountInputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToPayment() {
    Scrollable.ensureVisible(
      _paymentSectionKey.currentContext ?? context,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final langProv = context.watch<LanguageProvider>();
    final supportProv = context.watch<ProjectSupportProvider>();
    final settings = supportProv.pageSettings;
    final profile = supportProv.creatorProfile;
    final fontDelta = supportProv.fontScaleDelta;

    // Check Maintenance & Archived modes
    if (settings.lifecycleStatus == PageLifecycleStatus.maintenance) {
      return Theme(
        data: AppTheme.lightTheme,
        child: Scaffold(
          backgroundColor: _scaffoldBg,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            title: Text(loc.translate('projectDevSupportTitle')),
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.build_circle_rounded,
                    size: 64,
                    color: AppColors.amberGold,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Fuula kana yeroo muraasaaf suphaa jirra.',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _headingColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    settings.maintenanceMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: _mutedColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Theme(
      data: AppTheme.lightTheme,
      child: Directionality(
        textDirection: langProv.textDirection,
        child: Scaffold(
          backgroundColor: _scaffoldBg,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            title: Text(
              loc.translate('projectDevSupportTitle'),
              style: TextStyle(
                color: Colors.white,
                fontSize: 15 + fontDelta,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              // Accessibility Font Size Adjuster (A- / A+)
              IconButton(
                icon: const Icon(
                  Icons.text_decrease_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                tooltip: 'Font Xiqqaadhu',
                onPressed: () => supportProv.adjustFontSize(-1.0),
              ),
              IconButton(
                icon: const Icon(
                  Icons.text_increase_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                tooltip: 'Font Guddisi',
                onPressed: () => supportProv.adjustFontSize(1.0),
              ),
              // In-page Language Selector
              PopupMenuButton<Locale>(
                icon: const Icon(
                  Icons.translate_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                tooltip: loc.translate('appLanguage'),
                onSelected: (locale) =>
                    langProv.changeLanguage(locale.languageCode),
                itemBuilder: (ctx) => [
                  const PopupMenuItem(
                    value: Locale('om'),
                    child: Text('Afaan Oromoo (Default)'),
                  ),
                  const PopupMenuItem(
                    value: Locale('am'),
                    child: Text('አማርኛ (Amharic)'),
                  ),
                  const PopupMenuItem(
                    value: Locale('ar'),
                    child: Text('العربية (Arabic RTL)'),
                  ),
                  const PopupMenuItem(
                    value: Locale('en'),
                    child: Text('English'),
                  ),
                ],
              ),
            ],
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 900;
              final isTablet =
                  constraints.maxWidth >= 600 && constraints.maxWidth < 900;
              final horizontalPadding = isDesktop
                  ? 64.0
                  : (isTablet ? 32.0 : 16.0);

              return SingleChildScrollView(
                controller: _scrollController,
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 16,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // CRITICAL DISCLOSURE BANNER (Page A vs Page B Distinction)
                        _buildMandatoryDisclosureBanner(loc, fontDelta),
                        const SizedBox(height: 18),

                        // 1. HERO SECTION
                        if (settings.sectionVisibility['hero'] ?? true)
                          _buildHeroSection(loc, fontDelta),
                        const SizedBox(height: 22),

                        // 2. PROJECT STORY & CREATOR
                        if (settings.sectionVisibility['story'] ?? true)
                          _buildProjectStorySection(profile, loc, fontDelta),
                        const SizedBox(height: 22),

                        // 3. PROBLEMS & SOLUTIONS
                        if (settings.sectionVisibility['problemsSolutions'] ??
                            true)
                          _buildProblemsAndSolutionsSection(
                            profile,
                            loc,
                            fontDelta,
                          ),
                        const SizedBox(height: 22),

                        // 4. GOALS & VISION
                        if (settings.sectionVisibility['goalsVision'] ?? true)
                          _buildGoalsAndVisionSection(profile, loc, fontDelta),
                        const SizedBox(height: 22),

                        // 5. SUPPORTERS' ROLE
                        if (settings.sectionVisibility['supportersRole'] ??
                            true)
                          _buildSupportersRoleSection(loc, fontDelta),
                        const SizedBox(height: 22),

                        // 6. RELIGIOUS REMINDER
                        if (settings.sectionVisibility['religiousMessage'] ??
                            true)
                          _buildReligiousSection(loc, fontDelta),
                        const SizedBox(height: 22),

                        // 7. PROJECT DEVELOPMENT JOURNEY (Weight-based progress)
                        if (settings.sectionVisibility['developmentJourney'] ??
                            true)
                          _buildJourneySection(supportProv, loc, fontDelta),
                        const SizedBox(height: 22),

                        // 8. SUPPORT OPTIONS (Financial & Non-Cash)
                        if (settings.sectionVisibility['supportTypes'] ?? true)
                          _buildSupportTypesSection(
                            supportProv,
                            loc,
                            fontDelta,
                          ),
                        const SizedBox(height: 22),

                        // 9. PAYMENT METHODS & INSTRUCTIONS
                        if (settings.sectionVisibility['paymentMethods'] ??
                            true)
                          _buildPaymentMethodsSection(
                            supportProv,
                            loc,
                            fontDelta,
                          ),
                        const SizedBox(height: 22),

                        // 10. MEDIA & SCREENSHOTS GALLERY
                        if (settings.sectionVisibility['media'] ?? true)
                          _buildMediaGallerySection(
                            supportProv,
                            loc,
                            fontDelta,
                          ),
                        const SizedBox(height: 22),

                        // 11. FREELANCE & DEV SERVICES
                        if (settings.sectionVisibility['softwareServices'] ??
                            true)
                          _buildFreelanceServicesSection(
                            supportProv,
                            loc,
                            fontDelta,
                          ),
                        const SizedBox(height: 22),

                        // 12. PORTFOLIO SHOWCASE
                        if (settings.sectionVisibility['portfolio'] ?? true)
                          _buildPortfolioSection(supportProv, loc, fontDelta),
                        const SizedBox(height: 22),

                        // 13. CLIENT REVIEWS & TESTIMONIALS
                        if (settings.sectionVisibility['clientReviews'] ?? true)
                          _buildClientReviewsSection(
                            supportProv,
                            loc,
                            fontDelta,
                          ),
                        const SizedBox(height: 22),

                        // 14. FAQ (Expandable)
                        if (settings.sectionVisibility['faq'] ?? true)
                          _buildFaqSection(supportProv, loc, fontDelta),
                        const SizedBox(height: 22),

                        // 15. CONTACT OPTIONS
                        if (settings.sectionVisibility['contact'] ?? true)
                          _buildContactSection(profile, loc, fontDelta),
                        const SizedBox(height: 22),

                        // 16. CLIENT PORTAL & ADMIN SHORTCUTS
                        _buildPortalsAndAdminRow(context, loc, fontDelta),
                        const SizedBox(height: 24),

                        // 17. THANK YOU CARD
                        if (settings.sectionVisibility['thankYou'] ?? true)
                          _buildThankYouSection(loc, fontDelta),
                        const SizedBox(height: 32),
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

  // MANDATORY DISCLOSURE BANNER
  Widget _buildMandatoryDisclosureBanner(
    AppLocalizations loc,
    double fontDelta,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF59E0B), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_rounded,
            color: _isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hubachiisa Ijoo: Deeggarsi appii kanaaf',
                  style: TextStyle(
                    fontSize: 13 + fontDelta,
                    fontWeight: FontWeight.bold,
                    color: _isDark
                        ? const Color(0xFFFDE68A)
                        : const Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Deeggarsi kun appii kanaaf qofa; maallaqa dhaabbata barnootaa miti. Gumaachuun fedhii keessan qofa.',
                  style: TextStyle(
                    fontSize: 11.5 + fontDelta,
                    color: _isDark
                        ? const Color(0xFFFEF3C7)
                        : const Color(0xFF78350F),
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

  // 1. HERO SECTION
  Widget _buildHeroSection(AppLocalizations loc, double fontDelta) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F5132), Color(0xFF136A3C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.goldAccent, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F5132).withValues(alpha: 0.2),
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
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.goldAccent, width: 1.5),
            ),
            child: const Icon(
              Icons.laptop_chromebook_rounded,
              color: AppColors.goldAccent,
              size: 36,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Deeggarsa appii kanaaf',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17 + fontDelta,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Gumaachi keessan appii barnootaa kana fooyyessuuf nu gargaara.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5 + fontDelta,
              color: const Color(0xFFDDF5E6),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.goldAccent,
              foregroundColor: const Color(0xFF0F5132),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            icon: const Icon(Icons.favorite_rounded, size: 18),
            label: Text(
              'Deeggarsa kenni',
              style: TextStyle(
                fontSize: 13 + fontDelta,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: _scrollToPayment,
          ),
        ],
      ),
    );
  }

  // 2. PROJECT STORY
  Widget _buildProjectStorySection(
    ProjectCreatorProfileModel profile,
    AppLocalizations loc,
    double fontDelta,
  ) {
    return _buildSectionCard(
      title: 'Seenaa appii kanaa',
      icon: Icons.auto_stories_rounded,
      fontDelta: fontDelta,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: _primaryAccent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.publicTitle, // "Qopheessaa Pirojektii" - no personal name publicly
                      style: TextStyle(
                        fontSize: 14 + fontDelta,
                        fontWeight: FontWeight.bold,
                        color: _headingColor,
                      ),
                    ),
                    Text(
                      profile.roleBackground,
                      style: TextStyle(
                        fontSize: 11.5 + fontDelta,
                        color: _mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            profile.whyStarted,
            style: TextStyle(
              fontSize: 12.5 + fontDelta,
              height: 1.5,
              color: _bodyColor,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Yeroo fi baasii: ${profile.constraintsAndChallenges}',
            style: TextStyle(
              fontSize: 12 + fontDelta,
              height: 1.4,
              color: _mutedColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Yeroo hojii: ${profile.effortAndTimeCommitment}',
            style: TextStyle(
              fontSize: 12 + fontDelta,
              height: 1.4,
              color: _mutedColor,
            ),
          ),
        ],
      ),
    );
  }

  // 3. PROBLEMS & SOLUTIONS
  Widget _buildProblemsAndSolutionsSection(
    ProjectCreatorProfileModel profile,
    AppLocalizations loc,
    double fontDelta,
  ) {
    return _buildSectionCard(
      title: 'Rakkoo fi furmaata',
      icon: Icons.lightbulb_outline_rounded,
      fontDelta: fontDelta,
      child: Column(
        children: [
          _buildInfoRow(
            Icons.report_problem_rounded,
            const Color(0xFFEF4444),
            'Rakkoo jiru',
            profile.problemStatement,
            fontDelta,
          ),
          Divider(height: 20, color: _cardBorder),
          _buildInfoRow(
            Icons.check_circle_rounded,
            _primaryAccent,
            'Furmaata',
            profile.solutionStatement,
            fontDelta,
          ),
        ],
      ),
    );
  }

  // 4. GOALS & VISION
  Widget _buildGoalsAndVisionSection(
    ProjectCreatorProfileModel profile,
    AppLocalizations loc,
    double fontDelta,
  ) {
    return _buildSectionCard(
      title: 'Karoora fuulduraa',
      icon: Icons.flag_rounded,
      fontDelta: fontDelta,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            profile.futureVision,
            style: TextStyle(
              fontSize: 12.5 + fontDelta,
              height: 1.5,
              color: _bodyColor,
            ),
          ),
          const SizedBox(height: 12),
          _buildBulletPoint(
            'Darsiilee fi kitaabota haaraa intarneetii malee fayyadamuuf qopheessuu',
            fontDelta,
          ),
          _buildBulletPoint('Qormaata barattootaa fooyyessuu', fontDelta),
          _buildBulletPoint(
            'Barnoota kana bilbilaan fi kompiitaraan salphaatti argamsiisuu',
            fontDelta,
          ),
        ],
      ),
    );
  }

  // 5. SUPPORTERS' ROLE
  Widget _buildSupportersRoleSection(AppLocalizations loc, double fontDelta) {
    return _buildSectionCard(
      title: 'Akkaataa deeggarsaa',
      icon: Icons.handshake_rounded,
      fontDelta: fontDelta,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Namoonni fedhii qaban appii kana fooyyessuuf gargaarsa kennuu danda\'u.',
            style: TextStyle(
              fontSize: 12.5 + fontDelta,
              height: 1.5,
              color: _bodyColor,
            ),
          ),
          const SizedBox(height: 10),
          _buildBulletPoint(
            'Gumaacha maallaqaa bifa fedhiin kennamuun',
            fontDelta,
          ),
          _buildBulletPoint('Bilbila ykn kompiitara gumaachuun', fontDelta),
          _buildBulletPoint('Yeroo fi ogummaa gumaachuun', fontDelta),
          _buildBulletPoint('Tajaajila intarneetii gumaachuun', fontDelta),
        ],
      ),
    );
  }

  // 6. RELIGIOUS MESSAGE
  Widget _buildReligiousSection(AppLocalizations loc, double fontDelta) {
    return _buildSectionCard(
      title: 'Yaadannoo amantii',
      icon: Icons.menu_book_rounded,
      fontDelta: fontDelta,
      child: Text(
        loc.translate('supportHadithQuote'),
        textAlign: TextAlign.start,
        style: TextStyle(
          fontSize: 13 + fontDelta,
          fontStyle: FontStyle.italic,
          height: 1.5,
          color: _bodyColor,
        ),
      ),
    );
  }

  // 7. PROJECT DEVELOPMENT JOURNEY (Weight-Based Progress)
  Widget _buildJourneySection(
    ProjectSupportProvider prov,
    AppLocalizations loc,
    double fontDelta,
  ) {
    return _buildSectionCard(
      title: 'Adeemsa hojii',
      icon: Icons.timeline_rounded,
      fontDelta: fontDelta,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Waliigala Milkaa\'inaa:',
                style: TextStyle(
                  fontSize: 13 + fontDelta,
                  fontWeight: FontWeight.bold,
                  color: _headingColor,
                ),
              ),
              Text(
                '${(prov.calculatedProgress * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 14 + fontDelta,
                  fontWeight: FontWeight.bold,
                  color: _primaryAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: prov.calculatedProgress,
              minHeight: 8,
              backgroundColor: _isDark
                  ? const Color(0xFF334155)
                  : const Color(0xFFE2E8F0),
              valueColor: AlwaysStoppedAnimation(_primaryAccent),
            ),
          ),
          const SizedBox(height: 14),

          ...prov.stages.map((stage) {
            final stageColor = stage.status == StageStatus.completed
                ? (_isDark ? const Color(0xFF4ADE80) : AppColors.emeraldGreen)
                : (stage.status == StageStatus.inProgress
                      ? (_isDark
                            ? const Color(0xFF60A5FA)
                            : const Color(0xFF2563EB))
                      : _mutedColor);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    child: Icon(
                      stage.status == StageStatus.completed
                          ? Icons.check_circle_rounded
                          : (stage.status == StageStatus.inProgress
                                ? Icons.hourglass_top_rounded
                                : Icons.radio_button_unchecked_rounded),
                      size: 18,
                      color: stageColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                stage.name,
                                style: TextStyle(
                                  fontSize: 13 + fontDelta,
                                  fontWeight: FontWeight.bold,
                                  color: _headingColor,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: stageColor.withValues(
                                  alpha: _isDark ? 0.25 : 0.1,
                                ),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: stageColor.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Text(
                                '${stage.weightPercentage.toInt()}%',
                                style: TextStyle(
                                  fontSize: 10 + fontDelta,
                                  fontWeight: FontWeight.bold,
                                  color: stageColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          stage.description,
                          style: TextStyle(
                            fontSize: 11.5 + fontDelta,
                            color: _bodyColor,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // 8. SUPPORT TYPES (FINANCIAL & NON-CASH)
  Widget _buildSupportTypesSection(
    ProjectSupportProvider prov,
    AppLocalizations loc,
    double fontDelta,
  ) {
    return _buildSectionCard(
      title: 'Karaa deeggarsaa',
      icon: Icons.category_rounded,
      fontDelta: fontDelta,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A. Financial Support
          Text(
            'A. Gumaacha maallaqaa',
            style: TextStyle(
              fontSize: 13.5 + fontDelta,
              fontWeight: FontWeight.bold,
              color: _primaryAccent,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Hammamtaa barbaaddan kamiyyuu fedhiin gumaachuu dandeessu. Gatii daanga\'e hin qabu.',
            style: TextStyle(fontSize: 12 + fontDelta, color: _bodyColor),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amountInputController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    color: _headingColor,
                    fontSize: 14 + fontDelta,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Hammam gumaachuu barbaaddu? (ETB)',
                    hintStyle: TextStyle(
                      color: _mutedColor,
                      fontSize: 12.5 + fontDelta,
                    ),
                    filled: true,
                    fillColor: _itemBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: _cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: _cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: _primaryAccent, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  onChanged: (val) {
                    prov.setVoluntaryAmount(double.tryParse(val));
                  },
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isDark
                      ? const Color(0xFF087A45)
                      : AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
                onPressed: _scrollToPayment,
                child: Text(
                  'Kaffali',
                  style: TextStyle(
                    fontSize: 12 + fontDelta,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // B. Non-Cash Support
          Text(
            'B. Deeggarsa meeshaa ykn tajaajilaa',
            style: TextStyle(
              fontSize: 13.5 + fontDelta,
              fontWeight: FontWeight.bold,
              color: _primaryAccent,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Meeshaa ykn tajaajila armaan gadii gumaachuu dandeessu:',
            style: TextStyle(fontSize: 12 + fontDelta, color: _bodyColor),
          ),
          const SizedBox(height: 10),
          _buildBulletPoint('Bilbila ykn kompiitara', fontDelta),
          _buildBulletPoint('Tajaajila intarneetii', fontDelta),
          _buildBulletPoint(
            'Kitaabota dabalataa fi meeshaalee qorannoo barnootaa',
            fontDelta,
          ),
          _buildBulletPoint('Yaada appii kana fooyyessuuf', fontDelta),
          const SizedBox(height: 12),

          // Freelance Request CTA
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: _primaryAccent, width: 1.2),
              foregroundColor: _primaryAccent,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.request_quote_rounded, size: 18),
            label: Text(
              'Pirojektii Gaafadhu (Request Freelance Work)',
              style: TextStyle(
                fontSize: 12 + fontDelta,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () => ProjectRequestDialog.show(context),
          ),
        ],
      ),
    );
  }

  // 9. PAYMENT METHODS
  Widget _buildPaymentMethodsSection(
    ProjectSupportProvider prov,
    AppLocalizations loc,
    double fontDelta,
  ) {
    return _buildSectionCard(
      key: _paymentSectionKey,
      title: 'Karaalee Kaffaltii fi Qajeelfama (Payment Methods)',
      icon: Icons.account_balance_wallet_rounded,
      fontDelta: fontDelta,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CRITICAL DISCLOSURE NOTICE (Account separation)
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _isDark
                  ? const Color(0xFF451A03)
                  : const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF59E0B)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.shield_rounded,
                  color: _isDark
                      ? const Color(0xFFFBBF24)
                      : const Color(0xFFD97706),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Herreegni baankii kun kan qopheessaa pirojektii dhuunfaati. Herreega dhaabbata MAADDAA HARAASHII waliin wal hin makinaa.',
                    style: TextStyle(
                      fontSize: 11 + fontDelta,
                      color: _isDark
                          ? const Color(0xFFFDE68A)
                          : const Color(0xFF92400E),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          ...prov.paymentMethods.where((method) => method.isConfigured).map((
            method,
          ) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _itemBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _cardBorder),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.account_balance_rounded,
                      color: _primaryAccent,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          method.providerName,
                          style: TextStyle(
                            fontSize: 13 + fontDelta,
                            fontWeight: FontWeight.bold,
                            color: _headingColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        if (method.accountNumberOrId != null)
                          SelectableText(
                            method.accountNumberOrId!,
                            style: TextStyle(
                              fontSize: 13 + fontDelta,
                              fontWeight: FontWeight.bold,
                              color: _goldAccentColor,
                              letterSpacing: 0.5,
                            ),
                          ),
                        if (method.accountHolderName != null)
                          Text(
                            method.accountHolderName!,
                            style: TextStyle(
                              fontSize: 11 + fontDelta,
                              color: _mutedColor,
                            ),
                          ),
                        Text(
                          method.instructions,
                          style: TextStyle(
                            fontSize: 11 + fontDelta,
                            color: _bodyColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.copy_rounded,
                      color: _primaryAccent,
                      size: 20,
                    ),
                    tooltip: 'Waraabi',
                    onPressed:
                        method.accountNumberOrId == null ||
                            method.accountNumberOrId!.isEmpty
                        ? null
                        : () async {
                            final accountNumber = method.accountNumberOrId!;
                            final copied = await prov.copyPaymentInfo(
                              accountNumber,
                            );
                            if (!mounted || !copied) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Lakkoofsi herregaa waraabameera: $accountNumber',
                                ),
                                duration: const Duration(seconds: 2),
                                backgroundColor: const Color(0xFF0F5132),
                              ),
                            );
                          },
                  ),
                ],
              ),
            );
          }),
          if (prov.paymentMethods.every((method) => !method.isConfigured))
            Text(
              'Herreegni kaffaltii ammayyuu hin qindaa\'in.',
              style: TextStyle(fontSize: 12 + fontDelta, color: _bodyColor),
            ),
        ],
      ),
    );
  }

  // 10. MEDIA & SCREENSHOTS GALLERY
  Widget _buildMediaGallerySection(
    ProjectSupportProvider prov,
    AppLocalizations loc,
    double fontDelta,
  ) {
    return _buildSectionCard(
      title: 'Suuraalee hojii',
      icon: Icons.photo_library_rounded,
      fontDelta: fontDelta,
      child: Column(
        children: [
          if (prov.portfolioProjects.any(
            (project) => project.mediaUrls.isNotEmpty,
          ))
            SizedBox(
              height: 190,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: prov.portfolioProjects
                    .where((project) => project.mediaUrls.isNotEmpty)
                    .length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (ctx, index) {
                  final project = prov.portfolioProjects
                      .where((item) => item.mediaUrls.isNotEmpty)
                      .elementAt(index);
                  return Container(
                    width: 170,
                    decoration: BoxDecoration(
                      color: _itemBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: _isDark
                                  ? const Color(0xFF1E293B)
                                  : const Color(0xFFE2E8F0),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(11),
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.laptop_chromebook_rounded,
                                size: 42,
                                color: _primaryAccent,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                project.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11 + fontDelta,
                                  fontWeight: FontWeight.bold,
                                  color: _headingColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          if (prov.portfolioProjects.every(
            (project) => project.mediaUrls.isEmpty,
          ))
            Text(
              'Suuraaleen pirojektichaa yeroo ammaa hin jirani.',
              style: TextStyle(fontSize: 12 + fontDelta, color: _bodyColor),
            ),
        ],
      ),
    );
  }

  // 11. FREELANCE & DEV SERVICES
  Widget _buildFreelanceServicesSection(
    ProjectSupportProvider prov,
    AppLocalizations loc,
    double fontDelta,
  ) {
    return _buildSectionCard(
      title: 'Tajaajila Misooma Sooftiweerii (Software Services)',
      icon: Icons.miscellaneous_services_rounded,
      fontDelta: fontDelta,
      child: Column(
        children: prov.softwareServices.map((s) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _itemBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _cardBorder),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _isDark
                        ? const Color(0xFF133E2B)
                        : AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    color: _primaryAccent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.title,
                        style: TextStyle(
                          fontSize: 12.5 + fontDelta,
                          fontWeight: FontWeight.bold,
                          color: _headingColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.description,
                        style: TextStyle(
                          fontSize: 11.5 + fontDelta,
                          color: _bodyColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // 12. PORTFOLIO SHOWCASE
  Widget _buildPortfolioSection(
    ProjectSupportProvider prov,
    AppLocalizations loc,
    double fontDelta,
  ) {
    return _buildSectionCard(
      title: 'Pirojektoota Hojjetaman (Portfolio)',
      icon: Icons.work_outline_rounded,
      fontDelta: fontDelta,
      child: Column(
        children: prov.portfolioProjects.map((p) {
          return Card(
            color: _cardBg,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: _cardBorder),
            ),
            child: ListTile(
              title: Text(
                p.name,
                style: TextStyle(
                  fontSize: 13 + fontDelta,
                  fontWeight: FontWeight.bold,
                  color: _headingColor,
                ),
              ),
              subtitle: Text(
                p.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5 + fontDelta,
                  color: _mutedColor,
                ),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: _mutedColor,
              ),
              onTap: () => PortfolioDetailsDialog.show(context, p),
            ),
          );
        }).toList(),
      ),
    );
  }

  // 13. CLIENT REVIEWS
  Widget _buildClientReviewsSection(
    ProjectSupportProvider prov,
    AppLocalizations loc,
    double fontDelta,
  ) {
    return _buildSectionCard(
      title: 'Yaada Maamiltootaa (Client Reviews)',
      icon: Icons.star_rate_rounded,
      fontDelta: fontDelta,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (prov.approvedReviews.isEmpty)
            Text(
              'Yaanni maamilaa ammayyuu hin mirkanoofne.',
              style: TextStyle(fontSize: 12 + fontDelta, color: _mutedColor),
            )
          else
            ...prov.approvedReviews.map((rev) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _itemBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          rev.clientName,
                          style: TextStyle(
                            fontSize: 12.5 + fontDelta,
                            fontWeight: FontWeight.bold,
                            color: _headingColor,
                          ),
                        ),
                        Row(
                          children: List.generate(
                            rev.rating,
                            (_) => const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: AppColors.goldAccent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rev.writtenFeedback,
                      style: TextStyle(
                        fontSize: 11.5 + fontDelta,
                        height: 1.35,
                        color: _bodyColor,
                      ),
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 8),

          // Submit review button for completed clients
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: _primaryAccent),
              foregroundColor: _primaryAccent,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.rate_review_rounded, size: 16),
            label: Text(
              'Yaada Kenni (Review Your Project)',
              style: TextStyle(
                fontSize: 11.5 + fontDelta,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () => ClientReviewDialog.show(context),
          ),
        ],
      ),
    );
  }

  // 14. FAQ
  Widget _buildFaqSection(
    ProjectSupportProvider prov,
    AppLocalizations loc,
    double fontDelta,
  ) {
    return _buildSectionCard(
      title: 'Gaaffii fi Deebii (FAQ)',
      icon: Icons.quiz_rounded,
      fontDelta: fontDelta,
      child: Column(
        children: prov.faqs.map((faq) {
          return ExpansionTile(
            textColor: _primaryAccent,
            collapsedTextColor: _headingColor,
            iconColor: _primaryAccent,
            collapsedIconColor: _mutedColor,
            title: Text(
              faq.question,
              style: TextStyle(
                fontSize: 12.5 + fontDelta,
                fontWeight: FontWeight.bold,
              ),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
                child: Text(
                  faq.answer,
                  style: TextStyle(
                    fontSize: 12 + fontDelta,
                    height: 1.4,
                    color: _bodyColor,
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // 15. CONTACT
  Widget _buildContactSection(
    ProjectCreatorProfileModel profile,
    AppLocalizations loc,
    double fontDelta,
  ) {
    return _buildSectionCard(
      title: 'Quunnamtii fi Deeggarsa (Contact)',
      icon: Icons.contact_mail_rounded,
      fontDelta: fontDelta,
      child: Column(
        children: [
          _buildContactTile(
            Icons.telegram_rounded,
            'Telegram Dhuunfaa',
            profile.contactTelegram,
            fontDelta,
          ),
          _buildContactTile(
            Icons.chat_rounded,
            'WhatsApp',
            profile.contactWhatsApp,
            fontDelta,
          ),
          _buildContactTile(
            Icons.email_rounded,
            'Email Teeknikaa',
            profile.contactEmail,
            fontDelta,
          ),
          _buildContactTile(
            Icons.phone_rounded,
            'Bilbila',
            profile.contactPhone,
            fontDelta,
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile(
    IconData icon,
    String title,
    String value,
    double fontDelta,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _itemBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: _primaryAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11 + fontDelta,
                    color: _mutedColor,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12.5 + fontDelta,
                    fontWeight: FontWeight.bold,
                    color: _headingColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 16. CLIENT PORTAL & ADMIN SHORTCUTS
  Widget _buildPortalsAndAdminRow(
    BuildContext context,
    AppLocalizations loc,
    double fontDelta,
  ) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: _primaryAccent, width: 1.2),
              foregroundColor: _primaryAccent,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.dashboard_customize_rounded, size: 18),
            label: Text(
              'Client Portal',
              style: TextStyle(
                fontSize: 12 + fontDelta,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ClientPortalAccessScreen(),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: _goldAccentColor, width: 1.2),
              foregroundColor: _goldAccentColor,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.admin_panel_settings_rounded, size: 18),
            label: Text(
              'Admin Fuulaa',
              style: TextStyle(
                fontSize: 12 + fontDelta,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const PersonalProjectSupportAdminScreen(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // 17. THANK YOU CARD
  Widget _buildThankYouSection(AppLocalizations loc, double fontDelta) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _isDark ? const Color(0xFF133E2B) : const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isDark ? const Color(0xFF10B981) : AppColors.primary,
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.favorite_rounded,
            color: _isDark ? const Color(0xFF4ADE80) : AppColors.primary,
            size: 28,
          ),
          const SizedBox(height: 8),
          Text(
            'Galatoomaa! (Jazakallahu Khairan)',
            style: TextStyle(
              fontSize: 14 + fontDelta,
              fontWeight: FontWeight.bold,
              color: _isDark ? Colors.white : AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Deeggarsa, du\'aa\'ii, fi gumaacha keessaniin pirojektiin kun daran qulqullinaan akka itti fufuuf carraaqqii goona.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12 + fontDelta,
              color: _isDark ? const Color(0xFFDDF5E6) : _bodyColor,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // Helper Card Builder
  Widget _buildSectionCard({
    Key? key,
    required String title,
    required IconData icon,
    required Widget child,
    required double fontDelta,
  }) {
    return Card(
      key: key,
      color: _cardBg,
      elevation: _isDark ? 2 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: _cardBorder, width: 1.1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(title, icon, fontDelta),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, double fontDelta) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _isDark
                  ? const Color(0xFF10B981)
                  : AppColors.primary.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Icon(icon, color: _primaryAccent, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14 + fontDelta,
              fontWeight: FontWeight.bold,
              color: _headingColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    Color color,
    String title,
    String body,
    double fontDelta,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.5 + fontDelta,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: TextStyle(
                  fontSize: 12 + fontDelta,
                  height: 1.4,
                  color: _bodyColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBulletPoint(String text, double fontDelta) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_rounded, color: _primaryAccent, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12 + fontDelta,
                height: 1.35,
                color: _bodyColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
