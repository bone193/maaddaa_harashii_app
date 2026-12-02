import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/config/supabase_config.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/models/user_model.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/subscriptions/presentation/admin_payment_dashboard_screen.dart';
import 'package:maaddaa_harashii_app/features/subscriptions/providers/subscription_provider.dart';
import 'package:provider/provider.dart';

class _AdminAuthProvider extends AuthProvider {
  @override
  UserModel? get currentUser => UserModel(
    id: 'local-admin-test',
    fullName: 'Local Admin',
    phoneNumber: '',
    role: UserRole.admin,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SupabaseConfig.enableDemoDataForTesting());
  tearDown(() => SupabaseConfig.setDemoDataForTesting(false));

  testWidgets('fee setup validates input and saves the configured amount', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => _AdminAuthProvider(),
          ),
          ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const AdminPaymentDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Configure Fee'));
    await tester.pumpAndSettle();

    final fields = tester
        .widgetList<TextField>(find.byType(TextField))
        .toList();
    expect(fields, hasLength(4)); // Search, annual fee, quarterly fee, duration.

    await tester.enterText(find.byType(TextField).at(1), '-20');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.text('Gatiin kaffaltii 0 ol ta\'uu qaba.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), '725');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(
      find.text('Qindeesaa Kaffaltii (Set Fees)'),
      findsNothing,
    );
    expect(
      Provider.of<SubscriptionProvider>(
        tester.element(find.byType(AdminPaymentDashboardScreen)),
        listen: false,
      ).settings.annualFee,
      725,
    );
  });
}
