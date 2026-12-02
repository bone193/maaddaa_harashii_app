import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/widgets/islamic_app_emblem.dart';
import '../../intro_video/presentation/intro_video_placeholder_card.dart';
import '../../intro_video/services/intro_video_preference_store.dart';
import '../../home/presentation/main_navigation_screen.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'student_register_screen.dart';

class WelcomeGatewayScreen extends StatefulWidget {
  const WelcomeGatewayScreen({super.key});

  @override
  State<WelcomeGatewayScreen> createState() => _WelcomeGatewayScreenState();
}

class _WelcomeGatewayScreenState extends State<WelcomeGatewayScreen> {
  bool _showIntroVideo = true;

  @override
  void initState() {
    super.initState();
    _loadIntroVideoPreference();
  }

  Future<void> _loadIntroVideoPreference() async {
    try {
      final enabled = await IntroVideoPreferenceStore.isEnabled();
      if (mounted) setState(() => _showIntroVideo = enabled);
    } catch (error) {
      debugPrint('Could not load intro video preference: $error');
    }
  }

  Future<void> _setIntroVideoEnabled(bool enabled) async {
    final previousValue = _showIntroVideo;
    setState(() => _showIntroVideo = enabled);

    try {
      await IntroVideoPreferenceStore.setEnabled(enabled);
    } catch (error) {
      debugPrint('Could not save intro video preference: $error');
      if (!mounted) return;
      setState(() => _showIntroVideo = previousValue);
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

  @override
  Widget build(BuildContext context) {
    final langProv = context.watch<LanguageProvider>();
    final loc = AppLocalizations.of(context);
    final currentCode = langProv.currentLocale.languageCode;

    final langOptions = [
      {'code': 'om', 'label': 'Oromoo'},
      {'code': 'am', 'label': 'አማርኛ'},
      {'code': 'ar', 'label': 'العربية'},
      {'code': 'en', 'label': 'English'},
    ];

    return Directionality(
      textDirection: langProv.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg(context),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              children: [
                _buildLanguageSelector(langProv, langOptions, currentCode),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 14, bottom: 12),
                    child: Column(
                      children: [
                        IntroVideoPlaceholderCard(hidden: !_showIntroVideo),
                        CheckboxListTile(
                          value: !_showIntroVideo,
                          onChanged: (dontShow) {
                            if (dontShow != null) {
                              _setIntroVideoEnabled(!dontShow);
                            }
                          },
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: AppColors.primary,
                          title: Text(
                            loc.translate('introVideoDontShowAgain'),
                            style: TextStyle(
                              color: AppColors.textPrimary(context),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const IslamicAppEmblem(size: 72, borderWidth: 2.5),
                        const SizedBox(height: 12),
                        Text(
                          '${loc.translate('appName')}\n${loc.translate('appSubTitle')}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0D3823),
                            height: 1.3,
                            letterSpacing: 0.2,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          loc.translate('tagline'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          loc.translate('teacherName'),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D3823),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 1,
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const StudentRegisterScreen(),
                        ),
                      );
                    },
                    child: Text(
                      loc.translate('startNewRegistration'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF0D3823),
                      side: const BorderSide(
                        color: Color(0xFF0D3823),
                        width: 1.4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: Text(
                      loc.translate('login'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFC5A059),
                      foregroundColor: const Color(0xFF0D3823),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      context.read<AuthProvider>().continueAsVisitor();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => const MainNavigationScreen(
                            guestOnly: true,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.explore_outlined),
                    label: Text(
                      loc.translate('guestAccess'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(
    LanguageProvider languageProvider,
    List<Map<String, String>> languageOptions,
    String currentCode,
  ) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Row(
        children: languageOptions.map((option) {
          final isSelected = currentCode == option['code'];
          return Expanded(
            child: GestureDetector(
              onTap: () => languageProvider.changeLanguage(option['code']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF0D3823)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  option['label']!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
