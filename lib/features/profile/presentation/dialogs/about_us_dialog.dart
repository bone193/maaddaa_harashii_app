import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';

class AboutUsDialog extends StatelessWidget {
  const AboutUsDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AboutUsDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: mediaQuery.size.height * 0.85),
        decoration: BoxDecoration(
          color: AppColors.cardBg(context),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag bar
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          Icons.info_outline_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        AppLocalizations.of(context).translate('aboutInstitution'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Emblem / Header
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF064E3B), Color(0xFF087A45)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.accentGold, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.mosque_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'MAADDAA HARAASHII',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const Text(
                      'SHEEKH ADAM TUULA',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.accentGold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Seensa fi Seenaa
              _buildSection(
                title: 'Hundeeffama fi Kaayyoo',
                content:
                    'Dhaabbanni Barnoota Islaamaa Maaddaa Haraashii Sheekh Adam Tuula, dhaloota beekumsa amantii Islaamaa qulqulluu fi ammayyaa ta\'een ijaaruuf kan hundeeffamedha. Barnoota Qur\'aanaa, Aqiidaa, Fiqhii, fi Siiraa Nabiyyii (SAW) haala salphaan barattoota hunda biraan ga\'a.',
              ),
              const SizedBox(height: 14),

              // Barsisaa fi Gorsaa
              _buildSection(
                title: 'Barsiisummaa fi Gorsaa',
                content:
                    'Dhaabbata kana kan geggeessaa fi barsiisaa jiran Sheekh Dawid Mohammed Shune dha. Darsiileen dhiyaatan hundi kitaabota beekamoo fi amansiisoo irratti hundaa\'uun Afaan Oromoo fi Arabaan qophaa\'u.',
              ),
              const SizedBox(height: 14),

              // Mul'ata fi Ergama
              _buildSection(
                title: 'Mul\'ata Keenya',
                content:
                    'Ummata keenya hundaaf barnoota amantii Islaamaa qulqulluu teeknooloojii ammayyaatti fayyadamuun bakka jiranitti dhiyeessuu fi hawaasa bu\'uura amantiitti amananii fi qajeeltoo Islaamaatiin jiraatan horachuu dha.',
              ),
              SizedBox(height: 20),

              // App Version and Legal
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceBg(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      'MAADDAA HARAASHII MOBILE APP',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Vershinii: 1.0.4 (2026 Production Release)\nMirgi Qopheessaa Seeraan Kan Eegameera © 2026',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary(context),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Builder(
      builder: (context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceBg(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.accent(context),
              ),
            ),
            SizedBox(height: 6),
            Text(
              content,
              style: TextStyle(
                fontSize: 12,
                height: 1.6,
                color: AppColors.textPrimary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
