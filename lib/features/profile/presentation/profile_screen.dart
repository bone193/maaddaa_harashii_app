import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/preset_avatars.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/models/student_profile_model.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/auth_required_dialog.dart';
import '../../auth/presentation/login_screen.dart';
import '../../auth/providers/auth_provider.dart';
import '../../courses/providers/courses_provider.dart';
import '../../exams/providers/exam_provider.dart';
import '../../intro_video/services/intro_video_preference_store.dart';
import '../../project_support/presentation/project_support_screen.dart';
import '../../subscriptions/presentation/student_payment_history_screen.dart';
import '../../subscriptions/presentation/student_subscription_screen.dart';
import '../providers/profile_provider.dart';
import 'dialogs/about_us_dialog.dart';
import 'dialogs/change_password_dialog.dart';
import 'dialogs/edit_profile_dialog.dart';
import 'dialogs/help_support_dialog.dart';
import 'dialogs/location_change_request_dialog.dart';
import 'dialogs/notification_preferences_dialog.dart';
import 'widgets/change_requests_history_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _introVideoEnabled = true;
  int _profileTab = 0; // 0 = Overview, 1 = Settings

  @override
  void initState() {
    super.initState();
    _loadIntroVideoPreference();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProv = context.read<AuthProvider>();
      if (authProv.isVisitor &&
          !(SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady)) {
        return;
      }
      final studentId = authProv.currentUser?.id;
      if (studentId == null && !SupabaseConfig.demoDataEnabled) return;
      context.read<ProfileProvider>().loadProfile(
        studentId ?? 'demo-student-id',
        authProv.currentProfile,
      );
    });
  }

  Future<void> _loadIntroVideoPreference() async {
    try {
      final enabled = await IntroVideoPreferenceStore.isEnabled();
      if (mounted) setState(() => _introVideoEnabled = enabled);
    } catch (error) {
      debugPrint('Could not load intro video preference: $error');
    }
  }

  Future<void> _setIntroVideoEnabled(bool enabled) async {
    final previousValue = _introVideoEnabled;
    setState(() => _introVideoEnabled = enabled);

    try {
      await IntroVideoPreferenceStore.setEnabled(enabled);
    } catch (error) {
      debugPrint('Could not save intro video preference: $error');
      if (!mounted) return;
      setState(() => _introVideoEnabled = previousValue);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)
                .translate('introVideoPreferenceSaveError'),
          ),
        ),
      );
    }
  }

  void _copyStudentId(String studentId) {
    final loc = AppLocalizations.of(context);
    Clipboard.setData(ClipboardData(text: studentId));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.copy_rounded, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Text('$studentId: ${loc.translate('studentIdCopied')}'),
          ],
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showLanguageSelector(BuildContext context) {
    final langProv = context.read<LanguageProvider>();
    final loc = AppLocalizations.of(context);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.translate_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    loc.translate('selectLanguage'),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildLangTile(ctx, langProv, 'om', 'Afaan Oromoo', '🇪🇹'),
              _buildLangTile(ctx, langProv, 'am', 'አማርኛ (Amharic)', '🇪🇹'),
              _buildLangTile(ctx, langProv, 'ar', 'العربية (Arabic)', '🇸🇦'),
              _buildLangTile(ctx, langProv, 'en', 'English', '🇬🇧'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLangTile(
    BuildContext ctx,
    LanguageProvider langProv,
    String code,
    String name,
    String flag,
  ) {
    final isSelected = langProv.currentLocale.languageCode == code;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isSelected ? AppColors.emeraldBg : const Color(0xFFF8FAFC),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected
                ? AppColors.emeraldGreen
                : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: ListTile(
          leading: Text(flag, style: TextStyle(fontSize: 24)),
          title: Text(
            name,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
              color: isSelected
                  ? AppColors.emeraldGreen
                  : AppColors.textPrimary(context),
            ),
          ),
          trailing: isSelected
              ? const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.emeraldGreen,
                )
              : null,
          onTap: () {
            langProv.changeLanguage(code);
            Navigator.of(ctx).pop();
          },
        ),
      ),
    );
  }

  void _showLogoutConfirmDialog(
    BuildContext context,
    AuthProvider authProv,
    AppLocalizations loc,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(
              Icons.logout_rounded,
              color: AppColors.rubyRed,
              size: 24,
            ),
            SizedBox(width: 10),
            Text(
              loc.translate('confirmLogout'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        content: Text(
          loc.translate('confirmLogoutDesc'),
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary(context),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              loc.translate('cancelBtn'),
              style: TextStyle(color: AppColors.textSecondary(context)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.rubyRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              authProv.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: Text(
              loc.translate('logoutConfirmBtn'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final authProv = context.watch<AuthProvider>();
    if (authProv.isVisitor &&
        !(SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady)) {
      return const AuthRequiredPage();
    }
    final langProv = context.watch<LanguageProvider>();
    ThemeProvider? themeProv;
    try {
      themeProv = context.watch<ThemeProvider>();
    } catch (_) {
      themeProv = null;
    }
    final coursesProv = context.watch<CoursesProvider>();
    final profileProv = context.watch<ProfileProvider>();
    final examProv = context.watch<ExamProvider>();

    final user = authProv.currentUser;
    final liveProfile =
        profileProv.profile ??
        authProv.currentProfile ??
        StudentProfileModel(
          id: user?.id ?? '',
          fullName: user?.fullName ?? '',
          phoneNumber: user?.phoneNumber ?? '',
          studentIdNumber: user?.studentIdNumber ?? '',
          accountStatus: user == null ? 'Unknown' : 'Active',
          avatarPreset: 'avatar_student_green',
          kebeleName: '',
          villageName: '',
          academicLevelName: '',
        );

    final isSubscribed = user?.isSubscribed ?? false;

    // Real academic progress calculation
    final coursesCount = coursesProv.courses.length;
    final totalLessons = coursesProv.courses.fold<int>(
      0,
      (sum, c) => sum + c.lessons.length,
    );
    int completedLessons = 0;
    for (final c in coursesProv.courses) {
      for (final l in c.lessons) {
        if (coursesProv.isLessonCompleted(l.id)) {
          completedLessons++;
        }
      }
    }
    final remainingLessons = (totalLessons - completedLessons).clamp(
      0,
      totalLessons,
    );
    final overallProgress = totalLessons > 0
        ? (completedLessons / totalLessons)
        : 0.0;
    final overallPercent = (overallProgress * 100).toInt();

    final avatar = PresetAvatars.getById(liveProfile.avatarPreset);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. TOP STUDENT IDENTITY HEADER CARD (Section 4)
                  _buildHeaderCard(
                    context,
                    liveProfile,
                    avatar,
                    isSubscribed,
                    coursesCount,
                    overallPercent,
                  ),
                  const SizedBox(height: 14),

                  // Modern 2-Tab Segmented Switch (Overview vs Settings)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _profileTab = 0),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _profileTab == 0
                                    ? AppColors.accent(context).withOpacity(0.16)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person_outline_rounded,
                                    size: 17,
                                    color: _profileTab == 0
                                        ? AppColors.accent(context)
                                        : AppColors.textSecondary(context),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      loc.translate('studentProfileTitle'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: _profileTab == 0
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: _profileTab == 0
                                            ? AppColors.accent(context)
                                            : AppColors.textSecondary(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _profileTab = 1),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _profileTab == 1
                                    ? AppColors.accent(context).withOpacity(0.16)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.tune_rounded,
                                    size: 17,
                                    color: _profileTab == 1
                                        ? AppColors.accent(context)
                                        : AppColors.textSecondary(context),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      loc.translate('accountSettings'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: _profileTab == 1
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: _profileTab == 1
                                            ? AppColors.accent(context)
                                            : AppColors.textSecondary(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_profileTab == 0) ...[
                    // 2. PERSONAL INFORMATION CARD (Section 7)
                    _buildPersonalInfoCard(context, liveProfile),
                    const SizedBox(height: 16),

                    // 3. ACADEMIC INFORMATION CARD (Section 9)
                    _buildAcademicInfoCard(
                      context,
                      liveProfile,
                      coursesCount,
                      completedLessons,
                      remainingLessons,
                      overallProgress,
                      overallPercent,
                      examProv,
                      coursesProv,
                      profileProv,
                      authProv,
                    ),
                    const SizedBox(height: 16),

                    // 4. SUBSCRIPTION AND PAYMENT CARD (Section 10)
                    _buildSubscriptionCard(context, user, isSubscribed),
                    const SizedBox(height: 16),

                    // 5. CHANGE REQUESTS HISTORY CARD (Section 8)
                    ChangeRequestsHistoryCard(
                      requests: profileProv.changeRequests,
                      onRequestNew: () =>
                          LocationChangeRequestDialog.show(context, liveProfile),
                    ),
                  ] else ...[
                    // 6. ACCOUNT SETTINGS & PREFERENCES GROUP (Section 11)
                    _buildGroupHeader(loc.translate('accountSettings')),
              Material(
                color: AppColors.cardBg(context),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: AppColors.border(context)),
                ),
                child: Column(
                  children: [
                    // Edit Profile (Photo / Avatars)
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.face_retouching_natural_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        loc.translate('presetAvatars'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                      subtitle: Text(
                        loc.translate('studentProfileTitle'),
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                      trailing: Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_back_ios_rounded
                            : Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: const Color(0xFF94A3B8),
                      ),
                      onTap: () => EditProfileDialog.show(context, liveProfile),
                    ),
                    const Divider(height: 1, indent: 56, endIndent: 16),

                    // Change Password
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.amberBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.lock_reset_rounded,
                          color: AppColors.amberGold,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        loc.translate('changePassword'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                      subtitle: Text(
                        loc.translate('securityHeader'),
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                      trailing: Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_back_ios_rounded
                            : Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: const Color(0xFF94A3B8),
                      ),
                      onTap: () => ChangePasswordDialog.show(context),
                    ),
                    const Divider(height: 1, indent: 56, endIndent: 16),

                    // Dark Mode Toggle (Entire App)
                    SwitchListTile.adaptive(
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: (themeProv?.isDarkMode ?? AppColors.isDark(context))
                              ? AppColors.cyberCyan.withOpacity(0.15)
                              : AppColors.amethystBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          (themeProv?.isDarkMode ?? AppColors.isDark(context))
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: (themeProv?.isDarkMode ?? AppColors.isDark(context))
                              ? AppColors.cyberCyan
                              : AppColors.amethystPurple,
                          size: 20,
                        ),
                      ),
                      value: themeProv?.isDarkMode ?? AppColors.isDark(context),
                      activeThumbColor: AppColors.cyberCyan,
                      onChanged: themeProv == null
                          ? null
                          : (val) => themeProv?.setDarkMode(val),
                      title: Text(
                        'Dark Mode',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                      subtitle: Text(
                        (themeProv?.isDarkMode ?? AppColors.isDark(context))
                            ? '2030 Obsidian Dark Theme'
                            : 'Classic Light Theme',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                    ),
                    const Divider(height: 1, indent: 56, endIndent: 16),

                    // Language Selector
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.sapphireBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.translate_rounded,
                          color: AppColors.sapphireBlue,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        loc.translate('appLanguage'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                      subtitle: Text(
                        langProv.getLanguageName(
                          langProv.currentLocale.languageCode,
                        ),
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_back_ios_rounded
                            : Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: const Color(0xFF94A3B8),
                      ),
                      onTap: () => _showLanguageSelector(context),
                    ),
                    const Divider(height: 1, indent: 56, endIndent: 16),

                    // Notification Settings
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.notifications_active_rounded,
                          color: AppColors.emeraldGreen,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        loc.translate('notificationPreferences'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                      subtitle: Text(
                        loc.translate('notificationsTitle'),
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                      trailing: Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_back_ios_rounded
                            : Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: const Color(0xFF94A3B8),
                      ),
                      onTap: () => NotificationPreferencesDialog.show(context),
                    ),
                    const Divider(height: 1, indent: 56, endIndent: 16),
                    SwitchListTile.adaptive(
                      secondary: Icon(
                        Icons.play_circle_outline_rounded,
                        color: AppColors.primary,
                      ),
                      value: _introVideoEnabled,
                      activeThumbColor: AppColors.primary,
                      onChanged: _setIntroVideoEnabled,
                      title: Text(
                        loc.translate('introVideoSettings'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                      subtitle: Text(
                        loc.translate('introVideoSettingsSubtitle'),
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 18),

              // 7. INSTITUTION, HELP & ABOUT US
              _buildGroupHeader(loc.translate('helpAndSupport')),
              Material(
                color: AppColors.cardBg(context),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: AppColors.border(context)),
                ),
                child: Column(
                  children: [
                    // Help & Support
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.tealBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.headset_mic_rounded,
                          color: AppColors.tealMint,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        loc.translate('helpAndSupport'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                      subtitle: Text(
                        loc.translate('supportVoluntaryNote'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                      trailing: Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_back_ios_rounded
                            : Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: const Color(0xFF94A3B8),
                      ),
                      onTap: () => HelpSupportDialog.show(context),
                    ),
                    const Divider(height: 1, indent: 56, endIndent: 16),

                    // About Us
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        loc.translate('aboutInstitution'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                      subtitle: Text(
                        '${loc.translate('appName')} ${loc.translate('appSubTitle')}',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                      trailing: Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_back_ios_rounded
                            : Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: const Color(0xFF94A3B8),
                      ),
                      onTap: () => AboutUsDialog.show(context),
                    ),
                    const Divider(height: 1, indent: 56, endIndent: 16),

                    // Personal Project Development Support
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.laptop_chromebook_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        loc.translate('projectDevSupportTitle'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                      subtitle: Text(
                        loc.translate('projectDevSupportDesc'),
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                      trailing: Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_back_ios_rounded
                            : Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: const Color(0xFF94A3B8),
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ProjectSupportScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 8. SECURE LOGOUT BUTTON
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.rubyRed,
                    side: const BorderSide(
                      color: AppColors.rubyBorder,
                      width: 1.2,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: AppColors.rubyBg,
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: Text(
                    loc.translate('logout'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  onPressed: () =>
                      _showLogoutConfirmDialog(context, authProv, loc),
                ),
              ),
              const SizedBox(height: 20),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 1. Identity Header Card
  Widget _buildHeaderCard(
    BuildContext context,
    StudentProfileModel profile,
    PresetAvatar avatar,
    bool isSubscribed,
    int coursesCount,
    int overallPercent,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border(context), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar with Edit Button
              GestureDetector(
                onTap: () => EditProfileDialog.show(context, profile),
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: profile.profilePhotoUrl != null
                            ? Colors.grey.shade200
                            : avatar.backgroundColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accentGold,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.18),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: profile.profilePhotoUrl != null
                          ? ClipOval(
                              child: Image.network(
                                profile.profilePhotoUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(
                                  avatar.icon,
                                  size: 36,
                                  color: avatar.primaryColor,
                                ),
                              ),
                            )
                          : Icon(
                              avatar.icon,
                              size: 38,
                              color: avatar.primaryColor,
                            ),
                    ),
                    CircleAvatar(
                      radius: 11,
                      backgroundColor: AppColors.primary,
                      child: const Icon(
                        Icons.edit_rounded,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 14),

              // Student Identity Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    SizedBox(height: 4),

                    // Student ID with Copy Button
                    InkWell(
                      onTap: () => _copyStudentId(profile.studentIdNumber),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceBg(context),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'ID: ',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textSecondary(context),
                              ),
                            ),
                            Text(
                              profile.studentIdNumber,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primary,
                                letterSpacing: 0.5,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(
                              Icons.copy_rounded,
                              size: 13,
                              color: AppColors.textSecondary(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Account Status & Academic Year Badges
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: profile.isActive
                                ? const Color(0xFFDCFCE7)
                                : const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            profile.accountStatus,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: profile.isActive
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFFD97706),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.sapphireBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            profile.academicLevelName ?? 'Sadarkaa 1ffaa',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.sapphireBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 12),

          // Enrolled Courses & Progress Metrics
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Koorsiiwwan',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary(context),
                      ),
                    ),
                    Text(
                      '$coursesCount Enrolled',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
              const SizedBox(width: 14),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Guddina Barnootaa',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary(context),
                          ),
                        ),
                        Text(
                          '$overallPercent%',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: overallPercent / 100.0,
                        minHeight: 5,
                        backgroundColor: const Color(0xFFE2E8F0),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 2. Personal Information Card
  Widget _buildPersonalInfoCard(
    BuildContext context,
    StudentProfileModel profile,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.badge_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        'Odeeffannoo Dhuunfaa (Personal Info)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary(context),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () =>
                    LocationChangeRequestDialog.show(context, profile),
                icon: const Icon(Icons.edit_location_alt_rounded, size: 14),
                label: const Text(
                  'Jijjiirraa Gaafadhu',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          _buildInfoRow(
            Icons.person_outline_rounded,
            'Maqaa Guutuu:',
            profile.fullName,
          ),
          const Divider(height: 16, color: Color(0xFFF1F5F9)),
          _buildInfoRow(
            Icons.phone_android_rounded,
            'Lakk. Bilbilaa:',
            profile.phoneNumber,
          ),
          const Divider(height: 16, color: Color(0xFFF1F5F9)),
          _buildInfoRow(
            Icons.tag_rounded,
            'Student ID Number:',
            profile.studentIdNumber,
          ),
          const Divider(height: 16, color: Color(0xFFF1F5F9)),
          _buildInfoRow(
            Icons.location_on_outlined,
            'Ganda (Kebele):',
            profile.kebeleName ?? 'Ganda 01',
          ),
          const Divider(height: 16, color: Color(0xFFF1F5F9)),
          _buildInfoRow(
            Icons.home_work_outlined,
            'Mandhee (Village):',
            profile.villageName ?? 'Mandhee A',
          ),
        ],
      ),
    );
  }

  // 3. Academic Information Card
  Widget _buildAcademicInfoCard(
    BuildContext context,
    StudentProfileModel profile,
    int coursesCount,
    int completedLessons,
    int remainingLessons,
    double overallProgress,
    int overallPercent,
    ExamProvider examProv,
    CoursesProvider coursesProv,
    ProfileProvider profileProv,
    AuthProvider authProv,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.sapphireBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.school_rounded,
                  color: AppColors.sapphireBlue,
                  size: 20,
                ),
              ),
              SizedBox(width: 10),
              Text(
                'Odeeffannoo Barnootaa (Academic Record)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Statistics Grid
          Row(
            children: [
              Expanded(
                child: _buildStatTile(
                  'Koorsiiwwan',
                  '$coursesCount',
                  Icons.auto_stories_rounded,
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatTile(
                  'Xumuraman',
                  '$completedLessons',
                  Icons.check_circle_rounded,
                  const Color(0xFF16A34A),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatTile(
                  'Kan Hafan',
                  '$remainingLessons',
                  Icons.hourglass_bottom_rounded,
                  const Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatTile(
                  'Qormaata',
                  '${examProv.exams.length}',
                  Icons.assignment_turned_in_rounded,
                  AppColors.sapphireBlue,
                ),
              ),
            ],
          ),
          SizedBox(height: 14),

          // Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sadarkaa Xumuraa Waliigalaa:',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary(context),
                ),
              ),
              Text(
                '$overallPercent%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: overallProgress,
              minHeight: 7,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),
          Builder(
            builder: (ctx) {
              final levels = coursesProv.academicLevels;
              final currentIdx = levels.indexWhere(
                (l) =>
                    (profile.academicLevelId != null &&
                        l.id == profile.academicLevelId) ||
                    l.name == profile.academicLevelName,
              );
              final hasNextLevel =
                  currentIdx != -1 && currentIdx + 1 < levels.length;
              if (overallPercent < 100 || !hasNextLevel) {
                return const SizedBox.shrink();
              }
              final nextLevel = levels[currentIdx + 1];
              return Padding(
                padding: const EdgeInsets.only(top: 14),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent(ctx),
                    foregroundColor: AppColors.isDark(ctx)
                        ? const Color(0xFF060A14)
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.upgrade_rounded, size: 20),
                  label: Text(
                    'Sadarkaa Itti Aanuttii Darbi (${nextLevel.name})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: ctx,
                      builder: (dCtx) => AlertDialog(
                        title: Text(nextLevel.name),
                        content: const Text(
                          'Sadarkaa itti aanuttii yoo ceetan, barnoota sadarkaa haaraa banuuf kaffaltii haaromsaa ni barbaachisa. Itti fufuu?',
                          style: TextStyle(fontSize: 13),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dCtx).pop(false),
                            child: const Text('Lakki'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.of(dCtx).pop(true),
                            child: const Text('Eeyyee, Darbi'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed != true) return;
                    final ok = await profileProv.advanceToNextAcademicLevel(
                      nextLevelId: nextLevel.id,
                      nextLevelName: nextLevel.name,
                    );
                    if (!ok) return;
                    authProv.applyAcademicLevelPromotion(
                      nextLevelId: nextLevel.id,
                      nextLevelName: nextLevel.name,
                    );
                    await coursesProv.loadAcademicData(
                      academicLevelId: nextLevel.id,
                    );
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Baga gammaddan! Gara ${nextLevel.name} ceetanittu.',
                          ),
                        ),
                      );
                    }
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // 4. Subscription & Payment Card
  Widget _buildSubscriptionCard(
    BuildContext context,
    dynamic user,
    bool isSubscribed,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.amberBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.card_membership_rounded,
                  color: AppColors.amberGold,
                  size: 20,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kaffaltii fi Miseensummaa (Subscription)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    Text(
                      'Gatii Waggaa: 500 ETB / Waggaa',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isSubscribed
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isSubscribed ? 'Active' : 'Unpaid',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSubscribed
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),

          Text(
            isSubscribed
                ? 'Miseensummaan keessan waggaa tokkoof hojjachaa jira. Darsiilee hunda daangaa malee argachuu dandeessu.'
                : 'Darsiilee hunda guutuu argachuuf kaffaltii waggaa raawwachuun mirkaneeffadhaa.',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const StudentPaymentHistoryScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'Seenaa Kaffaltii',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const StudentSubscriptionScreen(),
                      ),
                    );
                  },
                  child: Text(
                    isSubscribed
                        ? 'Miseensummaa Ilaali'
                        : 'Kaffaltii Raawwadhu',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary(context)),
        SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary(context),
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary(context),
          ),
        ),
      ],
    );
  }

  Widget _buildStatTile(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary(context),
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildGroupHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 3.5,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary(context),
            ),
          ),
        ],
      ),
    );
  }
}
