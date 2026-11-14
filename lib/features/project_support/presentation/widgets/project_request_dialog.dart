import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../providers/project_support_provider.dart';

class ProjectRequestDialog extends StatefulWidget {
  const ProjectRequestDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const ProjectRequestDialog(),
    );
  }

  @override
  State<ProjectRequestDialog> createState() => _ProjectRequestDialogState();
}

class _ProjectRequestDialogState extends State<ProjectRequestDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _budgetController = TextEditingController(); // Optional!
  final _featuresController = TextEditingController();
  final _additionalInfoController = TextEditingController();

  String _selectedProjectType = 'Mobile Application Development';
  String _selectedDeliveryTime = 'Ji\'a 1 - 2 keessatti';
  bool _isSubmitting = false;
  bool _isSuccess = false;

  final List<String> _projectTypes = [
    'Mobile Application Development',
    'Website Development',
    'Desktop Application Development',
    'UI/UX Design',
    'Database Design',
    'API Development',
    'Software Consulting',
  ];

  final List<String> _deliveryTimes = [
    'Torban 2 - 3 keessatti',
    'Ji\'a 1 keessatti',
    'Ji\'a 1 - 2 keessatti',
    'Ji\'a 3+ keessatti',
    'Akaakuu pirojektii irratti hundaa\'a',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _descriptionController.dispose();
    _budgetController.dispose();
    _featuresController.dispose();
    _additionalInfoController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final prov = context.read<ProjectSupportProvider>();
      await prov.submitProjectRequest(
        clientName: _nameController.text,
        clientEmail: _emailController.text,
        clientPhone: _phoneController.text,
        projectType: _selectedProjectType,
        projectDescription: _descriptionController.text,
        expectedDeliveryTime: _selectedDeliveryTime,
        budget: _budgetController.text.trim().isNotEmpty
            ? _budgetController.text.trim()
            : null, // Budget is strictly optional
        desiredFeatures: _featuresController.text,
        additionalInfo: _additionalInfoController.text,
      );

      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _isSuccess = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Dogoggorri uumameera: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    if (_isSuccess) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                  size: 48,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Gaaffiin Keessan Ergameera!',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Gaaffiin pirojektii keessanii qopheessaa bira ga\'eera. Xiinxallamee sa\'aatii 24 keessatti teessoo keessaniin deebiin isiniif kennama.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondaryLight, height: 1.4),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(loc.translate('close')),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textHeading = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final inputBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final inputBorder = isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);

    return Dialog(
      backgroundColor: dialogBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pirojektii Gaafadhu (Request Project)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: textHeading,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, size: 20, color: textMuted),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                Divider(color: inputBorder),

                // Scrollable Form Fields
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Client Name
                        Text(
                          'Maqaa Guutuu *',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textHeading),
                        ),
                        const SizedBox(height: 4),
                        TextFormField(
                          controller: _nameController,
                          style: TextStyle(color: textHeading, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'Maqaa keessan barreessaa',
                            hintStyle: TextStyle(color: textMuted, fontSize: 12),
                            filled: true,
                            fillColor: inputBg,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Maqaan dirqama' : null,
                        ),
                        const SizedBox(height: 12),

                        // Email & Phone Row
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Imeelii *',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textHeading),
                                  ),
                                  const SizedBox(height: 4),
                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    style: TextStyle(color: textHeading, fontSize: 13),
                                    decoration: InputDecoration(
                                      hintText: 'email@example.com',
                                      hintStyle: TextStyle(color: textMuted, fontSize: 12),
                                      filled: true,
                                      fillColor: inputBg,
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    ),
                                    validator: (v) => (v == null || !v.contains('@')) ? 'Imeelii sirrii galchaa' : null,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bilbila *',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textHeading),
                                  ),
                                  const SizedBox(height: 4),
                                  TextFormField(
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    style: TextStyle(color: textHeading, fontSize: 13),
                                    decoration: InputDecoration(
                                      hintText: '+251 9...',
                                      hintStyle: TextStyle(color: textMuted, fontSize: 12),
                                      filled: true,
                                      fillColor: inputBg,
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    ),
                                    validator: (v) => (v == null || v.trim().length < 9) ? 'Bilbilli dirqama' : null,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Project Type
                        Text(
                          'Gosa Pirojektii *',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textHeading),
                        ),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          value: _selectedProjectType,
                          style: TextStyle(color: textHeading, fontSize: 12.5),
                          dropdownColor: dialogBg,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: inputBg,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          items: _projectTypes.map((t) {
                            return DropdownMenuItem(value: t, child: Text(t, style: TextStyle(fontSize: 12.5, color: textHeading)));
                          }).toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedProjectType = v);
                          },
                        ),
                        const SizedBox(height: 12),

                        // Description
                        Text(
                          'Ibsa Pirojektii *',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textHeading),
                        ),
                        const SizedBox(height: 4),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 3,
                          style: TextStyle(color: textHeading, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'Pirojektichi maaliif oola? Maaltu hojjetamuu qaba?',
                            hintStyle: TextStyle(color: textMuted, fontSize: 12),
                            filled: true,
                            fillColor: inputBg,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          validator: (v) => (v == null || v.trim().length < 10) ? 'Ibsa gahaa galchaa' : null,
                        ),
                        const SizedBox(height: 12),

                        // Delivery Time
                        Text(
                          'Yeroo Xumuraa Eegamu',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textHeading),
                        ),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          value: _selectedDeliveryTime,
                          style: TextStyle(color: textHeading, fontSize: 12.5),
                          dropdownColor: dialogBg,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: inputBg,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          items: _deliveryTimes.map((t) {
                            return DropdownMenuItem(value: t, child: Text(t, style: TextStyle(fontSize: 12.5, color: textHeading)));
                          }).toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedDeliveryTime = v);
                          },
                        ),
                        const SizedBox(height: 12),

                        // Budget (Strictly Optional!)
                        Row(
                          children: [
                            Text(
                              'Bajata Qophaa\'e',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textHeading),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Filannoo (Optional)',
                                style: TextStyle(fontSize: 9.5, color: textMuted),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        TextFormField(
                          controller: _budgetController,
                          style: TextStyle(color: textHeading, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'Fkn: ETB 30,000 (yoo qabaattan)',
                            hintStyle: TextStyle(color: textMuted, fontSize: 12),
                            filled: true,
                            fillColor: inputBg,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Features
                        Text(
                          'Amaloota Barbaaddan (Key Features)',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textHeading),
                        ),
                        const SizedBox(height: 4),
                        TextFormField(
                          controller: _featuresController,
                          maxLines: 2,
                          style: TextStyle(color: textHeading, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'Fkn: Payment integration, Admin panel, Push notifications...',
                            hintStyle: TextStyle(color: textMuted, fontSize: 12),
                            filled: true,
                            fillColor: inputBg,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorder)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                // Submit Button
                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text(
                            'Gaaffii Ergi (Submit Request)',
                            style: TextStyle(fontWeight: FontWeight.bold),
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
}
