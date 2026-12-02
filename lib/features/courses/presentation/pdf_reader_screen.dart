import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/widgets/auth_required_dialog.dart';
import '../../../core/widgets/protected_content_gate.dart';
import '../../auth/providers/auth_provider.dart';

import 'package:provider/provider.dart';

import '../services/academic_service.dart';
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
  final PdfViewerController _pdfController = PdfViewerController();
  late final DownloadService _downloadService;
  late final bool _useFixturePreview;
  int _currentPage = 1;
  late int _totalPages;
  ReadingTheme _theme = ReadingTheme.light;
  String? _mediaUrl;
  String? _mediaError;
  bool _isLoadingMedia = true;

  @override
  void initState() {
    super.initState();
    _downloadService = DownloadService();
    _useFixturePreview =
        SupabaseConfig.demoDataEnabled && !SupabaseConfig.isBackendReady;
    _totalPages = widget.lesson.pdfPageCount ?? 1;
    if (_useFixturePreview) {
      _isLoadingMedia = false;
    } else {
      _resolvePdf();
    }
  }

  Future<bool> _requireAuthenticated() async {
    if (_useFixturePreview) return true;
    if (!context.read<AuthProvider>().isVisitor) return true;
    await AuthRequiredDialog.show(context);
    return false;
  }

  Future<void> _resolvePdf() async {
    final url = await AcademicService().getAuthorizedLessonMediaUrl(
      widget.lesson,
    );
    if (!mounted) return;
    setState(() {
      _mediaUrl = url;
      _isLoadingMedia = false;
      _mediaError = url == null || url.isEmpty
          ? 'Faayilli PDF dhugaa lesson kanaaf hin argamne.'
          : null;
    });
  }

  Future<void> _downloadPdf() async {
    if (!await _requireAuthenticated()) return;
    final status = _downloadService.getStatus(widget.lesson.id, 'pdf');
    if (status == DownloadStatus.downloaded) return;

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
      ),
    );
    setState(() {});
  }

  void _zoomIn() {
    if (_useFixturePreview) return;
    _pdfController.zoomLevel = (_pdfController.zoomLevel + 0.2).clamp(1.0, 3.0);
  }

  void _zoomOut() {
    if (_useFixturePreview) return;
    _pdfController.zoomLevel = (_pdfController.zoomLevel - 0.2).clamp(1.0, 3.0);
  }

  void _showJumpToPageDialog(AppLocalizations loc) {
    if (!_useFixturePreview) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(loc.translate('jumpToPage')),
          content: const Text('Fuula filachuuf menuun PDF fayyadami.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(loc.translate('close')),
            ),
          ],
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('jumpToPage')),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(_totalPages, (index) {
            final page = index + 1;
            return ChoiceChip(
              label: Text('$page'),
              selected: page == _currentPage,
              onSelected: (_) {
                setState(() => _currentPage = page);
                Navigator.of(ctx).pop();
              },
            );
          }),
        ),
      ),
    );
  }

  Widget _buildFixturePreview() {
    final isDark = _theme == ReadingTheme.dark;
    final paper = _theme == ReadingTheme.sepia
        ? const Color(0xFFFBF0D9)
        : isDark
        ? const Color(0xFF1E293B)
        : Colors.white;
    final textColor = _theme == ReadingTheme.sepia
        ? const Color(0xFF3D2E1E)
        : isDark
        ? const Color(0xFFE2E8F0)
        : const Color(0xFF1E293B);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, minHeight: 600),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: paper,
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
            Text(
              'MAADDAA HARAASHII SHEEKH ADAM TUULA',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: textColor),
            ),
            const SizedBox(height: 12),
            Text(
              '${widget.lesson.title} • Fuula $_currentPage',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            const Divider(height: 28),
            Text(
              'Bismillaahir Rahmaanir Rahiim.\n\nKun qormaata UI qofaaf fayyadu dha; production keessatti PDF kun hin mul\'atu. Faayila dhugaa server irraa yoo jiraate, PDF viewer dhugaa keessatti banama.',
              style: TextStyle(color: textColor, height: 1.7),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActualPdf() {
    return SfPdfViewer.network(
      _mediaUrl!,
      controller: _pdfController,
      onPageChanged: (details) {
        if (mounted) setState(() => _currentPage = details.newPageNumber);
      },
      onDocumentLoaded: (details) {
        if (mounted) {
          setState(() => _totalPages = details.document.pages.count);
        }
      },
      onDocumentLoadFailed: (_) {
        if (mounted) {
          setState(() => _mediaError = 'PDF faayila banuun hin milkoofne.');
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.lesson.isAuthorized) {
      return ProtectedContentGate(lessonTitle: widget.lesson.title);
    }
    if (_isLoadingMedia) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_mediaError != null && !_useFixturePreview) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.lesson.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_mediaError!, textAlign: TextAlign.center),
          ),
        ),
      );
    }

    final loc = AppLocalizations.of(context);
    final isOffline =
        _downloadService.getStatus(widget.lesson.id, 'pdf') ==
        DownloadStatus.downloaded;

    return Scaffold(
      backgroundColor: _theme == ReadingTheme.dark
          ? const Color(0xFF0F172A)
          : const Color(0xFF334155),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        title: Text(
          widget.lesson.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.zoom_out_rounded),
            onPressed: _zoomOut,
          ),
          IconButton(
            icon: const Icon(Icons.zoom_in_rounded),
            onPressed: _zoomIn,
          ),
          IconButton(
            icon: isOffline
                ? const Icon(Icons.download_done_rounded)
                : const Icon(Icons.download_rounded),
            onPressed: _downloadPdf,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: const Color(0xFF0F172A),
              child: Row(
                children: [
                  const Icon(Icons.picture_as_pdf_rounded, color: Colors.white),
                  const SizedBox(width: 8),
                  const Text(
                    'Kitaaba / PDF',
                    style: TextStyle(color: Colors.white),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _showJumpToPageDialog(loc),
                    child: Text(
                      'Fuula $_currentPage / $_totalPages',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _useFixturePreview
                  ? _buildFixturePreview()
                  : _buildActualPdf(),
            ),
            if (_useFixturePreview)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _currentPage > 1
                          ? () => setState(() => _currentPage--)
                          : null,
                      child: const Text('Duraa'),
                    ),
                    TextButton(
                      onPressed: _currentPage < _totalPages
                          ? () => setState(() => _currentPage++)
                          : null,
                      child: const Text('Itti Aanu'),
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
