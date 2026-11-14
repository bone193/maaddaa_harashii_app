import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/analytics_report_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../services/analytics_service.dart';

class StudentActivityReportScreen extends StatefulWidget {
  const StudentActivityReportScreen({super.key});

  @override
  State<StudentActivityReportScreen> createState() =>
      _StudentActivityReportScreenState();
}

class _StudentActivityReportScreenState
    extends State<StudentActivityReportScreen> {
  final AnalyticsService _analyticsService = AnalyticsService();
  StudentPersonalActivityModel? _activity;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadActivity();
  }

  Future<void> _loadActivity() async {
    final authProv = context.read<AuthProvider>();
    final user = authProv.currentUser;
    final liveProfile = authProv.currentProfile;

    final studentId = user?.id ?? 'student_001';
    final studentName = liveProfile?.fullName ?? user?.fullName ?? 'Barataa';

    final act = await _analyticsService.getStudentPersonalActivity(
      studentId,
      studentName,
    );
    if (mounted) {
      setState(() {
        _activity = act;
        _isLoading = false;
      });
    }
  }

  void _exportPdf(AppLocalizations loc) async {
    if (_activity == null) return;
    final result = await _analyticsService.exportStudentActivityPdf(
      studentId: _activity!.studentId,
      studentName: _activity!.studentName,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(loc.translate('pdfExportSuccess'))),
            ],
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          loc.translate('myActivityTitle'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Student Header Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF045A33), Color(0xFF087A45)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: const Icon(Icons.person_rounded, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _activity?.studentName ?? 'Barataa',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'ID: ${_activity?.studentId ?? "student_001"}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withOpacity(0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Metrics Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.45,
                    children: [
                      _buildMetricTile(
                        Icons.visibility_rounded,
                        '${_activity?.postsViewedCount ?? 0}',
                        loc.translate('postsViewed'),
                        AppColors.sapphireBlue,
                        AppColors.sapphireBg,
                      ),
                      _buildMetricTile(
                        Icons.favorite_rounded,
                        '${_activity?.reactionsGivenCount ?? 0}',
                        loc.translate('reactionsGiven'),
                        AppColors.rubyRed,
                        AppColors.rubyBg,
                      ),
                      _buildMetricTile(
                        Icons.comment_rounded,
                        '${_activity?.commentsPostedCount ?? 0}',
                        loc.translate('commentsPosted'),
                        AppColors.emeraldGreen,
                        AppColors.emeraldBg,
                      ),
                      _buildMetricTile(
                        Icons.bookmark_rounded,
                        '${_activity?.savedPostsCount ?? 0}',
                        loc.translate('savedPostsCount'),
                        AppColors.amberGold,
                        AppColors.amberBg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Privacy Note
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.shield_outlined, size: 20, color: Color(0xFF475569)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            loc.translate('studentPrivacyNotice'),
                            style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Export Button (PDF only as strictly restricted by Section 10)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 20),
                    label: Text(
                      loc.translate('exportMyActivityPdf'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                    ),
                    onPressed: () => _exportPdf(loc),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildMetricTile(
    IconData icon,
    String value,
    String label,
    Color color,
    Color bg,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 18),
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}
