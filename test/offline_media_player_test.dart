import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/localization/language_provider.dart';
import 'package:maaddaa_harashii_app/core/config/supabase_config.dart';
import 'package:maaddaa_harashii_app/core/models/lesson_model.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/presentation/offline_downloads_screen.dart';
import 'package:maaddaa_harashii_app/features/courses/presentation/pdf_reader_screen.dart';
import 'package:maaddaa_harashii_app/features/courses/presentation/widgets/mini_audio_player_bar.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/audio_player_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/courses_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/services/download_service.dart';
import 'package:maaddaa_harashii_app/features/courses/services/lesson_media_upload_rules.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final sampleLesson = LessonModel(
    id: 'l_offline_01',
    courseId: 'c_01',
    title: 'Darsii 1: Usuul Al-Thalaatha',
    description: 'Qabxiiwwan bu\'uura amantii',
    lessonNumber: 1,
    duration: '25:30',
    hasText: true,
    hasPdf: true,
    hasAudio: true,
    hasVideo: false,
    audioStorageUrl: 'https://example.com/audio1.mp3',
    pdfStorageUrl: 'https://example.com/book1.pdf',
    pdfPageCount: 5,
    isAuthorized: true,
  );

  Widget createTestApp({required Widget child}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CoursesProvider()),
        ChangeNotifierProvider(create: (_) => AudioPlayerProvider()),
      ],
      child: MaterialApp(
        locale: const Locale('om'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          FallbackMaterialLocalizationsDelegate(),
          FallbackCupertinoLocalizationsDelegate(),
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  group('OFFLINE MEDIA & DOWNLOAD SERVICE TESTS', () {
    test(
      'media upload rules choose exact MIME types and reject mismatches',
      () {
        expect(
          LessonMediaUploadRules.contentTypeForFileName('lecture.PDF'),
          'application/pdf',
        );
        expect(
          LessonMediaUploadRules.contentTypeForFileName('recitation.mp3'),
          'audio/mpeg',
        );
        expect(
          LessonMediaUploadRules.contentTypeForFileName('lesson.mp4'),
          'video/mp4',
        );
        expect(
          LessonMediaUploadRules.fileMatchesType(
            LessonContentType.pdf,
            'lecture.mp3',
          ),
          isFalse,
        );
        expect(
          LessonMediaUploadRules.fileMatchesType(
            LessonContentType.video,
            'lesson.MP4',
          ),
          isTrue,
        );
      },
    );

    test(
      'DownloadItem serializes and deserializes cleanly with all metadata',
      () {
        final now = DateTime.now();
        final item = DownloadItem(
          lessonId: 'l_10',
          resourceType: 'audio',
          title: 'Qur\'an Tafsiir',
          status: DownloadStatus.downloaded,
          progress: 1.0,
          localPath: '/data/downloads/l_10_audio',
          fileSize: '14.5 MB',
          downloadedAt: now,
          courseTitle: 'Tafsiira Qur\'aanaa',
          instructor: 'Sheekh Adam Tuulaa',
        );

        final json = item.toJson();
        expect(json['lessonId'], 'l_10');
        expect(json['resourceType'], 'audio');
        expect(json['status'], 'downloaded');
        expect(json['fileSize'], '14.5 MB');

        final restored = DownloadItem.fromJson(json);
        expect(restored.lessonId, 'l_10');
        expect(restored.status, DownloadStatus.downloaded);
        expect(restored.localPath, '/data/downloads/l_10_audio');
        expect(restored.courseTitle, 'Tafsiira Qur\'aanaa');
      },
    );

    test(
      'DownloadService does not report simulated resources as downloaded',
      () async {
        final service = DownloadService();
        const testId = 'l_test_storage_01';

        expect(service.isDownloaded(testId, 'audio'), isFalse);

        final ok = await service.startDownload();

        expect(ok, isFalse);
        expect(service.isDownloaded(testId, 'audio'), isFalse);
        expect(
          service.getStatus(testId, 'audio'),
          DownloadStatus.notDownloaded,
        );
        expect(service.downloadedCount, 0);
        expect(service.formattedTotalStorageUsed, contains('MB'));

        final missingSource = await service.startDownload();
        expect(missingSource, isFalse);
        expect(service.isDownloaded('l_missing_source', 'audio'), isFalse);

        service.removeDownload(testId, 'audio');
        expect(service.isDownloaded(testId, 'audio'), isFalse);
      },
    );
  });

  group('AUDIO PLAYER PROVIDER & PLAYBACK TESTS', () {
    setUp(() => SupabaseConfig.setDemoDataForTesting(true));
    tearDown(() => SupabaseConfig.setDemoDataForTesting(false));

    test(
      'AudioPlayerProvider loads lesson, parses duration and manages state',
      () async {
        final provider = AudioPlayerProvider();

        await provider.playLesson(
          lesson: sampleLesson,
          courseId: 'c_01',
          courseTitle: 'Usuul Al-Thalaatha',
          instructor: 'Sheekh Adam Tuulaa',
        );

        expect(provider.currentLesson?.id, 'l_offline_01');
        expect(provider.isPlaying, isTrue);
        expect(provider.isMiniPlayerVisible, isTrue);
        expect(provider.totalSeconds, 1530.0); // 25*60 + 30

        // Pause and resume
        provider.pause();
        expect(provider.isPlaying, isFalse);

        provider.resume();
        expect(provider.isPlaying, isTrue);

        // Seek
        provider.seekTo(120.0);
        expect(provider.currentSeconds, 120.0);

        // Skip forward / backward
        provider.skipForward(10);
        expect(provider.currentSeconds, 130.0);

        provider.skipBackward(20);
        expect(provider.currentSeconds, 110.0);

        // Speed change
        provider.setPlaybackSpeed(1.5);
        expect(provider.playbackSpeed, 1.5);

        // Sleep timer
        provider.setSleepTimer(30);
        expect(provider.sleepTimerMinutes, 30);
        expect(provider.sleepTimerRemainingSeconds, 1800);

        provider.cancelSleepTimer();
        expect(provider.sleepTimerMinutes, isNull);

        provider.closeMiniPlayer();
        expect(provider.isMiniPlayerVisible, isFalse);
        expect(provider.isPlaying, isFalse);
      },
    );
  });

  group('WIDGET INTEGRATION TESTS', () {
    testWidgets(
      'MiniAudioPlayerBar renders docked player and triggers controls',
      (tester) async {
        SupabaseConfig.setDemoDataForTesting(true);
        addTearDown(() => SupabaseConfig.setDemoDataForTesting(false));

        final audioProv = AudioPlayerProvider();
        await audioProv.playLesson(
          lesson: sampleLesson,
          courseId: 'c_01',
          courseTitle: 'Usuul Al-Thalaatha',
          instructor: 'Sheekh Adam Tuulaa',
        );

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => LanguageProvider()),
              ChangeNotifierProvider.value(value: audioProv),
            ],
            child: const MaterialApp(
              localizationsDelegates: [
                AppLocalizations.delegate,
                FallbackMaterialLocalizationsDelegate(),
                FallbackCupertinoLocalizationsDelegate(),
              ],
              home: Scaffold(bottomNavigationBar: MiniAudioPlayerBar()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify mini player displays lesson title
        expect(find.text(sampleLesson.title), findsOneWidget);
        // Verify skip buttons exist
        expect(find.byIcon(Icons.replay_10_rounded), findsOneWidget);
        expect(find.byIcon(Icons.forward_10_rounded), findsOneWidget);

        audioProv.closeMiniPlayer();
      },
    );

    testWidgets(
      'PdfReaderScreen supports navigation, zooming, and jump dialog',
      (tester) async {
        SupabaseConfig.setDemoDataForTesting(true);
        addTearDown(() => SupabaseConfig.setDemoDataForTesting(false));

        await tester.pumpWidget(
          createTestApp(
            child: PdfReaderScreen(
              courseId: 'c_01',
              courseTitle: 'Usuul Al-Thalaatha',
              lesson: sampleLesson,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify header and page indicator
        expect(find.textContaining('Fuula 1 / 5'), findsWidgets);

        // Zoom controls
        expect(find.byIcon(Icons.zoom_in_rounded), findsOneWidget);
        expect(find.byIcon(Icons.zoom_out_rounded), findsOneWidget);

        // Next Page button
        await tester.tap(find.text('Itti Aanu'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Fuula 2 / 5'), findsWidgets);

        // Previous Page button
        await tester.tap(find.text('Duraa'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Fuula 1 / 5'), findsWidgets);
      },
    );

    testWidgets(
      'OfflineDownloadsScreen renders storage overview and filter chips',
      (tester) async {
        await tester.pumpWidget(
          createTestApp(child: const OfflineDownloadsScreen()),
        );
        await tester.pumpAndSettle();

        // Check header
        expect(find.textContaining('Offline Downloads'), findsOneWidget);
        // Filter chips
        expect(find.text('Audio'), findsOneWidget);
        expect(find.text('PDF / Kitaaba'), findsOneWidget);
      },
    );

    testWidgets('PdfReaderScreen fails closed without server authorization', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestApp(
          child: PdfReaderScreen(
            courseId: 'c_01',
            courseTitle: 'Usuul Al-Thalaatha',
            lesson: sampleLesson.copyWith(isAuthorized: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
      expect(find.textContaining('Fuula 1 / 5'), findsNothing);
    });
  });
}
