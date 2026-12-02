import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:maaddaa_harashii_app/core/config/supabase_config.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/localization/language_provider.dart';
import 'package:maaddaa_harashii_app/core/models/course_model.dart';
import 'package:maaddaa_harashii_app/core/models/lesson_model.dart';
import 'package:maaddaa_harashii_app/core/models/user_model.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/presentation/admin_content_management_screen.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/courses_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/services/lesson_media_upload_rules.dart';

class _AdminAuthProvider extends AuthProvider {
  @override
  UserModel? get currentUser => UserModel(
    id: 'admin_1',
    fullName: 'Admin',
    phoneNumber: '0922222222',
    role: UserRole.admin,
  );
}

class _StudentAuthProvider extends AuthProvider {
  @override
  UserModel? get currentUser => UserModel(
    id: 'student_1',
    fullName: 'Student',
    phoneNumber: '0911111111',
    role: UserRole.student,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SupabaseConfig.enableDemoDataForTesting());
  tearDown(() => SupabaseConfig.setDemoDataForTesting(false));

  group('Phase 8: Course & Lesson Management Tests', () {
    test('Admin Course CRUD, Archive/Restore, Reorder & Move Level', () async {
      final prov = CoursesProvider();
      await prov.loadAcademicData(isAdmin: true);

      final initialCount = prov.courses.length;
      final newCourse = CourseModel(
        id: 'test_c_1',
        academicLevelId: 'al_01',
        title: 'Fiqhii Haaraa',
        instructor: 'Sheikh Adam',
        description: 'Barnoota Fiqhii',
        academicYear: '2026/2027',
        monthIndex: 1,
        category: 'Fiqhii',
        displayOrder: 99,
      );

      final added = await prov.adminAddCourse(newCourse);
      expect(added, isTrue);
      expect(prov.courses.length, initialCount + 1);

      // Edit course
      final edited = await prov.adminUpdateCourse(
        newCourse.copyWith(title: 'Fiqhii Haaromfame'),
      );
      expect(edited, isTrue);
      expect(prov.getCourseById('test_c_1')?.title, 'Fiqhii Haaromfame');

      // Archive & Restore course
      expect(await prov.adminSetCourseActive('test_c_1', false), isTrue);
      expect(prov.getCourseById('test_c_1')?.isActive, isFalse);
      expect(await prov.adminSetCourseActive('test_c_1', true), isTrue);
      expect(prov.getCourseById('test_c_1')?.isActive, isTrue);

      // Reorder courses inside al_01
      final level1 = prov.courses
          .where((c) => c.academicLevelId == 'al_01')
          .toList();
      final reversed = level1.reversed.toList();
      expect(
        await prov.adminReorderCoursesInLevel('al_01', reversed),
        isTrue,
      );
      final updatedFirst = prov.courses.firstWhere(
        (c) => c.id == reversed.first.id,
      );
      expect(updatedFirst.displayOrder, 1);

      // Move course to al_02 while preserving data
      expect(
        await prov.adminMoveCourseToLevel(
          courseId: 'test_c_1',
          targetLevelId: 'al_02',
        ),
        isTrue,
      );
      expect(prov.getCourseById('test_c_1')?.academicLevelId, 'al_02');

      // Delete course
      expect(await prov.adminDeleteCourse('test_c_1'), isTrue);
      expect(prov.getCourseById('test_c_1'), isNull);
    });

    test('Admin Lesson CRUD, Reorder, Move Course & Bulk Status', () async {
      final prov = CoursesProvider();
      await prov.loadAcademicData(isAdmin: true);

      final parentCourse = prov.courses.first;
      final lessonA = LessonModel(
        id: 'test_l_a',
        courseId: parentCourse.id,
        title: 'Lesson A',
        description: 'Desc A',
        monthNumber: 1,
        lessonNumber: 50,
        contentType: LessonContentType.text,
        contentText: 'Content A',
        duration: '10:00',
        publicationStatus: PublicationStatus.draft,
        accessLevel: LessonAccessLevel.publicFree,
      );
      final lessonB = LessonModel(
        id: 'test_l_b',
        courseId: parentCourse.id,
        title: 'Lesson B',
        description: 'Desc B',
        monthNumber: 1,
        lessonNumber: 51,
        contentType: LessonContentType.text,
        contentText: 'Content B',
        duration: '15:00',
        publicationStatus: PublicationStatus.draft,
        accessLevel: LessonAccessLevel.subscriptionRequired,
      );

      expect(await prov.adminCreateLesson(lessonA), 'test_l_a');
      expect(await prov.adminCreateLesson(lessonB), 'test_l_b');

      // Edit lesson
      expect(
        await prov.adminUpdateLesson(lessonA.copyWith(title: 'Lesson A Edited')),
        isTrue,
      );
      final refreshed = prov.getCourseById(parentCourse.id)!;
      expect(
        refreshed.lessons.firstWhere((l) => l.id == 'test_l_a').title,
        'Lesson A Edited',
      );

      // Reorder lessons in month 1 (put B before A)
      final month1 = refreshed.lessonsForMonth(1);
      final idxA = month1.indexWhere((l) => l.id == 'test_l_a');
      final idxB = month1.indexWhere((l) => l.id == 'test_l_b');
      final reordered = List<LessonModel>.from(month1);
      final itemB = reordered.removeAt(idxB);
      reordered.insert(idxA, itemB);
      expect(
        await prov.adminReorderLessonsInCourse(
          courseId: parentCourse.id,
          monthNumber: 1,
          orderedLessons: reordered,
        ),
        isTrue,
      );
      final afterOrder = prov.getCourseById(parentCourse.id)!.lessonsForMonth(1);
      final newIdxA = afterOrder.indexWhere((l) => l.id == 'test_l_a');
      final newIdxB = afterOrder.indexWhere((l) => l.id == 'test_l_b');
      expect(newIdxB < newIdxA, isTrue);

      // Bulk publish both lessons
      expect(
        await prov.adminBulkUpdateLessonStatus(
          ['test_l_a', 'test_l_b'],
          PublicationStatus.published,
        ),
        isTrue,
      );
      final publishedA = prov
          .getCourseById(parentCourse.id)!
          .lessons
          .firstWhere((l) => l.id == 'test_l_a');
      expect(publishedA.publicationStatus, PublicationStatus.published);

      // Delete test lessons
      expect(await prov.adminDeleteLesson('test_l_a'), isTrue);
      expect(await prov.adminDeleteLesson('test_l_b'), isTrue);
    });

    test('LessonMediaUploadRules validates file size and type', () {
      expect(LessonMediaUploadRules.isFileSizeValid(1024), isTrue);
      expect(LessonMediaUploadRules.isFileSizeValid(0), isFalse);
      expect(
        LessonMediaUploadRules.isFileSizeValid(
          LessonMediaUploadRules.maxFileSizeBytes + 1,
        ),
        isFalse,
      );
      expect(
        LessonMediaUploadRules.fileMatchesType(
          LessonContentType.pdf,
          'notes.pdf',
        ),
        isTrue,
      );
      expect(
        LessonMediaUploadRules.fileMatchesType(
          LessonContentType.pdf,
          'audio.mp3',
        ),
        isFalse,
      );
    });

    testWidgets('Student cannot access AdminContentManagementScreen', (
      tester,
    ) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => LanguageProvider()),
            ChangeNotifierProvider<AuthProvider>(
              create: (_) => _StudentAuthProvider(),
            ),
            ChangeNotifierProvider(create: (_) => CoursesProvider()),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: AdminContentManagementScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.admin_panel_settings_outlined), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('AdminContentManagementScreen renders search, filters, and tabs', (
      tester,
    ) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => LanguageProvider()),
            ChangeNotifierProvider<AuthProvider>(
              create: (_) => _AdminAuthProvider(),
            ),
            ChangeNotifierProvider(create: (_) => CoursesProvider()),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: AdminContentManagementScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Search courses...'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });
  });
}
