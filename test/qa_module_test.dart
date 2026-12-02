import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/config/supabase_config.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/models/qa_model.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/qa/presentation/qa_list_screen.dart';
import 'package:maaddaa_harashii_app/features/qa/providers/qa_provider.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SupabaseConfig.setDemoDataForTesting(false));
  tearDown(() => SupabaseConfig.setDemoDataForTesting(true));

  test('question model parses workflow status and approved answer fields', () {
    final question = QuestionModel.fromJson({
      'id': 'q-1',
      'student_id': 'student-1',
      'question_text': 'A student question',
      'status': 'in_progress',
      'visibility': 'pending_review',
      'created_at': '2026-11-10T00:00:00Z',
      'answer_text': 'A reviewed answer',
      'answered_at': '2026-11-10T01:00:00Z',
    });

    expect(question.status, QuestionStatus.inProgress);
    expect(question.publicRequested, isTrue);
    expect(question.isAnswered, isTrue);
    expect(question.answerText, 'A reviewed answer');
    expect(
      QuestionStatus.returnedForClarification.value,
      'returned_for_clarification',
    );
  });

  test('Q&A labels are translated in all supported locales', () {
    const keys = [
      'qaMyQuestions',
      'qaPublicQuestions',
      'qaBackendUnavailable',
      'qaPublicReviewNote',
      'qaAssignedQuestions',
      'qaAdminInbox',
      'qaStatusReturnedForClarification',
      'qaPublicApprovalSaved',
      'qaAnswerAwaitingVerification',
      'qaAnswerNotificationTitle',
    ];

    for (final locale in AppLocalizations.supportedLocales) {
      final localizations = AppLocalizations(locale);
      for (final key in keys) {
        expect(localizations.translate(key), isNot(key));
        expect(localizations.translate(key), isNotEmpty);
      }
    }
  });

  testWidgets('Q&A does not show fabricated data when backend is unavailable', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => QaProvider()),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [AppLocalizations.delegate],
          home: const QaListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Account required'), findsOneWidget);
    expect(
      find.text('Please sign in or register to use this account feature.'),
      findsOneWidget,
    );
    expect(find.textContaining('Ahmed Mohammed'), findsNothing);
    expect(find.textContaining('Sheikh Dawid'), findsNothing);
  });
}
