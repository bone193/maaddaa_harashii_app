import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../audio_player_screen.dart';
import '../../providers/audio_player_provider.dart';

class MiniAudioPlayerBar extends StatelessWidget {
  const MiniAudioPlayerBar({super.key});

  @override
  Widget build(BuildContext context) {
    AudioPlayerProvider? audio;
    try {
      audio = Provider.of<AudioPlayerProvider>(context, listen: true);
    } catch (_) {
      audio = null;
    }

    if (audio == null || !audio.isMiniPlayerVisible || audio.currentLesson == null) {
      return const SizedBox.shrink();
    }

    final audioProv = audio;
    final lesson = audioProv.currentLesson!;
    final loc = AppLocalizations.of(context);

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF064E3B), // Deep Islamic emerald green
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Slim Gold Progress Line
            LinearProgressIndicator(
              value: audioProv.progressPercent,
              minHeight: 2.5,
              backgroundColor: const Color(0xFF042F2E),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
            ),

            // Main Bar Content
            InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AudioPlayerScreen(
                      courseId: audioProv.currentCourseId ?? '',
                      courseTitle: audioProv.currentCourseTitle ?? '',
                      instructor: audioProv.currentInstructor ?? '',
                      lesson: lesson,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    // Leading Animated Vinyl / Speaker Icon
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF042F2E),
                        border: Border.all(color: AppColors.gold, width: 1.2),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            audioProv.isPlaying
                                ? Icons.graphic_eq_rounded
                                : Icons.music_note_rounded,
                            color: AppColors.gold,
                            size: 20,
                          ),
                          if (audioProv.isOffline)
                            Positioned(
                              right: 2,
                              bottom: 2,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Lesson Title & Progress Timestamp
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            lesson.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              if (audioProv.isOffline) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 1),
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF065F46),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'OFFLINE',
                                    style: TextStyle(
                                      color: Color(0xFF6EE7B7),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                              Text(
                                '${audioProv.formatTime(audioProv.currentSeconds)} / ${audioProv.formatTime(audioProv.totalSeconds)}',
                                style: const TextStyle(
                                  color: Color(0xFF99F6E4),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (audioProv.sleepTimerRemainingSeconds != null) ...[
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.bedtime_rounded,
                                  color: AppColors.gold,
                                  size: 11,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  audioProv.formatTime(audioProv
                                      .sleepTimerRemainingSeconds!
                                      .toDouble()),
                                  style: const TextStyle(
                                    color: AppColors.gold,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Skip 10s Backward
                    IconButton(
                      icon: const Icon(Icons.replay_10_rounded),
                      color: Colors.white70,
                      iconSize: 22,
                      tooltip: '-10s',
                      onPressed: () => audioProv.skipBackward(),
                    ),

                    // Play / Pause Circle
                    GestureDetector(
                      onTap: () => audioProv.togglePlayPause(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: AppColors.gold,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          audioProv.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: const Color(0xFF064E3B),
                          size: 22,
                        ),
                      ),
                    ),

                    // Skip 10s Forward
                    IconButton(
                      icon: const Icon(Icons.forward_10_rounded),
                      color: Colors.white70,
                      iconSize: 22,
                      tooltip: '+10s',
                      onPressed: () => audioProv.skipForward(),
                    ),

                    // Close Mini Player
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      color: Colors.white54,
                      iconSize: 18,
                      tooltip: loc.translate('close'),
                      onPressed: () => audioProv.closeMiniPlayer(),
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
}
