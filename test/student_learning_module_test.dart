import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/models/content_block_model.dart';
import 'package:maaddaa_harashii_app/core/models/lesson_model.dart';
import 'package:maaddaa_harashii_app/core/models/student_note_model.dart';
import 'package:maaddaa_harashii_app/core/models/student_progress_model.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/presentation/lesson_details_screen.dart';
import 'package:maaddaa_harashii_app/features/courses/presentation/monthly_curriculum_screen.dart';
import 'package:maaddaa_harashii_app/features/courses/presentation/text_reader_screen.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/courses_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/services/academic_service.dart';
import 'package:maaddaa_harashii_app/features/courses/services/download_service.dart';
import 'package:maaddaa_harashii_app/features/courses/services/learning_service.dart';
import 'package:provider/provider.dart';
import 'test_bootstrap.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  enableDemoFixturesForTest();

  group('STUDENT LEARNING MODULE (v1.0) - MODEL & SERVICE TESTS', () {
    test(
      'ContentBlockModel supports all required Islamic structured block types',
      () {
        final heading = ContentBlockModel.heading('Seensa');
        expect(heading.type, ContentBlockType.heading);
        expect(heading.text, 'Seensa');

        final oromo = ContentBlockModel.afaanOromoo(
          'Beekumsa barachuun dirqama.',
        );
        expect(oromo.type, ContentBlockType.afaanOromooParagraph);

        final arabic = ContentBlockModel.arabicRtl('اعْلَمْ رَحِمَكَ اللهُ');
        expect(arabic.type, ContentBlockType.arabicRtlParagraph);
        expect(arabic.arabicText, 'اعْلَمْ رَحِمَكَ اللهُ');

        final quran = ContentBlockModel.quranReference(
          surahName: 'Suurat Al-Asr',
          ayahNumber: '1-3',
          arabicAyah: 'وَالْعَصْرِ...',
          translation: 'Yeroon kakadha...',
        );
        expect(quran.type, ContentBlockType.quranReference);
        expect(quran.sourceName, 'Suurat Al-Asr');
        expect(quran.pageOrReference, '1-3');

        final hadith = ContentBlockModel.hadithReference(
          narrator: 'Mu\'aawiyaa (RA)',
          hadithArabic: 'مَنْ يُرِدِ اللَّهُ بِهِ خَيْرًا...',
          hadithTranslation: 'Namni Rabbiin khayrii fedheef...',
          referenceBook: 'Sahih Al-Bukhari',
        );
        expect(hadith.type, ContentBlockType.hadithReference);
        expect(hadith.sourceName, 'Mu\'aawiyaa (RA)');
        expect(hadith.pageOrReference, 'Sahih Al-Bukhari');

        final bullets = ContentBlockModel.bulletList(['Qabxii 1', 'Qabxii 2']);
        expect(bullets.type, ContentBlockType.bulletList);
        expect(bullets.items.length, 2);

        final book = ContentBlockModel.bookSource(
          bookTitle: 'Usuul As-Salaasah',
          author: 'Sheikh Muhammad',
          editionOrPage: 'Fuula 3',
        );
        expect(book.type, ContentBlockType.bookSourceReference);
        expect(book.pageOrReference, 'Fuula 3');
      },
    );

    test('StudentNoteModel serialization and updates work properly', () {
      final now = DateTime.now();
      final note = StudentNoteModel(
        id: 'n_01',
        studentId: 's_01',
        courseId: 'c_01',
        monthNumber: 1,
        lessonId: 'l_01_1',
        noteText: 'Yaadannoo koo darsii 1ffaa irratti',
        updatedAt: now,
      );

      final json = note.toJson();
      expect(json['student_id'], 's_01');
      expect(json['note_text'], 'Yaadannoo koo darsii 1ffaa irratti');

      final restored = StudentNoteModel.fromJson(json);
      expect(restored.id, 'n_01');
      expect(restored.studentId, 's_01');
      expect(restored.noteText, note.noteText);
    });

    test(
      'StudentLessonProgressModel tracks completion, position, and bookmarks',
      () {
        final progress = StudentLessonProgressModel(
          studentId: 's_10',
          courseId: 'c_10',
          lessonId: 'l_10_1',
          isCompleted: true,
          completedAt: DateTime.now(),
          lastPositionSeconds: 420,
          isBookmarked: true,
        );

        expect(progress.isCompleted, isTrue);
        expect(progress.lastPositionSeconds, 420);
        expect(progress.isBookmarked, isTrue);

        final json = progress.toJson();
        final restored = StudentLessonProgressModel.fromJson(json);
        expect(restored.isCompleted, isTrue);
        expect(restored.lastPositionSeconds, 420);
        expect(restored.isBookmarked, isTrue);
      },
    );

    test('LessonModel correctly detects available multi-resource formats', () {
      final lessonAll = LessonModel(
        id: 'l_test_1',
        courseId: 'c_01',
        title: 'Darsii Qulqulluu',
        description: 'Ibsa',
        lessonNumber: 1,
        duration: '20:00',
        hasText: true,
        hasPdf: true,
        hasAudio: true,
        hasVideo: true,
      );
      expect(lessonAll.hasText, isTrue);
      expect(lessonAll.hasPdf, isTrue);
      expect(lessonAll.hasAudio, isTrue);
      expect(lessonAll.hasVideo, isTrue);

      // Lesson with only Text and Audio
      final lessonPartial = LessonModel(
        id: 'l_test_2',
        courseId: 'c_01',
        title: 'Darsii Text & Audio',
        description: 'Ibsa',
        lessonNumber: 2,
        duration: '15:00',
        hasText: true,
        hasPdf: false,
        hasAudio: true,
        hasVideo: false,
      );
      expect(lessonPartial.hasText, isTrue);
      expect(lessonPartial.hasPdf, isFalse);
      expect(lessonPartial.hasAudio, isTrue);
      expect(lessonPartial.hasVideo, isFalse);
    });

    test(
      'DownloadService handles multi-resource downloads and status reporting',
      () async {
        final downloadService = DownloadService();
        const lessonId = 'l_download_test';

        expect(
          downloadService.getStatus(lessonId, 'audio'),
          DownloadStatus.notDownloaded,
        );

        final downloadFuture = downloadService.startDownload(
          lessonId: lessonId,
          resourceType: 'audio',
          title: 'Sagalee Darsii',
          authorizedByBackend: true,
          url: 'https://example.com/audio.mp3',
        );

        expect(
          downloadService.getStatus(lessonId, 'audio'),
          DownloadStatus.downloading,
        );

        final success = await downloadFuture;
        expect(success, isTrue);
        expect(
          downloadService.getStatus(lessonId, 'audio'),
          DownloadStatus.downloaded,
        );
        expect(downloadService.isDownloaded(lessonId, 'audio'), isTrue);
      },
    );

    test(
      'DownloadService rejects resources without backend authorization',
      () async {
        final downloadService = DownloadService();
        const lessonId = 'l_unauthorized_download_test';

        final success = await downloadService.startDownload(
          lessonId: lessonId,
          resourceType: 'video',
          title: 'Protected video',
          authorizedByBackend: false,
        );

        expect(success, isFalse);
        expect(
          downloadService.getStatus(lessonId, 'video'),
          DownloadStatus.notDownloaded,
        );
      },
    );

    test('Redacting lesson content clears its authorization marker', () {
      final lesson = LessonModel(
        id: 'lesson-authorized',
        courseId: 'course-1',
        title: 'Authorized lesson',
        description: 'Protected content',
        lessonNumber: 1,
        duration: '10:00',
      ).copyWith(isAuthorized: true);

      final redacted = lesson.copyWith(clearProtectedContent: true);
      expect(lesson.isAuthorized, isTrue);
      expect(redacted.isAuthorized, isFalse);
    });

    test('LearningService records progress, positions, bookmarks, and private notes', () async {
      final service = LearningService();
      const studentId = 'student_test_100';
      const courseId = 'course_test_100';
      const lessonId = 'lesson_test_100';

      // 1. Mark completed
      await service.markLessonCompleted(
        studentId: studentId,
        courseId: courseId,
        lessonId: lessonId,
        isCompleted: true,
      );
      final p1 = await service.getLessonProgress(
        studentId: studentId,
        lessonId: lessonId,
      );
      expect(p1?.isCompleted, isTrue);

      // 2. Bookmark
      final bm = await service.toggleBookmark(
        studentId: studentId,
        courseId: courseId,
        lessonId: lessonId,
      );
      expect(bm, isTrue);

      // 3. Save Private Note
      final note = StudentNoteModel(
        id: 'note_100',
        studentId: studentId,
        courseId: courseId,
        monthNumber: 1,
        lessonId: lessonId,
        noteText: 'Yaadannoo qajeelaa darsii kootiif.',
        updatedAt: DateTime.now(),
      );
      await service.saveStudentNote(note);

      final retrieved = await service.getStudentNote(
        studentId: studentId,
        lessonId: lessonId,
      );
      expect(retrieved?.noteText, 'Yaadannoo qajeelaa darsii kootiif.');
    });

    test('AcademicService returns rich demo courses matching Section 20 guidelines', () async {
      final academicService = AcademicService();
      final courses = await academicService.fetchCoursesForAcademicLevel(
        'al_01',
      );

      expect(courses, isNotEmpty);
      final course1 = courses.firstWhere((c) => c.id == 'c_01');
      expect(course1.title, contains('Usuul Al-Thalaatha'));
      expect(course1.lessons, isNotEmpty);

      final lesson1 = course1.lessons.first;
      expect(lesson1.title, contains('[DEMO]'));
      expect(lesson1.hasText, isTrue);
      expect(lesson1.hasAudio, isTrue);
      expect(lesson1.hasPdf, isTrue);
      expect(lesson1.hasVideo, isTrue);
      expect(lesson1.textBlocks, isNotEmpty);
    });
  });

  group('COURSES PROVIDER & NAVIGATION TESTS', () {
    test('CoursesProvider calculates course progress and provides adjacent lessons', () async {
      final provider = CoursesProvider();
      await provider.loadAcademicData(academicLevelId: 'al_01');

      final courses = provider.courses;
      expect(courses, isNotEmpty);
      final course = courses.first;

      const studentId = 'test_student_prog';
      final lesson1 = course.lessons[0];
      final lesson2 = course.lessons[1];

      // Mark lesson 1 completed
      await provider.markLessonCompleted(
        studentId: studentId,
        courseId: course.id,
        lessonId: lesson1.id,
        isCompleted: true,
      );

      expect(provider.isLessonCompleted(lesson1.id), isTrue);
      expect(provider.isLessonCompleted(lesson2.id), isFalse);

      final progress = provider.getCourseProgress(course.id);
      expect(progress, greaterThan(0.0));

      // Navigation: Previous & Next lesson
      final next = provider.getNextLesson(course.id, lesson1.id);
      expect(next?.id, lesson2.id);

      final prev = provider.getPreviousLesson(course.id, lesson2.id);
      expect(prev?.id, lesson1.id);
    });
  });

  group('STUDENT LEARNING MODULE - WIDGET TESTS', () {
    testWidgets(
      'MonthlyCurriculumScreen displays horizontal month tabs and lesson cards',
      (tester) async {
        final academicService = AcademicService();
        final courses = await academicService.fetchCoursesForAcademicLevel(
          'al_01',
        );
        final course = courses.first;

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => CoursesProvider()),
              ChangeNotifierProvider(create: (_) => AuthProvider()),
            ],
            child: MaterialApp(home: MonthlyCurriculumScreen(course: course)),
          ),
        );

        await tester.pumpAndSettle();

        // Verify course title and month selector
        expect(find.text(course.title), findsWidgets);
        expect(find.text('Ji\'a 1'), findsOneWidget);
        expect(find.text('Ji\'a 2'), findsOneWidget);

        // Verify format badges for lesson 1
        expect(find.text('Text'), findsWidgets);
        expect(find.text('Audio'), findsWidgets);
      },
    );

    testWidgets(
      'LessonDetailsScreen displays selectable format cards and completion button',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final academicService = AcademicService();
        final courses = await academicService.fetchCoursesForAcademicLevel(
          'al_01',
        );
        final course = courses.first;
        final lesson1 = course.lessons.first.copyWith(isAuthorized: true);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => CoursesProvider()),
              ChangeNotifierProvider(create: (_) => AuthProvider()),
            ],
            child: MaterialApp(
              home: LessonDetailsScreen(
                courseId: course.id,
                courseTitle: course.title,
                instructor: course.instructor,
                lesson: lesson1,
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Verify selectable resource cards
        expect(find.text('Barreeffama Darsii (Text Reading)'), findsOneWidget);
        expect(find.text('Kitaaba / PDF Darsii'), findsOneWidget);
        expect(find.text('Sagalee Darsii (Audio Lecture)'), findsOneWidget);
        expect(find.text('Viidiyoo Darsii (Video Lecture)'), findsOneWidget);

        // Verify Action buttons: Completion, Ask a Question, Notes
        expect(find.text('Xumureera ✓'), findsOneWidget);
        expect(
          find.text('Barumsa kana irratti gaaffii qabduu?'),
          findsOneWidget,
        );
        expect(find.text('Yaadannoo Koo (My Private Notes)'), findsOneWidget);

        // Tap Mark as completed
        await tester.tap(find.text('Xumureera ✓'));
        await tester.pumpAndSettle();

        expect(find.text('Deebisi'), findsOneWidget);
      },
    );

    testWidgets(
      'TextReaderScreen renders structured blocks and font size adjustment',
      (tester) async {
        final academicService = AcademicService();
        final courses = await academicService.fetchCoursesForAcademicLevel(
          'al_01',
        );
        final course = courses.first;
        final lesson1 = course.lessons.first;

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => CoursesProvider()),
              ChangeNotifierProvider(create: (_) => AuthProvider()),
            ],
            child: MaterialApp(
              home: TextReaderScreen(
                courseId: course.id,
                courseTitle: course.title,
                // Reader content is opened only after the server-authorized
                // lesson payload has been received.
                lesson: lesson1.copyWith(isAuthorized: true),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Verify structured blocks
        expect(find.text('Barreeffama Darsii'), findsOneWidget);
        expect(find.text('Bismillaahir Rahmaanir Rahiim'), findsOneWidget);
        expect(find.textContaining('Suurat Al-Asr'), findsOneWidget);
        expect(
          find.textContaining('Kitaaba Usuul As-Salaasah'),
          findsOneWidget,
        );

        // Verify font steppers
        expect(find.text('A-'), findsOneWidget);
        expect(find.text('A+'), findsOneWidget);
      },
    );
  });
}
