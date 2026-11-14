import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/widgets/islamic_app_emblem.dart';
import 'welcome_gateway_screen.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  static const List<Map<String, dynamic>> _languages = [
    {
      'code': 'om',
      'name': 'Afaan Oromoo',
      'sub': 'Oromiffa',
      'flag': '🟢',
      'isCustomOrb': true,
    },
    {
      'code': 'en',
      'name': 'English',
      'sub': 'International',
      'flag': '🇬🇧',
      'isCustomOrb': false,
    },
    {
      'code': 'ar',
      'name': 'Afaan Araba (العربية)',
      'sub': 'اللغة العربية الفصحى',
      'flag': '🇸🇦',
      'isCustomOrb': false,
    },
    {
      'code': 'am',
      'name': 'Afaan Amhaaraa (አማርኛ)',
      'sub': 'የአማርኛ ቋንቋ',
      'flag': '🇪🇹',
      'isCustomOrb': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final langProv = context.watch<LanguageProvider>();
    final loc = AppLocalizations.of(context);
    final selectedCode = langProv.currentLocale.languageCode;

    return Directionality(
      textDirection: langProv.textDirection,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF9F5),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // Islamic App Emblem matching specifications
                const Center(
                  child: IslamicAppEmblem(size: 78, borderWidth: 2.5),
                ),
                const SizedBox(height: 18),

                // Translated Header
                Text(
                  loc.translate('chooseLanguage'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D3823),
                  ),
                ),
                const SizedBox(height: 6),

                // Translated Subtitle
                Text(
                  loc.translate('chooseLanguageSubtitle'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 32),

                // 4 Language Options Cards
                Expanded(
                  child: ListView.separated(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _languages.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final item = _languages[index];
                      final isSelected = selectedCode == item['code'];

                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          langProv.changeLanguage(item['code'] as String);
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const WelcomeGatewayScreen(),
                            ),
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF0D3823)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFFC5A059)
                                  : const Color(0xFFE2E8F0),
                              width: isSelected ? 1.8 : 1.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              if (item['isCustomOrb'] == true) ...[
                                // Custom luminous green orb for Afaan Oromoo
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        Color(0xFF55FF99),
                                        Color(0xFF10B981),
                                        Color(0xFF047857),
                                      ],
                                    ),
                                  ),
                                ),
                              ] else ...[
                                Text(
                                  item['flag'] as String,
                                  style: const TextStyle(fontSize: 22),
                                ),
                              ],
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  item['name'] as String,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFC5A059),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: Color(0xFF0D3823),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Bottom "Itti Fufi" (Continue) Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D3823),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                      elevation: 1,
                    ),
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => const WelcomeGatewayScreen(),
                        ),
                      );
                    },
                    child: Text(
                      loc.translate('continueBtn'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
