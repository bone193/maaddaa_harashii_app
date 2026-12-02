import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/localization/language_provider.dart';
import 'package:maaddaa_harashii_app/core/models/announcement_model.dart';
import 'package:maaddaa_harashii_app/core/theme/app_theme.dart';
import 'package:maaddaa_harashii_app/core/theme/theme_provider.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/audio_player_provider.dart';
import 'package:maaddaa_harashii_app/features/courses/providers/courses_provider.dart';
import 'package:maaddaa_harashii_app/features/home/presentation/beeksisa_screen.dart';
import 'package:maaddaa_harashii_app/features/notifications/presentation/notification_center_screen.dart';
import 'package:maaddaa_harashii_app/features/notifications/providers/notifications_provider.dart';
import 'package:maaddaa_harashii_app/features/qa/presentation/qa_list_screen.dart';
import 'package:maaddaa_harashii_app/features/qa/providers/qa_provider.dart';
import 'package:provider/provider.dart';

Widget _wrapWithLocale(Locale locale, Widget child) {
  final langProv = LanguageProvider();
  langProv.changeLanguage(locale.languageCode);
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ChangeNotifierProvider.value(value: langProv),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => CoursesProvider()),
      ChangeNotifierProvider(create: (_) => NotificationsProvider()),
      ChangeNotifierProvider(create: (_) => QaProvider()),
      ChangeNotifierProvider.value(value: AudioPlayerProvider()),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      locale: locale,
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
  test('AnnouncementModel parses priority, expiration, and attachment fields', () {
    final future = DateTime.now().add(const Duration(days: 2));
    final past = DateTime.now().subtract(const Duration(days: 1));
    final model = AnnouncementModel.fromJson({
      'id': 'anc-1',
      'title': 'Exam Notice',
      'message': 'Prepare well',
      'created_by': 'admin-1',
      'priority': 'urgent',
      'expires_at': future.toIso8601String(),
      'attachment_url': 'https://example.com/file.pdf',
      'attachment_name': 'Schedule.pdf',
      'related_course_id': 'course-1',
      'created_at': DateTime.now().toIso8601String(),
    });

    expect(model.isImportant, isTrue);
    expect(model.isExpired, isFalse);
    expect(model.attachmentName, 'Schedule.pdf');
    expect(model.relatedCourseId, 'course-1');
    expect(model.copyWith(expiresAt: past).isExpired, isTrue);
  });

  testWidgets('BeeksisaScreen renders Arabic RTL without hardcoded Oromo UI strings', (tester) async {
    await tester.pumpWidget(_wrapWithLocale(const Locale('ar'), const BeeksisaScreen()));
    await tester.pumpAndSettle();

    expect(find.text('الإعلانات والرسائل'), findsOneWidget);
    expect(find.text('Beeksisa fi Ergaawwan'), findsNothing);
    expect(find.text('غير مقروء'), findsOneWidget);

    final dir = Directionality.of(tester.element(find.text('الإعلانات والرسائل')));
    expect(dir, TextDirection.rtl);
  });

  testWidgets('NotificationCenterScreen and QaListScreen render cleanly in Arabic RTL', (tester) async {
    await tester.pumpWidget(_wrapWithLocale(const Locale('ar'), const NotificationCenterScreen()));
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.byType(NotificationCenterScreen))), TextDirection.rtl);

    await tester.pumpWidget(_wrapWithLocale(const Locale('ar'), const QaListScreen()));
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.byType(QaListScreen))), TextDirection.rtl);
  });
}
