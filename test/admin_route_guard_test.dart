import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/config/supabase_config.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/localization/language_provider.dart';
import 'package:maaddaa_harashii_app/features/admin/presentation/registration_administration_screen.dart';
import 'package:maaddaa_harashii_app/features/admin/presentation/unified_admin_dashboard_screen.dart';
import 'package:maaddaa_harashii_app/features/admin/providers/admin_management_provider.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/exams/presentation/teacher_exam_management_screen.dart';
import 'package:maaddaa_harashii_app/features/exams/providers/exam_provider.dart';
import 'package:maaddaa_harashii_app/features/project_support/presentation/admin/personal_project_support_admin_screen.dart';
import 'package:maaddaa_harashii_app/features/project_support/providers/project_support_admin_provider.dart';
import 'package:maaddaa_harashii_app/features/qa/presentation/qa_admin_dashboard_screen.dart';
import 'package:maaddaa_harashii_app/features/qa/providers/qa_provider.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

Widget _adminGuardTestApp(Widget child, List<SingleChildWidget> providers) {
  return MultiProvider(
    providers: providers,
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
      ],
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SupabaseConfig.setDemoDataForTesting(false));
  tearDown(() => SupabaseConfig.setDemoDataForTesting(false));

  testWidgets('unified admin dashboard denies a visitor', (tester) async {
    await tester.pumpWidget(
      _adminGuardTestApp(const UnifiedAdminDashboardScreen(), [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AdminManagementProvider()),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TabBar), findsNothing);
    expect(
      find.text('Administrator permission required to access this screen.'),
      findsOneWidget,
    );
  });

  testWidgets('Q&A admin dashboard denies a visitor', (tester) async {
    await tester.pumpWidget(
      _adminGuardTestApp(const QaAdminDashboardScreen(), [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => QaProvider()),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TabBar), findsNothing);
    expect(
      find.text('Administrator permission required to access this screen.'),
      findsOneWidget,
    );
  });

  testWidgets('project-support admin dashboard denies a visitor', (
    tester,
  ) async {
    await tester.pumpWidget(
      _adminGuardTestApp(const PersonalProjectSupportAdminScreen(), [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProjectSupportAdminProvider()),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TabBar), findsNothing);
    expect(
      find.text('Administrator permission required to access this screen.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'registration administration denies a visitor before loading data',
    (tester) async {
      await tester.pumpWidget(
        _adminGuardTestApp(const RegistrationAdministrationScreen(), [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
        ]),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TabBar), findsNothing);
      expect(
        find.text('Administrator permission required to access this screen.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('teacher exam management denies a visitor', (tester) async {
    await tester.pumpWidget(
      _adminGuardTestApp(const TeacherExamManagementScreen(), [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ExamProvider()),
      ]),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Teacher or administrator permission required to access this screen.',
      ),
      findsOneWidget,
    );
  });
}
