import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/lesson_model.dart';
import 'audio_player_screen.dart';
import 'pdf_reader_screen.dart';
import '../providers/audio_player_provider.dart';
import '../services/download_service.dart';

class OfflineDownloadsScreen extends StatefulWidget {
  const OfflineDownloadsScreen({super.key});

  @override
  State<OfflineDownloadsScreen> createState() => _OfflineDownloadsScreenState();
}

class _OfflineDownloadsScreenState extends State<OfflineDownloadsScreen> {
  String _selectedFilter = 'all'; // all, audio, pdf

  @override
  Widget build(BuildContext context) {
    final downloadService = DownloadService();
    final loc = AppLocalizations.of(context);
    final audioProv = context.watch<AudioPlayerProvider>();

    return AnimatedBuilder(
      animation: downloadService,
      builder: (context, _) {
        final allDownloads = downloadService.downloadedItems;
        final filteredDownloads = allDownloads.where((item) {
          if (_selectedFilter == 'audio') return item.resourceType == 'audio';
          if (_selectedFilter == 'pdf') return item.resourceType == 'pdf';
          return true;
        }).toList();

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            title: Text(
              loc.translate('offlineLibrary'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            actions: [
              if (allDownloads.isNotEmpty)
                IconButton(
                  tooltip: loc.translate('clearAllDownloads'),
                  icon: const Icon(Icons.delete_sweep_rounded),
                  onPressed: () => _confirmClearAll(context, downloadService, loc),
                ),
            ],
          ),
          body: Column(
            children: [
              // Top Storage Overview Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: const Border(
                    bottom: BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.cloud_done_rounded,
                        color: AppColors.emeraldGreen,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc.translate('offlineAvailable'),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${allDownloads.length} ${loc.translate('downloadedItems')} • ${downloadService.formattedTotalStorageUsed}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondaryLight,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Filter Chips
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    _buildFilterChip('all', loc.translate('allFilter'), allDownloads.length),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      'audio',
                      'Audio',
                      allDownloads.where((i) => i.resourceType == 'audio').length,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      'pdf',
                      'PDF / Kitaaba',
                      allDownloads.where((i) => i.resourceType == 'pdf').length,
                    ),
                  ],
                ),
              ),

              // Downloads List or Empty State
              Expanded(
                child: filteredDownloads.isEmpty
                    ? _buildEmptyState(loc)
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: filteredDownloads.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = filteredDownloads[index];
                          final isAudio = item.resourceType == 'audio';

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              leading: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: isAudio
                                      ? AppColors.sapphireBg
                                      : AppColors.rubyBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  isAudio
                                      ? Icons.audiotrack_rounded
                                      : Icons.picture_as_pdf_rounded,
                                  color: isAudio
                                      ? AppColors.sapphireBlue
                                      : AppColors.rubyRed,
                                  size: 22,
                                ),
                              ),
                              title: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimaryLight,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        item.resourceType.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF475569),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      item.fileSize ?? '2.4 MB',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Open / Play Button
                                  IconButton(
                                    icon: Icon(
                                      isAudio
                                          ? Icons.play_circle_fill_rounded
                                          : Icons.chrome_reader_mode_rounded,
                                      color: AppColors.primary,
                                      size: 28,
                                    ),
                                    onPressed: () => _openDownloadedResource(
                                      context,
                                      item,
                                      audioProv,
                                    ),
                                  ),
                                  // Remove download
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: Color(0xFF94A3B8),
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      downloadService.removeDownload(
                                        item.lessonId,
                                        item.resourceType,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(String filterKey, String label, int count) {
    final isSelected = _selectedFilter == filterKey;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = filterKey),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFFCBD5E1),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.25)
                    : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : const Color(0xFF475569),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations loc) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.file_download_off_rounded,
                size: 48,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              loc.translate('noDownloadsYet'),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              loc.translate('noDownloadsDesc'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryLight,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDownloadedResource(
    BuildContext context,
    DownloadItem item,
    AudioPlayerProvider audioProv,
  ) {
    // Construct lesson model for offline opening
    final lesson = LessonModel(
      id: item.lessonId,
      courseId: 'downloaded',
      title: item.title,
      description: 'Darsii buufame (Offline lesson)',
      lessonNumber: 1,
      duration: '28:40',
      hasAudio: item.resourceType == 'audio',
      hasPdf: item.resourceType == 'pdf',
      hasText: true,
      audioStorageUrl: item.localPath,
      pdfStorageUrl: item.localPath,
    );

    if (item.resourceType == 'audio') {
      audioProv.playLesson(
        lesson: lesson,
        courseId: 'downloaded',
        courseTitle: item.courseTitle ?? 'Darsii Sarara Malee',
        instructor: item.instructor ?? 'Sheekh Adam Tuulaa',
      );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AudioPlayerScreen(
            courseId: 'downloaded',
            courseTitle: item.courseTitle ?? 'Darsii Sarara Malee',
            instructor: item.instructor ?? 'Sheekh Adam Tuulaa',
            lesson: lesson,
          ),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PdfReaderScreen(
            courseId: 'downloaded',
            courseTitle: item.courseTitle ?? 'Kitaaba Sarara Malee',
            lesson: lesson,
          ),
        ),
      );
    }
  }

  void _confirmClearAll(
    BuildContext context,
    DownloadService service,
    AppLocalizations loc,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('clearAllDownloads')),
        content: Text(loc.translate('clearAllDownloadsConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('cancelBtn')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.rubyRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await service.clearAllDownloads();
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(loc.translate('clearBtn')),
          ),
        ],
      ),
    );
  }
}
