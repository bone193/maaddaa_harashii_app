import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';

class HelpSupportDialog extends StatefulWidget {
  const HelpSupportDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const HelpSupportDialog(),
    );
  }

  @override
  State<HelpSupportDialog> createState() => _HelpSupportDialogState();
}

class _HelpSupportDialogState extends State<HelpSupportDialog> {
  final TextEditingController _msgController = TextEditingController();
  bool _isSent = false;

  final List<Map<String, String>> _faqs = [
    {
      'q': 'Kaffaltii waggaa akkamittiin raawwadha?',
      'a': 'Kaffaltii waggaa (500 ETB) baankota jiran (CBE, Awash, ykn Telebirr) irratti raawwachuun nagahee kaffaltii fuula "Kaffaltii Waggaa" irratti fe\'uu dandeessu. Bulchiinsi yeroo gabaabaa keessatti mirkaneessa.',
    },
    {
      'q': 'Ganda ykn Mandhee koo akkamitti jijjiiruu danda\'a?',
      'a': 'Fuula profaayilii keessan irratti kutaa "Odeeffannoo Dhuunfaa" jalatti "Jijjiirraa Gaafadhu" tuquun Gandaa fi Mandhee haaraa filattanii sababa wajjin dhiyeessuu dandeessu. Bulchiinsi erga ilaalee booda ni mirkaneessa.',
    },
    {
      'q': 'Darsiin tokko yeroo intarneetiin hin jirre akkamittiin banama?',
      'a': 'Darsii kamiyyuu duraan dursee mallattoo "Buusi (Download)" tuquun bilbila keessan keessatti yoo olkaawwattan, intarneetii malee yeroo barbaaddan dhaggeeffachuu fi dubbisuu dandeessu.',
    },
    {
      'q': 'Barsiisaa Sheekh Dawid Mohammed Shuneen qunnamuu danda\'aa?',
      'a': 'Eeyyee, darsii hunda jalatti qabxii "Barumsa kana irratti gaaffii qabduu?" jedhu tuquun gaaffii keessan kallattiin barsiisaaf erguu dandeessu. Deebiin isaas fuula "Gaaffii fi Deebii" irratti isin ga\'a.',
    },
  ];

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: mediaQuery.size.height * 0.85),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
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
                        child: const Icon(
                          Icons.support_agent_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        AppLocalizations.of(context).translate('helpAndSupport'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimaryLight,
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
              const SizedBox(height: 14),

              // Official Contact Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF064E3B), Color(0xFF087A45)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MAADDAA HARAASHII SHEEKH ADAM TUULA',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.accentGold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildContactRow(Icons.phone_rounded, 'Bilbila: +251 911 223 344 / +251 922 556 677'),
                    const SizedBox(height: 6),
                    _buildContactRow(Icons.email_outlined, 'Email: support@maaddaaharashii.edu'),
                    const SizedBox(height: 6),
                    _buildContactRow(Icons.location_on_outlined, 'Biiroo: Ganda 01, Tuula Magaalaa, Oromia'),
                    const SizedBox(height: 6),
                    _buildContactRow(Icons.access_time_rounded, 'Sa\'aatii Hojii: Wiixata - Jimaata (2:30 - 11:30)'),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Frequently Asked Questions
              const Text(
                'Gaaffilee Yeroo Baay\'ee Gaafataman (FAQ):',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 8),
              ..._faqs.map((faq) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    title: Text(
                      faq['q']!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                        child: Text(
                          faq['a']!,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.5,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),

              // Quick Message Form
              const Text(
                'Ergaa Deggersaa Ergi (Send a Message):',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _msgController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Rakkoo ykn yaada qabdan asitti barreessaa...',
                  hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _isSent
                      ? null
                      : () {
                          if (_msgController.text.trim().isEmpty) return;
                          setState(() => _isSent = true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Ergaan keessan ergamaa dhaabbataatiin ga\'eera!'),
                              backgroundColor: AppColors.primary,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: Text(_isSent ? 'Ergameera ✓' : 'Ergi'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 15, color: Colors.white70),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
