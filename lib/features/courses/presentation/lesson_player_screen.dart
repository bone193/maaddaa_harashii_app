import '../../../core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/course_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../subscriptions/presentation/subscription_plans_screen.dart';
import '../../../core/constants/app_colors.dart';
import '../providers/courses_provider.dart';

class LessonPlayerScreen extends StatefulWidget {
  final CourseModel course;
  final LessonModel lesson;

  const LessonPlayerScreen({
    super.key,
    required this.course,
    required this.lesson,
  });

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  bool _isPlaying = false;
  double _currentSliderVal = 0.25;
  double _fontSize = 15.0;
  LessonModel? _authorizedLesson;
  bool _isAuthorizing = true;

  LessonModel get _displayLesson => _authorizedLesson ?? widget.lesson;

  @override
  void initState() {
    super.initState();
    _authorizeLesson();
  }

  Future<void> _authorizeLesson() async {
    final result = await context.read<CoursesProvider>().requestLessonAccess(
      lessonId: widget.lesson.id,
      metadata: widget.lesson,
      // These values are deliberately not used as a security boundary. The
      // database RPC decides access from the lesson policy and subscription.
      isStudentSubscribed: false,
      isAdminOrTeacher: false,
    );
    if (!mounted) return;
    setState(() {
      _isAuthorizing = false;
      _authorizedLesson = result.isSuccess ? result.lesson : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final coursesProv = context.watch<CoursesProvider>();

    final lesson = _authorizedLesson ?? widget.lesson;
    final isAllowed = _authorizedLesson?.isAuthorized == true;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D3823),
        title: Text(lesson.title),
        elevation: 0,
        actions: [
          if (lesson.contentType == LessonContentType.audio)
            IconButton(
              icon: Icon(
                lesson.isDownloaded
                    ? Icons.download_done_rounded
                    : Icons.download_rounded,
                color: lesson.isDownloaded
                    ? const Color(0xFFC5A059)
                    : Colors.white,
              ),
              tooltip: isAllowed
                  ? loc.translate('download')
                  : loc.translate('unauthorizedDownload'),
              onPressed: () {
                if (!isAllowed) {
                  _showPaymentRequiredDialog(context, loc);
                  return;
                }
                coursesProv.toggleLessonDownload(
                  widget.course.id,
                  lesson.id,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      lesson.isDownloaded
                          ? 'Darsiin bilbila keessaa haxoo\'ameera.'
                          : 'Darsiin bilbila keessanitti fe\'ameera (Offline)!',
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Course Header Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF082215), Color(0xFF0D3823)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0D3823).withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC5A059).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFC5A059),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          widget.course.category,
                          style: const TextStyle(
                            color: Color(0xFFC5A059),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Ji\'a ${lesson.monthNumber} • Darsii ${lesson.lessonNumber}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    lesson.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.course.instructor,
                    style: const TextStyle(
                      color: Color(0xFFC5A059),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 2. Secure backend authorization gate.
            if (_isAuthorizing || !isAllowed) ...[
              _buildLockedContentBanner(context, loc),
            ] else ...[
              // 3. SECURE CONTENT VIEWER BASED ON CONTENT TYPE
              _buildContentPlayer(context, loc),
            ],

            SizedBox(height: 16),

            // 4. Lesson Description & Meta Details
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: AppColors.border(context)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ibsa Darsii (Lesson Description)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      lesson.description.isNotEmpty
                          ? lesson.description
                          : 'Darsiin kun sirna barnootaa Maaddaa Haraashii Sheekh Adam Tuulaa keessatti qophaa\'e.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary(context),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Locked state banner when annual subscription is unpaid
  Widget _buildLockedContentBanner(BuildContext context, AppLocalizations loc) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFCD34D), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_rounded,
              size: 32,
              color: Color(0xFFB45309),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            loc.translate('contentLockedAnnualPayment'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF92400E),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Qabiyyee darsii kanaa (Sagalee, Barreeffama, PDF, ykn Viidiyoo) guutuu argachuuf kaffaltiin waggaa bulchiinsaan mirkanaa\'uu qaba.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF78350F),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D3823),
                foregroundColor: const Color(0xFFC5A059),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.credit_card_rounded, size: 18),
              label: Text(
                loc.translate('payNowToUnlock'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SubscriptionPlansScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showPaymentRequiredDialog(BuildContext context, AppLocalizations loc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('statusNotPaid')),
        content: Text(loc.translate('unauthorizedDownload')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('close')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D3823),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const SubscriptionPlansScreen(),
                ),
              );
            },
            child: Text(loc.translate('payNowToUnlock')),
          ),
        ],
      ),
    );
  }

  /// Content player/viewer dispatcher based on content type
  Widget _buildContentPlayer(BuildContext context, AppLocalizations loc) {
    switch ((_authorizedLesson ?? widget.lesson).contentType) {
      case LessonContentType.audio:
        return _buildAudioPlayer(context, loc);
      case LessonContentType.pdf:
        return _buildPdfViewer(context, loc);
      case LessonContentType.text:
        return _buildTextLessonViewer(context, loc);
      case LessonContentType.image:
        return _buildImageViewer(context, loc);
      case LessonContentType.video:
        return _buildVideoPlayer(context, loc);
      case LessonContentType.externalLink:
        return _buildExternalLinkCard(context, loc);
    }
  }

  // 1. AUDIO PLAYER
  Widget _buildAudioPlayer(BuildContext context, AppLocalizations loc) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.audiotrack_rounded,
              size: 48,
              color: Color(0xFF0D3823),
            ),
            const SizedBox(height: 12),
            Slider(
              value: _currentSliderVal,
              activeColor: const Color(0xFF0D3823),
              inactiveColor: const Color(0xFFE2E8F0),
              onChanged: (val) {
                setState(() => _currentSliderVal = val);
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('08:45', style: TextStyle(fontSize: 12)),
                  Text(_displayLesson.duration,
                      style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.replay_10_rounded, size: 28),
                  onPressed: () {
                    setState(() {
                      _currentSliderVal = (_currentSliderVal - 0.05).clamp(0.0, 1.0);
                    });
                  },
                ),
                const SizedBox(width: 14),
                FloatingActionButton(
                  backgroundColor: const Color(0xFF0D3823),
                  elevation: 2,
                  onPressed: () {
                    setState(() => _isPlaying = !_isPlaying);
                  },
                  child: Icon(
                    _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: const Color(0xFFC5A059),
                    size: 34,
                  ),
                ),
                const SizedBox(width: 14),
                IconButton(
                  icon: const Icon(Icons.forward_10_rounded, size: 28),
                  onPressed: () {
                    setState(() {
                      _currentSliderVal = (_currentSliderVal + 0.05).clamp(0.0, 1.0);
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 2. PDF VIEWER CARD
  Widget _buildPdfViewer(BuildContext context, AppLocalizations loc) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.picture_as_pdf_rounded,
              size: 56,
              color: Color(0xFFDC2626),
            ),
            const SizedBox(height: 12),
            Text(
              _displayLesson.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'PDF Kitaaba Qulqulluu (18 Fuula / 2.4 MB)',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D3823),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.download_rounded),
              label: Text(loc.translate('downloadProtectedPdf')),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Faayilli PDF milkaa\'inaan bu\'eera!'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // 3. TEXT LESSON VIEWER
  Widget _buildTextLessonViewer(BuildContext context, AppLocalizations loc) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  loc.translate('contentTypeText'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF0D3823),
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.text_decrease_rounded, size: 18),
                      tooltip: 'Hir\'isi',
                      onPressed: () {
                        if (_fontSize > 12) setState(() => _fontSize -= 1);
                      },
                    ),
                    Text('${_fontSize.toInt()}pt',
                        style: const TextStyle(fontSize: 12)),
                    IconButton(
                      icon: const Icon(Icons.text_increase_rounded, size: 18),
                      tooltip: 'Guddisi',
                      onPressed: () {
                        if (_fontSize < 24) setState(() => _fontSize += 1);
                      },
                    ),
                  ],
                ),
              ],
            ),
            const Divider(),
            SizedBox(height: 8),
            SelectableText(
              _displayLesson.contentText ??
                  'Bismillaahir Rahmaanir Rahiim.\n\nDarsiin kun barumsa bu\'uura amantii Islaamaa barattoota Maaddaa Haraashii Sheekh Adam Tuulaatiif qophaa\'e dha.\n\nBeekumsa (Al-Ilm) dursa waan hundaa ti. Rabbiin (SWT) Qur\'aana keessatti beekumsa dursuu ajajeera.',
              style: TextStyle(
                fontSize: _fontSize,
                height: 1.6,
                color: AppColors.textPrimary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 4. IMAGE VIEWER
  Widget _buildImageViewer(BuildContext context, AppLocalizations loc) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.surfaceBg(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Icon(
                  Icons.image_rounded,
                  size: 64,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _displayLesson.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // 5. VIDEO PLAYER
  Widget _buildVideoPlayer(BuildContext context, AppLocalizations loc) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: IconButton(
                  icon: const Icon(
                    Icons.play_circle_fill_rounded,
                    size: 64,
                    color: Color(0xFFC5A059),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Viidiyoon taphachaa jira...'),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  loc.translate('contentTypeVideo'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  _displayLesson.duration,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 6. APPROVED EXTERNAL LINK
  Widget _buildExternalLinkCard(BuildContext context, AppLocalizations loc) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Icon(
              Icons.verified_rounded,
              color: Color(0xFF27AE60),
              size: 40,
            ),
            const SizedBox(height: 10),
            Text(
              loc.translate('contentTypeExternalLink'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 6),
            const Text(
              'Geessituun kun bulchiinsa dhaabbataatiin kan mirkanaa\'e dha.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D3823),
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.open_in_browser_rounded),
              label: Text(loc.translate('openLink')),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Geessituun banamaa jira...')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
