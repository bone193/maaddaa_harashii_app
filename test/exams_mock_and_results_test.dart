import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/localization/language_provider.dart';
import 'package:maaddaa_harashii_app/core/models/exam_model.dart';
import 'package:maaddaa_harashii_app/core/models/question_bank_model.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/courses_provider.dart';
import 'package:maaddaa_harashii_app/features/exams/presentation/exam_taking_screen.dart';
import 'package:maaddaa_harashii_app/features/exams/presentation/exams_list_screen.dart';
import 'package:maaddaa_harashii_app/features/exams/presentation/mock_exam_result_screen.dart';
import 'package:maaddaa_harashii_app/features/exams/providers/exam_provider.dart';
import 'package:maaddaa_harashii_app/features/exams/services/exam_service.dart';
import 'package:maaddaa_harashii_app/features/exams/services/mock_exam_initial_data.dart';
import 'package:maaddaa_harashii_app/features/profile/providers/profile_provider.dart';
import 'package:maaddaa_harashii_app/features/subscriptions/providers/subscription_provider.dart';
import 'package:provider/provider.dart';

import 'test_bootstrap.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  enableDemoFixturesForTest();

  group('EXAMS MODULE - SPECIFICATION & MODEL INTEGRITY', () {
    test(
      'Initial Mock Exam has exactly 10 questions and valid course association',
      () {
        final mockExam = MockExamInitialData.initialMockExam;

        expect(mockExam.type, ExamType.mock);
        expect(mockExam.courseId, 'c_01');
        expect(mockExam.totalQuestions, 10);
        expect(mockExam.questions.length, 10);

        // Verify every question has text, options, explanation, and mark
        for (final q in mockExam.questions) {
          expect(q.questionText.isNotEmpty, true);
          expect(q.options.isNotEmpty, true);
          expect(q.explanation.isNotEmpty, true);
          expect(q.marks, 1);
        }
      },
    );

    test(
      'Initial Mock Exam supports both Multiple Choice and True/False types',
      () {
        final questions = MockExamInitialData.initialMockQuestions;

        final mcqCount = questions
            .where((q) => q.questionType == QuestionType.multipleChoice)
            .length;
        final tfCount = questions
            .where((q) => q.questionType == QuestionType.trueFalse)
            .length;

        expect(mcqCount, 7);
        expect(tfCount, 3);
        expect(mcqCount + tfCount, 10);
      },
    );

    test('ExamAttemptModel serializes and deserializes accurately', () {
      final attempt = ExamAttemptModel(
        id: 'att_test_101',
        examId: 'mock_exam_01',
        examTitle: 'Qormaata Yaalii 1',
        courseTitle: 'Aqiidaa: Usuul Al-Thalaatha',
        studentId: 'std_42',
        studentName: 'Ahmad Tuula',
        startedAt: DateTime.now(),
        score: 8,
        totalPossible: 10,
        isPassed: true,
        correctCount: 8,
        incorrectCount: 2,
        unansweredCount: 0,
        status: AttemptStatus.graded,
        learningRecommendations: const ['Qabxii 2ffaa irra deebi\'i'],
      );

      final json = attempt.toJson();
      expect(json['id'], 'att_test_101');
      expect(json['score'], 8);
      expect(json['total_possible'], 10);
      expect(json['is_passed'], true);

      final fromJson = ExamAttemptModel.fromJson(json);
      expect(fromJson.id, 'att_test_101');
      expect(fromJson.percentage, 80.0);
      expect(fromJson.performanceLabel, contains('Very Good'));
    });
  });

  group('EXAMS MODULE - SERVICE & IMMEDIATE GRADING', () {
    test(
      'ExamService immediately grades mock exam and generates recommendations',
      () async {
        final service = ExamService();
        final exam = MockExamInitialData.initialMockExam;

        // Simulate student answering 8 correct and 2 incorrect
        final answers = <String, StudentAnswerModel>{};
        for (int i = 0; i < exam.questions.length; i++) {
          final q = exam.questions[i];
          if (i < 8) {
            // Correct answer
            answers[q.id] = StudentAnswerModel(
              questionId: q.id,
              selectedOptionIndex: q.correctOptionIndex,
              booleanAnswer: q.correctBooleanAnswer,
            );
          } else {
            // Wrong answer
            answers[q.id] = StudentAnswerModel(
              questionId: q.id,
              selectedOptionIndex: 3, // wrong option
            );
          }
        }

        final attempt = await service.submitMockExam(
          exam: exam,
          studentId: 'std_test_01',
          studentName: 'Ahmad Tuula',
          answers: answers,
          startedAt: DateTime.now().subtract(const Duration(minutes: 10)),
        );

        expect(attempt.score, 8);
        expect(attempt.totalPossible, 10);
        expect(attempt.percentage, 80.0);
        expect(attempt.isPassed, true);
        expect(attempt.correctCount, 8);
        expect(attempt.incorrectCount, 2);
        expect(attempt.unansweredCount, 0);
        expect(attempt.learningRecommendations.isNotEmpty, true);
      },
    );

    test('Retrying a Mock Exam preserves previous attempt history without overwriting', () async {
      final service = ExamService();
      final exam = MockExamInitialData.initialMockExam;

      final answers = <String, StudentAnswerModel>{};
      for (final q in exam.questions) {
        answers[q.id] = StudentAnswerModel(
          questionId: q.id,
          selectedOptionIndex: q.correctOptionIndex,
        );
      }

      // First attempt
      final attempt1 = await service.submitMockExam(
        exam: exam,
        studentId: 'student_retry_tester',
        studentName: 'Barataa Tester',
        answers: answers,
        startedAt: DateTime.now().subtract(const Duration(minutes: 20)),
      );
      expect(attempt1.attemptNumber, 1);

      // Second attempt (retry)
      final attempt2 = await service.submitMockExam(
        exam: exam,
        studentId: 'student_retry_tester',
        studentName: 'Barataa Tester',
        answers: answers,
        startedAt: DateTime.now().subtract(const Duration(minutes: 5)),
      );
      expect(attempt2.attemptNumber, 2);

      // Verify both attempts exist in history
      final history = await service.getStudentAttempts(
        'student_retry_tester',
        examId: exam.id,
      );
      expect(history.length, 2);
    });

    test('ExamService handles hybrid grading for official exams', () async {
      final service = ExamService();
      final officialExam = MockExamInitialData.initialOfficialExam;

      final answers = <String, StudentAnswerModel>{};
      for (final q in officialExam.questions) {
        if (q.questionType == QuestionType.multipleChoice ||
            q.questionType == QuestionType.trueFalse) {
          answers[q.id] = StudentAnswerModel(
            questionId: q.id,
            selectedOptionIndex: q.correctOptionIndex,
            booleanAnswer: q.correctBooleanAnswer,
          );
        } else {
          // Written short answer
          answers[q.id] = StudentAnswerModel(
            questionId: q.id,
            textAnswer: 'Qabxiileen afran: Beekumsa, Hojiirra oolchuu, Waamicha, fi Obsa.',
          );
        }
      }

      final attempt = await service.submitOfficialExam(
        exam: officialExam,
        studentId: 'std_official_01',
        studentName: 'Barataa Official',
        answers: answers,
        startedAt: DateTime.now().subtract(const Duration(minutes: 25)),
      );

      // Written questions flag the exam as awaiting teacher grading
      expect(attempt.status, AttemptStatus.awaitingTeacherGrading);

      // Teacher grades the written question
      final success = await service.submitTeacherGrading(
        attemptId: attempt.id,
        questionMarks: {'off_q_08': 15},
        questionComments: {'off_q_08': 'Deebii guutuu fi ifa.'},
        overallFeedback: 'Masha Allah!',
        teacherId: 'teacher_dawid',
        publishImmediately: true,
      );
      expect(success, true);

      final updatedAttempts = await service.getStudentAttempts(
        'std_official_01',
        examId: officialExam.id,
      );
      expect(updatedAttempts.first.status, AttemptStatus.resultsPublished);
      expect(updatedAttempts.first.score, 50); // 35 auto + 15 teacher
    });

    test('Question Bank allows search, filter, and additions', () async {
      final service = ExamService();

      final allQuestions = await service.getQuestionBank();
      expect(allQuestions.length >= 10, true);

      final newQuestion = QuestionBankItemModel(
        id: 'qb_new_01',
        courseId: 'c_01',
        courseTitle: 'Aqiidaa: Usuul Sadan',
        subjectTopic: 'Arkaanul Islaam',
        chapterOrLesson: 'Darsii 4',
        questionText: 'Arkaanota Islaamaa shanan keessaa inni duraa maali?',
        questionType: QuestionType.multipleChoice,
        difficulty: DifficultyLevel.easy,
        marks: 1,
        options: [
          'Shahaadaa lamaan ragaa ba\'uu',
          'Salaata sagaduu',
          'Zakaa baasuu',
        ],
        correctOptionIndex: 0,
        explanation:
            'Shahaadatayn arkaanota Islaamaa keessaa bu\'uura duraati.',
        createdAt: DateTime.now(),
      );

      await service.addQuestionToBank(newQuestion);

      final filtered = await service.getQuestionBank(query: 'Arkaanota');
      expect(filtered.isNotEmpty, true);
      expect(filtered.any((q) => q.id == 'qb_new_01'), true);
    });
  });

  group('EXAMS MODULE - WIDGET TESTS', () {
    Widget createTestApp({required Widget child}) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
          ChangeNotifierProvider(create: (_) => CoursesProvider()),
          ChangeNotifierProvider(create: (_) => ExamProvider()),
          ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ],
        child: MaterialApp(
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

    testWidgets(
      'ExamsListScreen renders Mock Exams, Official Exams, and Results tabs',
      (tester) async {
        await tester.pumpWidget(createTestApp(child: const ExamsListScreen()));
        await tester.pumpAndSettle();

        expect(find.text('Qormaata Yaalii'), findsOneWidget);
        expect(find.text('Qormaata Idilee'), findsOneWidget);
        expect(find.text('Bu\'aawwan'), findsOneWidget);

        // Verify Initial Mock Exam Card with 10 questions
        expect(
          find.textContaining('Qormaata Yaalii: Usuul Sadan'),
          findsOneWidget,
        );
        expect(find.textContaining('10 Gaaffilee'), findsOneWidget);
        expect(find.textContaining('Qormaata Eegali'), findsOneWidget);
      },
    );

    testWidgets(
      'ExamTakingScreen renders question navigation, options, and countdown',
      (tester) async {
        final exam = MockExamInitialData.initialMockExam;
        final examProv = ExamProvider();
        examProv.startExam(
          exam: exam,
          studentId: 'test_std',
          studentName: 'Ahmad',
        );

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => AuthProvider()),
              ChangeNotifierProvider(create: (_) => LanguageProvider()),
              ChangeNotifierProvider(create: (_) => CoursesProvider()),
              ChangeNotifierProvider<ExamProvider>.value(value: examProv),
              ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
              ChangeNotifierProvider(create: (_) => ProfileProvider()),
            ],
            child: MaterialApp(
              localizationsDelegates: const [
                AppLocalizations.delegate,
                FallbackMaterialLocalizationsDelegate(),
                FallbackCupertinoLocalizationsDelegate(),
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: ExamTakingScreen(exam: exam),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify question counter
        expect(find.text('Gaaffii 1 / 10'), findsOneWidget);

        // Verify first question text
        expect(
          find.textContaining('Bu\'uuraalee gurguddoon sadan'),
          findsOneWidget,
        );

        // Verify options are rendered
        expect(find.textContaining('Rabbii ofii beekuu'), findsOneWidget);

        // Verify navigation buttons
        expect(find.text('Duraa'), findsOneWidget);
        expect(find.text('Itti Fufi'), findsOneWidget);

        examProv.dispose();
      },
    );

    testWidgets(
      'MockExamResultScreen displays score, percentage, recommendations, and review cards',
      (tester) async {
        final exam = MockExamInitialData.initialMockExam;
        final attempt = ExamAttemptModel(
          id: 'att_widget_test',
          examId: exam.id,
          examTitle: exam.title,
          courseTitle: exam.courseTitle,
          studentId: 'test_std',
          studentName: 'Ahmad Tuula',
          startedAt: DateTime.now().subtract(const Duration(minutes: 10)),
          submittedAt: DateTime.now(),
          score: 8,
          totalPossible: 10,
          isPassed: true,
          correctCount: 8,
          incorrectCount: 2,
          unansweredCount: 0,
          status: AttemptStatus.graded,
          learningRecommendations: const [
            'Qabxii 2: Tawhiid Ar-Rubuubiyyah irra deebi\'i.',
          ],
        );

        await tester.pumpWidget(
          createTestApp(
            child: MockExamResultScreen(attempt: attempt, exam: exam),
          ),
        );
        await tester.pumpAndSettle();

        // Verify Score and Percentage
        expect(find.text('8'), findsNWidgets(2));
        expect(find.text('80%'), findsOneWidget);

        // Verify Quick Stats
        expect(find.text('Sirrii (Correct)'), findsOneWidget);
        expect(find.text('Dogoggora'), findsOneWidget);

        // Verify Recommendations
        expect(find.textContaining('Gorsa Barnootaa'), findsOneWidget);
        expect(find.textContaining('Tawhiid Ar-Rubuubiyyah'), findsWidgets);

        // Verify Retry and Review buttons
        expect(find.textContaining('Irra Deebi\'i'), findsOneWidget);
        expect(find.textContaining('Qorannoo Gaaffiilee'), findsOneWidget);
      },
    );
  });
}
