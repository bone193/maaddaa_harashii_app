import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/config/supabase_config.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/models/payment_method_model.dart';
import 'package:maaddaa_harashii_app/core/models/user_model.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/subscriptions/presentation/payment_submission_screen.dart';
import 'package:maaddaa_harashii_app/features/subscriptions/providers/subscription_provider.dart';
import 'package:provider/provider.dart';

class _TestAuthProvider extends AuthProvider {
  _TestAuthProvider(this._user);

  final UserModel? _user;

  @override
  UserModel? get currentUser => _user;
}

Widget _paymentTestApp({required UserModel? user}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => _TestAuthProvider(user),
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
      home: const PaymentSubmissionScreen(
        method: PaymentMethodModel(
          id: 'pm-test',
          name: 'Test method',
          code: 'test',
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SupabaseConfig.setDemoDataForTesting(false));

  testWidgets('guest cannot open the payment form', (tester) async {
    await tester.pumpWidget(_paymentTestApp(user: null));
    await tester.pumpAndSettle();

    expect(find.text('Account required'), findsOneWidget);
    expect(find.text('Submit Payment'), findsNothing);
  });

  testWidgets('unconfigured annual fee blocks submission without a fallback', (
    tester,
  ) async {
    final student = UserModel(
      id: 'local-student-test',
      fullName: 'Local Student',
      phoneNumber: '0911000000',
      role: UserRole.student,
    );

    await tester.pumpWidget(_paymentTestApp(user: student));
    await tester.pumpAndSettle();

    final feeFieldFinder = find.byType(TextFormField).first;
    final feeInput = tester.widget<TextField>(
      find.descendant(of: feeFieldFinder, matching: find.byType(TextField)),
    );
    expect(feeInput.readOnly, isTrue);
    final feeField = tester.widget<TextFormField>(feeFieldFinder);
    expect(feeField.initialValue, isEmpty);
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Submit Payment'),
          )
          .onPressed,
      isNull,
    );
    expect(
      find.textContaining('Fakkii nagahee galchuuf as tuqaa'),
      findsOneWidget,
    );
  });
}
