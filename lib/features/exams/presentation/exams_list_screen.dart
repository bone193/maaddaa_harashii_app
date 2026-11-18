import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/exam_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/exam_provider.dart';
import 'exam_attempts_history_screen.dart';
import 'exam_taking_screen.dart';
import 'mock_exam_result_screen.dart';
import 'official_exam_results_screen.dart';
import 'teacher_exam_management_screen.dart';
import '../services/mock_exam_initial_data.dart';

class ExamsListScreen extends StatefulWidget {
  const ExamsListScreen({super.key});

  @override
  State<ExamsListScreen> createState() => _ExamsListScreenState();
}

class _ExamsListScreenState extends State<ExamsListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProv = context.read<AuthProvider>();
      context.read<ExamProvider>().loadExams();
      final studentId = authProv.currentUser?.id;
      if (studentId != null || SupabaseConfig.demoDataEnabled) {
        context.read<ExamProvider>().loadStudentAttempts(
          studentId ?? 'demo-student-id',
        );
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final examProv = context.watch<ExamProvider>();
    final authProv = context.watch<AuthProvider>();
    final user = authProv.currentUser;
    final isTeacherOrAdmin = user?.role == UserRole.teacher || user?.role == UserRole.admin;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.quiz_rounded, color: Colors.white, size: 22),
            const SizedBox(width: 8),
            Text(
              loc.translate('exams'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Teacher / Admin Management Console Access
          if (isTeacherOrAdmin)
            IconButton(
              tooltip: 'Bulchiinsa Qormaataa (Teacher Console)',
              icon: const Icon(Icons.admin_panel_settings_rounded),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TeacherExamManagementScreen()),
                );
              },
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.amberGold,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withOpacity(0.7),
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(text: 'Qormaata Yaalii'), // Mock Exams
            Tab(text: 'Qormaata Idilee'), // Official Exams
            Tab(text: 'Bu\'aawwan'),      // Results & Rankings
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          children: [
            // TAB 1: MOCK EXAMS (Practice Examinations)
            _buildMockExamsTab(context, examProv, user),

            // TAB 2: OFFICIAL EXAMS (Monthly Assessments)
            _buildOfficialExamsTab(context, examProv, user),

            // TAB 3: RESULTS & HISTORY
            _buildResultsTab(context, examProv),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // TAB 1: MOCK EXAMS (PRACTICE EXAMINATION)
  // ==============================================================

  Widget _buildMockExamsTab(
    BuildContext context,
    ExamProvider examProv,
    UserModel? user,
  ) {
    final mockExams = examProv.mockExams;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Informative Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.school_rounded, color: Color(0xFF1D4ED8), size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Qormaata Yaalii (Mock Exam)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1E40AF),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Of madaaluuf qophaa\'e. Deebii keessan akkuma xumurtaniin battalumatti bu\'aa fi ibsa dabalataa argattu.',
                        style: TextStyle(fontSize: 11, color: Color(0xFF1E3A8A), height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick Mock Stats
          Row(
            children: [
              _buildMiniMetric(
                'Yaalii Hunda',
                '${examProv.totalMockAttempts}',
                Icons.history_edu_rounded,
                const Color(0xFF3B82F6),
              ),
              const SizedBox(width: 8),
              _buildMiniMetric(
                'Qabxii Olaanaa',
                '${examProv.bestMockScore} / 10',
                Icons.emoji_events_rounded,
                const Color(0xFFD97706),
              ),
              const SizedBox(width: 8),
              _buildMiniMetric(
                'Giddu-galeessa',
                '${examProv.averageMockScore.toInt()}%',
                Icons.trending_up_rounded,
                const Color(0xFF16A34A),
              ),
            ],
          ),
          const SizedBox(height: 18),

          const Text(
            'Qormaata Yaalii Qophaa\'an:',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimaryLight),
          ),
          const SizedBox(height: 10),

          if (mockExams.isEmpty) ...[
            const Center(child: Text('Qormaanni yaalii yeroo ammaa hin jiru.')),
          ] else ...[
            ...mockExams.map((exam) {
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.assignment_turned_in_rounded, color: AppColors.primary, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                exam.title,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimaryLight),
                              ),
                              Text(
                                exam.courseTitle,
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondaryLight),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Exam Badges Row
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _buildInfoChip(Icons.quiz_outlined, '${exam.totalQuestions} Gaaffilee'),
                        _buildInfoChip(Icons.timer_outlined, '${exam.durationMinutes} Daqiiqaa'),
                        _buildInfoChip(Icons.grade_outlined, 'Qabxii: ${exam.totalMarks}'),
                      ],
                    ),
                    const SizedBox(height: 14),

                    Text(
                      exam.instructions,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), height: 1.3),
                    ),
                    const SizedBox(height: 16),

                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.play_arrow_rounded, size: 18),
                            label: const Text(
                              'Qormaata Eegali (Start)',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            onPressed: () {
                              if (user == null &&
                                  !SupabaseConfig.demoDataEnabled) {
                                return;
                              }
                              examProv.startExam(
                                exam: exam,
                                studentId:
                                    user?.id ?? 'demo-student-id',
                                studentName: user?.fullName ?? 'Barataa',
                              );
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => ExamTakingScreen(exam: exam)),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF475569),
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.history_rounded, size: 16),
                            label: const Text(
                              'Yaaliiwwan',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                            onPressed: () {
                              if (user == null &&
                                  !SupabaseConfig.demoDataEnabled) {
                                return;
                              }
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ExamAttemptsHistoryScreen(
                                    exam: exam,
                                    studentId: user?.id ?? 'demo-student-id',
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  // ==============================================================
  // TAB 2: OFFICIAL EXAMS
  // ==============================================================

  Widget _buildOfficialExamsTab(
    BuildContext context,
    ExamProvider examProv,
    UserModel? user,
  ) {
    final officialExams = examProv.officialExams;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDE68A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.verified_rounded, color: Color(0xFFB45309), size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Qormaata Idilee Dhaabbataa (Official)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF92400E),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Qormaanni ji\'aa kun galmee barnootaa keessan irratti qabata. Yeroo eeggatee banama, barsiisaanis qabxii barreeffamaa ni madaala.',
                        style: TextStyle(fontSize: 11, color: Color(0xFF78350F), height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'Qormaata Idilee Ji\'aa (Monthly Exams):',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimaryLight),
          ),
          const SizedBox(height: 10),

          if (officialExams.isEmpty) ...[
            const Center(child: Text('Qormaanni idilee yeroo ammaa hin jiru.')),
          ] else ...[
            ...officialExams.map((exam) {
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                padding: const EdgeInsets.all(16),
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
                          child: const Icon(Icons.workspace_premium_rounded, color: AppColors.amberGold, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                exam.title,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimaryLight),
                              ),
                              Text(
                                exam.courseTitle,
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondaryLight),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Availabile',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _buildInfoChip(Icons.timer_outlined, '${exam.durationMinutes} Daqiiqaa'),
                        _buildInfoChip(Icons.quiz_outlined, '${exam.totalQuestions} Gaaffilee'),
                        _buildInfoChip(Icons.grade_outlined, 'Qabxii: ${exam.totalMarks}'),
                        _buildInfoChip(Icons.check_circle_outline_rounded, 'Darbiinsa: ${exam.passingScore}%'),
                      ],
                    ),
                    const SizedBox(height: 14),

                    Text(
                      exam.instructions,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), height: 1.3),
                    ),
                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.login_rounded, size: 18),
                        label: const Text(
                          'Qormaata Seeni (Enter Exam)',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        onPressed: () {
                          if (user == null &&
                              !SupabaseConfig.demoDataEnabled) {
                            return;
                          }
                          examProv.startExam(
                            exam: exam,
                            studentId: user?.id ?? 'demo-student-id',
                            studentName: user?.fullName ?? 'Barataa',
                          );
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => ExamTakingScreen(exam: exam)),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  // ==============================================================
  // TAB 3: RESULTS & RANKINGS
  // ==============================================================

  Widget _buildResultsTab(
    BuildContext context,
    ExamProvider examProv,
  ) {
    final results = examProv.results;
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Bu\'aawwan fi Sadarkaa (Results & Rankings)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.emoji_events_rounded, color: AppColors.amberGold, size: 20),
            ],
          ),
          const SizedBox(height: 12),

          if (results.isEmpty) ...[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Center(
                child: Text('Hanga ammaatti qormaanni xumurame hin jiru.'),
              ),
            ),
          ] else ...[
            ...results.map((res) {
              final isPassed = res.isPassed;
              final formattedDate = dateFormat.format(res.submittedAt ?? res.startedAt);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryContainer,
                    child: Text(
                      '#${res.rank}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          res.examTitle,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isPassed ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isPassed ? 'Darbee Jira' : 'Kufaa',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isPassed ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Qabxii: ${res.score}/${res.totalPossible} (${res.percentage.toInt()}%)'),
                        Text(formattedDate, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  trailing: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () {
                      final exam = examProv.exams.firstWhere(
                        (e) => e.id == res.examId,
                        orElse: () => MockExamInitialData.initialMockExam,
                      );

                      if (res.examType == ExamType.mock) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MockExamResultScreen(
                              attempt: res,
                              exam: exam,
                            ),
                          ),
                        );
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OfficialExamResultsScreen(
                              attempt: res,
                              exam: exam,
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('Ilaali', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildMiniMetric(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF475569)),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 11, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
