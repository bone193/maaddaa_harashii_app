import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../providers/project_support_provider.dart';

class ClientReviewDialog extends StatefulWidget {
  final String? projectRequestId;
  final String? clientName;

  const ClientReviewDialog({
    super.key,
    this.projectRequestId,
    this.clientName,
  });

  static Future<void> show(
    BuildContext context, {
    String? projectRequestId,
    String? clientName,
  }) {
    return showDialog(
      context: context,
      builder: (_) => ClientReviewDialog(
        projectRequestId: projectRequestId,
        clientName: clientName,
      ),
    );
  }

  @override
  State<ClientReviewDialog> createState() => _ClientReviewDialogState();
}

class _ClientReviewDialogState extends State<ClientReviewDialog> {
  final _formKey = GlobalKey<FormState>();
  final _feedbackController = TextEditingController();
  final _reqIdController = TextEditingController();
  final _nameController = TextEditingController();

  int _rating = 5;
  bool _allowPublicDisplay = true;
  bool _isSubmitting = false;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    if (widget.projectRequestId != null) {
      _reqIdController.text = widget.projectRequestId!;
    } else {
      _reqIdController.text = 'req_001'; // Default completed demo project ID for convenience
    }
    if (widget.clientName != null) {
      _nameController.text = widget.clientName!;
    }
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    _reqIdController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final prov = context.read<ProjectSupportProvider>();
    final reqId = _reqIdController.text.trim();

    // Check eligibility
    if (!prov.canSubmitReview(reqId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.rubyRed,
          content: Text(
            'Maamiltoota pirojektiin isaanii xumurame (Completed) qofatu yaada kennuu danda\'a.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await prov.submitClientReview(
        projectRequestId: reqId,
        clientName: _nameController.text.trim().isNotEmpty
            ? _nameController.text.trim()
            : 'Maamila Pirojektii',
        rating: _rating,
        writtenFeedback: _feedbackController.text.trim(),
        allowPublicDisplay: _allowPublicDisplay,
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
                  Icons.verified_rounded,
                  color: AppColors.primary,
                  size: 48,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Yaanni Keessan Dhiyaateera!',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Yaanni keessan qopheessaa bira ga\'eera. Erga mirkanaa\'ee booda fuula portfolio irratti mul\'ata. Galatoomaa!',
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

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Yaada Maamilaa (Client Review)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 8),

                  // Eligibility info banner
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF2563EB)),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Maamiltoota pirojektii xumuratan qofatu yaada kennuu danda\'a. Yaanni erga qopheessaan mirkaneeffamee booda maxxanfama.',
                            style: TextStyle(fontSize: 11, color: Color(0xFF1E40AF), height: 1.3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Project Request ID
                  const Text(
                    'Lakkoofsa Pirojektii (Request ID) *',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _reqIdController,
                    decoration: InputDecoration(
                      hintText: 'Fkn: req_001',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'ID pirojektii galchaa' : null,
                  ),
                  const SizedBox(height: 12),

                  // Client Name
                  const Text(
                    'Maqaa Keessan *',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'Maqaa keessan barreessaa',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Maqaan dirqama' : null,
                  ),
                  const SizedBox(height: 14),

                  // Star Rating
                  const Text(
                    'Sadarkaa Qulqullinaa (Star Rating) *',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starNum = index + 1;
                      return IconButton(
                        icon: Icon(
                          starNum <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
                          color: AppColors.goldAccent,
                          size: 32,
                        ),
                        onPressed: () => setState(() => _rating = starNum),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),

                  // Written Feedback
                  const Text(
                    'Yaada fi Muuxannoo Keessan *',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _feedbackController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Hojiin pirojektichaa akkamitti akka isiniif dhiyaate ibsaa...',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    validator: (v) => (v == null || v.trim().length < 5) ? 'Yaada gahaa barreessaa' : null,
                  ),
                  const SizedBox(height: 12),

                  // Public display consent checkbox
                  CheckboxListTile(
                    value: _allowPublicDisplay,
                    onChanged: (v) => setState(() => _allowPublicDisplay = v ?? true),
                    activeColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Yaanni koo fi maqaankoo fuula portfolio irratti akka mul\'atu heeyyameera.',
                      style: TextStyle(fontSize: 11.5, color: AppColors.textPrimaryLight),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Submit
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
                              'Yaada Ergi (Submit Review)',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
