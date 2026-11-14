import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/lesson_model.dart';
import '../services/download_service.dart';

enum ReadingTheme { light, sepia, dark }

class PdfReaderScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;
  final LessonModel lesson;

  const PdfReaderScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
    required this.lesson,
  });

  @override
  State<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends State<PdfReaderScreen> {
  int _currentPage = 1;
  late final int _totalPages;
  double _scale = 1.0;
  final TransformationController _transformController =
      TransformationController();
  late final DownloadService _downloadService;
  ReadingTheme _theme = ReadingTheme.light;

  @override
  void initState() {
    super.initState();
    _totalPages = widget.lesson.pdfPageCount ?? 4;
    _downloadService = DownloadService();
    _restoreReadingPosition();
  }

  Future<void> _restoreReadingPosition() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedPage = prefs.getInt('last_read_page_${widget.lesson.id}');
      final savedThemeIndex = prefs.getInt('pdf_reader_theme') ?? 0;

      if (mounted) {
        setState(() {
          _theme = ReadingTheme.values[savedThemeIndex.clamp(0, 2)];
          if (savedPage != null && savedPage > 1 && savedPage <= _totalPages) {
            _currentPage = savedPage;
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _saveReadingPosition(int page) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('last_read_page_${widget.lesson.id}', page);
    } catch (_) {}
  }

  Future<void> _setTheme(ReadingTheme theme) async {
    setState(() => _theme = theme);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('pdf_reader_theme', theme.index);
    } catch (_) {}
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _downloadPdf() async {
    final status = _downloadService.getStatus(widget.lesson.id, 'pdf');
    if (status == DownloadStatus.downloaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Faayilli PDF kun duraan buufameera (Downloaded).'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('PDF buusuun jalqabameera...'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );

    await _downloadService.startDownload(
      lessonId: widget.lesson.id,
      resourceType: 'pdf',
      title: widget.lesson.title,
      authorizedByBackend: widget.lesson.isAuthorized,
      url: widget.lesson.pdfUrl,
      courseTitle: widget.courseTitle,
      fileSize: widget.lesson.pdfFileSize ?? '2.4 MB',
    );
    if (mounted) setState(() {});
  }

  void _zoomIn() {
    setState(() {
      _scale = (_scale + 0.2).clamp(0.8, 2.5);
      _transformController.value = Matrix4.identity()..scale(_scale);
    });
  }

  void _zoomOut() {
    setState(() {
      _scale = (_scale - 0.2).clamp(0.8, 2.5);
      _transformController.value = Matrix4.identity()..scale(_scale);
    });
  }

  void _resetZoom() {
    setState(() {
      _scale = 1.0;
      _transformController.value = Matrix4.identity();
    });
  }

  void _showJumpToPageDialog(AppLocalizations loc) {
    int target = _currentPage;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('jumpToPage')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Fuula 1 hanga $_totalPages filadhu:'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_totalPages, (i) {
                final pageNum = i + 1;
                final isCurrent = pageNum == _currentPage;
                return ChoiceChip(
                  label: Text('$pageNum'),
                  selected: isCurrent,
                  selectedColor: AppColors.primary,
                  onSelected: (_) {
                    setState(() {
                      _currentPage = pageNum;
                      _resetZoom();
                    });
                    _saveReadingPosition(_currentPage);
                    Navigator.of(ctx).pop();
                  },
                );
              }),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('cancelBtn')),
          ),
        ],
      ),
    );
  }

  void _showThemeSelectorSheet(AppLocalizations loc) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1E293B),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.translate('readingTheme'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _buildThemeCard(
                    theme: ReadingTheme.light,
                    title: loc.translate('lightTheme'),
                    bgColor: Colors.white,
                    textColor: const Color(0xFF0F172A),
                    borderColor: const Color(0xFFCBD5E1),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildThemeCard(
                    theme: ReadingTheme.sepia,
                    title: loc.translate('sepiaTheme'),
                    bgColor: const Color(0xFFFBF0D9),
                    textColor: const Color(0xFF3D2E1E),
                    borderColor: const Color(0xFFE2C99B),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildThemeCard(
                    theme: ReadingTheme.dark,
                    title: loc.translate('darkTheme'),
                    bgColor: const Color(0xFF1E293B),
                    textColor: Colors.white,
                    borderColor: const Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeCard({
    required ReadingTheme theme,
    required String title,
    required Color bgColor,
    required Color textColor,
    required Color borderColor,
  }) {
    final isSelected = _theme == theme;
    return GestureDetector(
      onTap: () {
        _setTheme(theme);
        Navigator.of(context).pop();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.gold : borderColor,
            width: isSelected ? 2.5 : 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Aa',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final downloadStatus = _downloadService.getStatus(widget.lesson.id, 'pdf');
    final isOffline = downloadStatus == DownloadStatus.downloaded;
    final loc = AppLocalizations.of(context);

    // Dynamic colors based on ReadingTheme
    final Color scaffoldBg = _theme == ReadingTheme.sepia
        ? const Color(0xFF2C2317)
        : _theme == ReadingTheme.dark
        ? const Color(0xFF0F172A)
        : const Color(0xFF334155);

    final Color paperBg = _theme == ReadingTheme.sepia
        ? const Color(0xFFFBF0D9)
        : _theme == ReadingTheme.dark
        ? const Color(0xFF1E293B)
        : Colors.white;

    final Color textColor = _theme == ReadingTheme.sepia
        ? const Color(0xFF3D2E1E)
        : _theme == ReadingTheme.dark
        ? const Color(0xFFE2E8F0)
        : AppColors.textPrimaryLight;

    final Color arabicColor = _theme == ReadingTheme.sepia
        ? const Color(0xFF1E3A2B)
        : _theme == ReadingTheme.dark
        ? const Color(0xFF6EE7B7)
        : const Color(0xFF065F46);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.lesson.title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${widget.courseTitle} • PDF (${widget.lesson.pdfFileSize ?? "2.4 MB"})',
              style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
        actions: [
          // Theme Switcher Button
          IconButton(
            tooltip: loc.translate('readingTheme'),
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => _showThemeSelectorSheet(loc),
          ),
          // Zoom controls
          IconButton(
            tooltip: 'Xiqqeessi (Zoom out)',
            icon: const Icon(Icons.zoom_out_rounded),
            onPressed: _zoomOut,
          ),
          IconButton(
            tooltip: 'Guddisi (Zoom in)',
            icon: const Icon(Icons.zoom_in_rounded),
            onPressed: _zoomIn,
          ),
          // Download PDF button
          IconButton(
            tooltip: 'PDF Buusi',
            icon: isOffline
                ? const Icon(
                    Icons.download_done_rounded,
                    color: AppColors.emeraldGreen,
                  )
                : const Icon(Icons.download_rounded),
            onPressed: _downloadPdf,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top page banner & status
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: const Color(0xFF0F172A),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.rubyRed.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.rubyRed.withOpacity(0.4),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.picture_as_pdf_rounded,
                          size: 14,
                          color: Color(0xFFFCA5A5),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Kitaaba / PDF',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isOffline) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF064E3B),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.offline_pin_rounded,
                            size: 12,
                            color: Color(0xFF6EE7B7),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'OFFLINE',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6EE7B7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Spacer(),
                  // Page indicator (Tap to Jump)
                  GestureDetector(
                    onTap: () => _showJumpToPageDialog(loc),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppColors.gold.withOpacity(0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Fuula $_currentPage / $_totalPages',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_drop_down_rounded,
                            color: AppColors.gold,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Interactive Document View
            Expanded(
              child: InteractiveViewer(
                transformationController: _transformController,
                minScale: 0.8,
                maxScale: 2.5,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(
                        maxWidth: 500,
                        minHeight: 600,
                      ),
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: paperBg,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black45,
                            blurRadius: 16,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Document header
                          Center(
                            child: Column(
                              children: [
                                Text(
                                  'MAADDAA HARAASHII SHEEKH ADAM TUULA',
                                  style: TextStyle(
                                    fontSize: 10,
                                    letterSpacing: 1.2,
                                    fontWeight: FontWeight.bold,
                                    color: _theme == ReadingTheme.dark
                                        ? const Color(0xFF94A3B8)
                                        : Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  widget.courseTitle,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.primary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${widget.lesson.title} • Fuula $_currentPage',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _theme == ReadingTheme.dark
                                        ? const Color(0xFFCBD5E1)
                                        : Colors.grey.shade700,
                                  ),
                                ),
                                const Divider(height: 24, thickness: 1.2),
                              ],
                            ),
                          ),

                          // Document body based on page
                          if (_currentPage == 1) ...[
                            Center(
                              child: Text(
                                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: arabicColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Mataduree: Qabxiilee Dirqamaa Amantii Islaamaa',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Beeki — Rabbiin si haa mararfatuu — qabxiilee afur beekuun hunda keenya irratti waajib: Al-Ilm, Al-Amal, Ad-Da\'wah, fi As-Sabr. Kitaabni Usuul Al-Thalaatha bu\'uura amantii kanarratti xiyyeeffata.',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.7,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _theme == ReadingTheme.dark
                                    ? const Color(0xFF064E3B).withOpacity(0.3)
                                    : const Color(0xFFF0FDF4),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _theme == ReadingTheme.dark
                                      ? const Color(0xFF047857)
                                      : const Color(0xFFBBF7D0),
                                ),
                              ),
                              child: Directionality(
                                textDirection: TextDirection.rtl,
                                child: Text(
                                  'اعْلَمْ رَحِمَكَ اللهُ أَنَّهُ يَجِبُ عَلَيْنَا تَعَلُّمُ أَرْبَعِ مَسَائِلَ...',
                                  style: TextStyle(
                                    fontSize: 15,
                                    height: 1.9,
                                    color: arabicColor,
                                  ),
                                ),
                              ),
                            ),
                          ] else if (_currentPage == 2) ...[
                            const Text(
                              'Qabxii 1ffaa: Beekumsa (Al-Ilm)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Beekumsi duraan dursa waan hundaati. Namni osoo hin beekin hojjete faayidaa mannaa miidhaan isaa caala. Ragaan jecha Rabbii olta\'eeti: "Beeki dhugaan gabbartamuu qabu Rabbi malee hin jiru, dilii keetiifis araarama kadhadhu" (Suuraa Muhammad: 19).',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.7,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Ulaagaalee beekumsa amantii:',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '1. Rabbii kee beekuu maqaalee fi sifaata Isaatiin.\n2. Nabiyyii kee (SAW) beekuu fi amantii isaa hordofuu.\n3. Diin Islaamaa ragaadhaan barachuu.',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.7,
                                color: textColor,
                              ),
                            ),
                          ] else ...[
                            Text(
                              'Kutaa $_currentPage: Itti Fufa Darsii',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Darsiin kun qabiyyee bal\'aa qaba. Kitaaba guutuu qulqullinaan dubbisuuf fi dabalataan offline akka isiniif ta\'uuf faayila kana buufachuu (download) dandeessu.',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.7,
                                color: textColor,
                              ),
                            ),
                          ],

                          const SizedBox(height: 30),
                          const Divider(),
                          // Page footer
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Fuula $_currentPage / $_totalPages',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: _theme == ReadingTheme.dark
                                      ? const Color(0xFF64748B)
                                      : Colors.grey.shade500,
                                ),
                              ),
                              Text(
                                'Maaddaa Haraashii • Kitaaba PDF',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: _theme == ReadingTheme.dark
                                      ? const Color(0xFF64748B)
                                      : Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Navigation Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: const Color(0xFF1E293B),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF334155),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: _currentPage > 1
                        ? () {
                            setState(() => _currentPage--);
                            _resetZoom();
                            _saveReadingPosition(_currentPage);
                          }
                        : null,
                    icon: const Icon(Icons.arrow_back_ios_rounded, size: 14),
                    label: const Text('Duraa'),
                  ),
                  TextButton.icon(
                    onPressed: _resetZoom,
                    icon: const Icon(Icons.restart_alt_rounded, size: 16),
                    label: const Text('Reset Zoom'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white70,
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: _currentPage < _totalPages
                        ? () {
                            setState(() => _currentPage++);
                            _resetZoom();
                            _saveReadingPosition(_currentPage);
                          }
                        : null,
                    label: const Text('Itti Aanu'),
                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
