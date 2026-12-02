import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/qa_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/qa_provider.dart';
import 'qa_question_detail_screen.dart';

class QaAdminDashboardScreen extends StatefulWidget {
  const QaAdminDashboardScreen({super.key});

  @override
  State<QaAdminDashboardScreen> createState() => _QaAdminDashboardScreenState();
}

class _QaAdminDashboardScreenState extends State<QaAdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = context.read<AuthProvider>().currentUser;
      if (user?.role != UserRole.admin && !SupabaseConfig.demoDataEnabled) {
        return;
      }
      final qa = context.read<QaProvider>();
      qa.loadAdminStats();
      qa.load(isAdmin: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final user = context.watch<AuthProvider>().currentUser;
    if (user?.role != UserRole.admin && !SupabaseConfig.demoDataEnabled) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          title: Text(loc.translate('qaAdminStats')),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              loc.translate('accessDeniedAdmin'),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    final qa = context.watch<QaProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A202C);
    final mutedColor = isDark ? Colors.white60 : Colors.black54;
    final borderColor = isDark ? Colors.white12 : Colors.grey.shade200;

    final stats = qa.adminStats;
    final pendingQ = qa.adminQuestions
        .where(
          (q) =>
              q.status == QuestionStatus.pending ||
              q.status == QuestionStatus.sent,
        )
        .toList();
    final pendingVerQ = qa.adminQuestions
        .where((q) => q.status == QuestionStatus.pendingVerification)
        .toList();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        title: Text(
          loc.translate('qaAdminStats'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              context.read<QaProvider>()
                ..loadAdminStats()
                ..load(isAdmin: true);
            },
          ),
        ],
      ),
      body: qa.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGreen),
            )
          : RefreshIndicator(
              color: AppColors.primaryGreen,
              onRefresh: () async {
                await context.read<QaProvider>().loadAdminStats();
                await context.read<QaProvider>().load(isAdmin: true);
              },
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ── Stats Grid ──────────────────────────────────
                  if (stats.isNotEmpty) ...[
                    Text(
                      loc.translate('qaAdminStats'),
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.1,
                      children: [
                        _statCard(
                          loc.translate('qaTotalQuestions'),
                          stats['total'] ?? 0,
                          Icons.quiz,
                          AppColors.primaryGreen,
                          cardBg,
                          textColor,
                          mutedColor,
                          borderColor,
                        ),
                        _statCard(
                          loc.translate('qaStatusPending'),
                          stats['pending'] ?? 0,
                          Icons.hourglass_empty,
                          Colors.orange,
                          cardBg,
                          textColor,
                          mutedColor,
                          borderColor,
                        ),
                        _statCard(
                          loc.translate('qaStatusAssigned'),
                          stats['assigned'] ?? 0,
                          Icons.person_pin,
                          Colors.blue,
                          cardBg,
                          textColor,
                          mutedColor,
                          borderColor,
                        ),
                        _statCard(
                          loc.translate('qaStatusInProgress'),
                          stats['in_progress'] ?? 0,
                          Icons.pending_actions,
                          Colors.cyan,
                          cardBg,
                          textColor,
                          mutedColor,
                          borderColor,
                        ),
                        _statCard(
                          loc.translate('qaStatusPendingVerification'),
                          stats['pending_verification'] ?? 0,
                          Icons.verified_user_outlined,
                          Colors.purple,
                          cardBg,
                          textColor,
                          mutedColor,
                          borderColor,
                        ),
                        _statCard(
                          loc.translate('qaStatusAnswered'),
                          stats['answered'] ?? 0,
                          Icons.check_circle,
                          Colors.green,
                          cardBg,
                          textColor,
                          mutedColor,
                          borderColor,
                        ),
                        _statCard(
                          loc.translate('qaOverdue'),
                          stats['overdue'] ?? 0,
                          Icons.alarm_off,
                          Colors.red,
                          cardBg,
                          textColor,
                          mutedColor,
                          borderColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],

                  // ── Pending Assignment ──────────────────────────
                  if (pendingQ.isNotEmpty) ...[
                    _sectionHeader(
                      '${loc.translate('qaStatusPending')} (${pendingQ.length})',
                      Colors.orange,
                      textColor,
                    ),
                    const SizedBox(height: 8),
                    ...pendingQ.map(
                      (q) => _buildQuestionTile(
                        question: q,
                        cardBg: cardBg,
                        borderColor: borderColor,
                        textColor: textColor,
                        mutedColor: mutedColor,
                        statusColor: Colors.orange,
                        statusLabel: loc.translate('qaStatusPending'),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () => _showAssignDialog(q),
                          child: Text(
                            loc.translate('qaAssignTeacher'),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        onTap: () => _openDetail(q),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // ── Pending Verification ────────────────────────
                  if (pendingVerQ.isNotEmpty) ...[
                    _sectionHeader(
                      '${loc.translate('qaStatusPendingVerification')} (${pendingVerQ.length})',
                      Colors.purple,
                      textColor,
                    ),
                    const SizedBox(height: 8),
                    ...pendingVerQ.map(
                      (q) => _buildQuestionTile(
                        question: q,
                        cardBg: cardBg,
                        borderColor: borderColor,
                        textColor: textColor,
                        mutedColor: mutedColor,
                        statusColor: Colors.purple,
                        statusLabel: loc.translate(
                          'qaStatusPendingVerification',
                        ),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () async {
                            await context.read<QaProvider>().verifyAnswer(q.id);
                          },
                          child: Text(
                            loc.translate('qaVerifiedAnswer'),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        onTap: () => _openDetail(q),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // ── All Questions ───────────────────────────────
                  _sectionHeader(
                    'All (${qa.adminQuestions.length})',
                    AppColors.primaryGreen,
                    textColor,
                  ),
                  const SizedBox(height: 8),
                  if (qa.adminQuestions.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          loc.translate('qaNoAdminQuestions'),
                          style: TextStyle(color: mutedColor),
                        ),
                      ),
                    )
                  else
                    ...qa.adminQuestions.map(
                      (q) => _buildQuestionTile(
                        question: q,
                        cardBg: cardBg,
                        borderColor: borderColor,
                        textColor: textColor,
                        mutedColor: mutedColor,
                        statusColor: _statusColor(q.status),
                        statusLabel: _statusLabel(q.status, loc),
                        onTap: () => _openDetail(q),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  void _openDetail(QuestionModel q) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QaQuestionDetailScreen(question: q)),
    );
  }

  Future<void> _showAssignDialog(QuestionModel q) async {
    final loc = AppLocalizations.of(context);
    final qa = context.read<QaProvider>();
    if (q.subjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.translate('qaSubjectRequiredForAssignment')),
        ),
      );
      return;
    }
    final teachers = await qa.getQualifiedTeachers(q.subjectId!);
    if (!mounted) return;
    if (teachers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.translate('qaNoQualifiedTeacher'))),
      );
      return;
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A202C);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: dialogBg,
        title: Text(
          loc.translate('qaSelectTeacher'),
          style: TextStyle(color: textColor),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: teachers.length,
            itemBuilder: (_, i) => ListTile(
              leading: const Icon(Icons.person, color: AppColors.primaryGreen),
              title: Text(
                teachers[i].fullName,
                style: TextStyle(color: textColor),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await qa.assignQuestion(
                  questionId: q.id,
                  teacherId: teachers[i].id,
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? loc.translate('qaAssignmentSaved')
                            : loc.translate('qaActionFailed'),
                      ),
                    ),
                  );
                }
              },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(loc.translate('cancel')),
          ),
        ],
      ),
    );
  }

  Color _statusColor(QuestionStatus s) => switch (s) {
    QuestionStatus.answered => Colors.green,
    QuestionStatus.inProgress => Colors.blue,
    QuestionStatus.assigned => Colors.orange,
    QuestionStatus.pendingVerification => Colors.purple,
    QuestionStatus.rejected => Colors.red,
    QuestionStatus.returnedForClarification => Colors.deepOrange,
    QuestionStatus.closed => Colors.grey,
    _ => Colors.grey,
  };

  String _statusLabel(QuestionStatus s, AppLocalizations loc) => switch (s) {
    QuestionStatus.sent => loc.translate('qaStatusSent'),
    QuestionStatus.pending => loc.translate('qaStatusPending'),
    QuestionStatus.assigned => loc.translate('qaStatusAssigned'),
    QuestionStatus.inProgress => loc.translate('qaStatusInProgress'),
    QuestionStatus.pendingVerification => loc.translate(
      'qaStatusPendingVerification',
    ),
    QuestionStatus.answered => loc.translate('qaStatusAnswered'),
    QuestionStatus.rejected => loc.translate('qaStatusRejected'),
    QuestionStatus.returnedForClarification => loc.translate(
      'qaStatusReturnedForClarification',
    ),
    QuestionStatus.closed => loc.translate('qaStatusClosed'),
  };

  Widget _statCard(
    String label,
    int count,
    IconData icon,
    Color color,
    Color cardBg,
    Color textColor,
    Color mutedColor,
    Color borderColor,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(
            count.toString(),
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(color: mutedColor, fontSize: 11),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String label, Color color, Color textColor) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionTile({
    required QuestionModel question,
    required Color cardBg,
    required Color borderColor,
    required Color textColor,
    required Color mutedColor,
    required Color statusColor,
    required String statusLabel,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                if (trailing != null) trailing,
              ],
            ),
            const SizedBox(height: 6),
            Text(
              question.questionText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: textColor, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                if (question.subjectName != null)
                  Text(
                    question.subjectName!,
                    style: TextStyle(
                      color: AppColors.primaryGreen,
                      fontSize: 12,
                    ),
                  ),
                const Spacer(),
                Text(
                  question.createdAt.toLocal().toString().substring(0, 10),
                  style: TextStyle(color: mutedColor, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
