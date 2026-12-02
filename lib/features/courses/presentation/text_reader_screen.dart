import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/content_block_model.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/widgets/auth_required_dialog.dart';
import '../../../core/widgets/protected_content_gate.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/courses_provider.dart';
import '../services/download_service.dart';
import '../services/learning_service.dart';

class TextReaderScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;
  final LessonModel lesson;

  const TextReaderScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
    required this.lesson,
  });

  @override
  State<TextReaderScreen> createState() => _TextReaderScreenState();
}

class _TextReaderScreenState extends State<TextReaderScreen> {
  double _baseFontSize = 16.0;
  bool _isBookmarked = false;
  late final DownloadService _downloadService;
  late final LearningService _learningService;

  @override
  void initState() {
    super.initState();
    _downloadService = DownloadService();
    _learningService = LearningService();
    _loadBookmark();
  }

  Future<bool> _requireAuthenticated() async {
    if (SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady) {
      return true;
    }
    if (!context.read<AuthProvider>().isVisitor) return true;
    await AuthRequiredDialog.show(context);
    return false;
  }

  void _loadBookmark() async {
    if (context.read<AuthProvider>().isVisitor &&
        !(SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady)) {
      return;
    }
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    final progress = await _learningService.getLessonProgress(
      studentId: studentId,
      lessonId: widget.lesson.id,
    );
    if (mounted && progress != null) {
      setState(() {
        _isBookmarked = progress.isBookmarked;
      });
    }
  }

  void _toggleBookmark() async {
    if (!await _requireAuthenticated()) return;
    final studentId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    final newStatus = await _learningService.toggleBookmark(
      studentId: studentId,
      courseId: widget.courseId,
      lessonId: widget.lesson.id,
    );
    if (mounted) {
      setState(() {
        _isBookmarked = newStatus;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus
                ? 'Barumsi mallattoo keessa kaa\'ameera'
                : 'Mallattoon haqameera',
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _downloadText() async {
    if (!await _requireAuthenticated()) return;
    final status = _downloadService.getStatus(widget.lesson.id, 'text');
    if (status == DownloadStatus.downloaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Barreeffamni kun duraan buufameera (Downloaded).'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final downloaded = await _downloadService.startDownload();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          downloaded
              ? AppLocalizations.of(context).translate('downloaded')
              : AppLocalizations.of(context)
                    .translate('offlineDownloadUnavailable'),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
    setState(() {});
  }

  void _adjustFontSize(double delta) {
    setState(() {
      _baseFontSize = (_baseFontSize + delta).clamp(12.0, 24.0);
    });
  }

  void _resetFontSize() {
    setState(() {
      _baseFontSize = 16.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.lesson.isAuthorized) {
      return ProtectedContentGate(lessonTitle: widget.lesson.title);
    }
    final coursesProv = context.watch<CoursesProvider>();
    final isCompleted = coursesProv.isLessonCompleted(widget.lesson.id);
    final downloadStatus = _downloadService.getStatus(widget.lesson.id, 'text');

    return Scaffold(
      backgroundColor: const Color(0xFFFBFDFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary(context),
        elevation: 0.5,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.lesson.title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary(context),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${widget.courseTitle} • Ji\'a ${widget.lesson.monthNumber}',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary(context),
              ),
            ),
          ],
        ),
        actions: [
          // Bookmark button
          IconButton(
            tooltip: 'Mallatteessi (Bookmark)',
            onPressed: _toggleBookmark,
            icon: Icon(
              _isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: _isBookmarked
                  ? AppColors.accentGold
                  : AppColors.textSecondary(context),
            ),
          ),
          // Download action
          IconButton(
            tooltip: 'Buusi (Download Text)',
            onPressed: _downloadText,
            icon: downloadStatus == DownloadStatus.downloaded
                ? Icon(
                    Icons.download_done_rounded,
                    color: AppColors.primary,
                  )
                : Icon(
                    Icons.download_rounded,
                    color: AppColors.textSecondary(context),
                  ),
          ),
          // Font control button
          IconButton(
            tooltip: 'Guddina Barreeffamaa',
            onPressed: _showFontControlsModal,
            icon: Icon(
              Icons.format_size_rounded,
              color: AppColors.textPrimary(context),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Reading progress & font size indicator bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: const Color(0xFFF1F5F9),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.article_rounded,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Barreeffama Darsii',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Quick font size steppers
                  InkWell(
                    onTap: () => _adjustFontSize(-1.5),
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      child: Text(
                        'A-',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 4),
                  Text(
                    '${_baseFontSize.toInt()} pt',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary(context),
                    ),
                  ),
                  SizedBox(width: 4),
                  InkWell(
                    onTap: () => _adjustFontSize(1.5),
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      child: Text(
                        'A+',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.lesson.textBlocks.isNotEmpty)
                      ...widget.lesson.textBlocks.map(_buildBlockItem)
                    else if (widget.lesson.contentText != null &&
                        widget.lesson.contentText!.isNotEmpty)
                      _buildFallbackText(widget.lesson.contentText!)
                    else
                      _buildFallbackEmpty(),

                    const SizedBox(height: 32),

                    // Completion reminder card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? const Color(0xFFEDFDF2)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isCompleted
                              ? const Color(0xFF86EFAC)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.check_circle_outline_rounded,
                            color: isCompleted
                                ? AppColors.primary
                                : AppColors.textSecondary(context),
                            size: 26,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isCompleted ? 'Barumsa kana xumurtaniittu!' : 'Barreeffama kana dubbistee xumurteettaa?',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: isCompleted
                                        ? AppColors.primary
                                        : AppColors.textPrimary(context),
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  isCompleted
                                      ? 'Sadarkaan barumsa keessanii galmaa\'eera.'
                                      : 'Xumura darsii irratti mallattoo xumuraa tuqi.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockItem(ContentBlockModel block) {
    switch (block.type) {
      case ContentBlockType.heading:
        return Container(
          margin: const EdgeInsets.only(top: 14, bottom: 10),
          padding: const EdgeInsets.only(left: 12),
          decoration: const BoxDecoration(
            border: Border(
              left: BorderSide(color: AppColors.accentGold, width: 4),
            ),
          ),
          child: Text(
            block.text,
            style: TextStyle(
              fontSize: _baseFontSize * 1.25,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
              height: 1.3,
            ),
          ),
        );

      case ContentBlockType.afaanOromooParagraph:
      case ContentBlockType.translationOrExplanation:
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            block.text,
            style: TextStyle(
              fontSize: _baseFontSize,
              height: 1.7,
              color: AppColors.textPrimary(context),
              letterSpacing: 0.15,
            ),
          ),
        );

      case ContentBlockType.arabicRtlParagraph:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF7FDF9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD1FAE5), width: 1.2),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              block.text,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'Amiri', // Graceful fallback
                fontSize: _baseFontSize * 1.3,
                height: 2.1,
                color: const Color(0xFF064E3B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );

      case ContentBlockType.arabicHighlightedQuotation:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceBg(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              block.text,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: _baseFontSize * 1.25,
                height: 2.0,
                color: const Color(0xFF78350F),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );

      case ContentBlockType.quranReference:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceBg(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF86EFAC), width: 1.3),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      block.sourceName ?? 'Qur\'aana Qulqulluu',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  if (block.pageOrReference != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg(context),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: Text(
                        'Aayata ${block.pageOrReference}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (block.arabicText != null)
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    block.arabicText!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: _baseFontSize * 1.35,
                      height: 2.2,
                      color: const Color(0xFF065F46),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              const Divider(height: 20, color: Color(0xFFD1FAE5)),
              if (block.translationText != null || block.text.isNotEmpty)
                Text(
                  block.translationText ?? block.text,
                  style: TextStyle(
                    fontSize: _baseFontSize * 0.95,
                    height: 1.6,
                    color: AppColors.textPrimary(context),
                    fontStyle: FontStyle.italic,
                  ),
                ),
            ],
          ),
        );

      case ContentBlockType.hadithReference:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFDE68A), width: 1.3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.accentGold.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.auto_stories_rounded,
                      size: 16,
                      color: Color(0xFF92400E),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Hadiisa Nabiyyii (SAW) • ${block.sourceName ?? "Sahih"}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (block.arabicText != null)
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    block.arabicText!,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: _baseFontSize * 1.3,
                      height: 2.1,
                      color: const Color(0xFF78350F),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              SizedBox(height: 10),
              if (block.translationText != null || block.text.isNotEmpty)
                Text(
                  block.translationText ?? block.text,
                  style: TextStyle(
                    fontSize: _baseFontSize * 0.95,
                    height: 1.6,
                    color: AppColors.textPrimary(context),
                  ),
                ),
              if (block.pageOrReference != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Madda: ${block.pageOrReference}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFB45309),
                  ),
                ),
              ],
            ],
          ),
        );

      case ContentBlockType.bulletList:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: block.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 6, right: 10),
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(
                          fontSize: _baseFontSize,
                          height: 1.6,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );

      case ContentBlockType.numberedList:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: block.items.asMap().entries.map((entry) {
              final idx = entry.key + 1;
              final item = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(right: 10, top: 2),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '$idx',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(
                          fontSize: _baseFontSize,
                          height: 1.6,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );

      case ContentBlockType.bookSourceReference:
        return Container(
          margin: const EdgeInsets.only(top: 16, bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surfaceBg(context),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.bookmark_outline_rounded,
                size: 16,
                color: AppColors.textSecondary(context),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${block.sourceName ?? block.text} ${block.pageOrReference != null ? "• ${block.pageOrReference}" : ""}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary(context),
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildFallbackText(String content) {
    return Text(
      content,
      style: TextStyle(
        fontSize: _baseFontSize,
        height: 1.75,
        color: AppColors.textPrimary(context),
      ),
    );
  }

  Widget _buildFallbackEmpty() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.menu_book_rounded, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'Barreeffamni darsii kanaa yeroo dhiyootti fe\'ama.',
              style: TextStyle(color: AppColors.textSecondary(context)),
            ),
          ],
        ),
      ),
    );
  }

  void _showFontControlsModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Guddina Barreeffamaa',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          _resetFontSize();
                          setModalState(() {});
                        },
                        child: const Text('Haaromsi (Reset)'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        onPressed: () {
                          _adjustFontSize(-1.5);
                          setModalState(() {});
                        },
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      const SizedBox(width: 24),
                      Text(
                        '${_baseFontSize.toInt()} pt',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 24),
                      IconButton.filledTonal(
                        onPressed: () {
                          _adjustFontSize(1.5);
                          setModalState(() {});
                        },
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
