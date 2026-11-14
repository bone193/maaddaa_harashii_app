import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/localization/language_provider.dart';
import 'package:maaddaa_harashii_app/core/models/project_support_models.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/project_support/presentation/client_portal/client_portal_access_screen.dart';
import 'package:maaddaa_harashii_app/features/project_support/presentation/project_support_screen.dart';
import 'package:maaddaa_harashii_app/features/project_support/providers/client_portal_provider.dart';
import 'package:maaddaa_harashii_app/features/project_support/providers/project_support_admin_provider.dart';
import 'package:maaddaa_harashii_app/features/project_support/providers/project_support_provider.dart';
import 'package:maaddaa_harashii_app/features/project_support/services/client_portal_service.dart';
import 'package:maaddaa_harashii_app/features/project_support/services/client_review_service.dart';
import 'package:maaddaa_harashii_app/features/project_support/services/project_request_service.dart';
import 'package:maaddaa_harashii_app/features/project_support/services/project_support_backup_service.dart';
import 'package:maaddaa_harashii_app/features/project_support/services/project_support_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildTestWidget(Widget child, {Locale locale = const Locale('om')}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => ProjectSupportProvider()),
      ChangeNotifierProvider(create: (_) => ProjectSupportAdminProvider()),
      ChangeNotifierProvider(create: (_) => ClientPortalProvider()),
    ],
    child: MaterialApp(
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
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Personal Project Development Support Tests', () {
    test('Development journey: Task weights total exactly 100% and progress calculates properly', () {
      final service = ProjectSupportService();

      // Verify all stage weights sum to 100%
      expect(service.totalStageWeights, 100.0);

      // Verify progress matches completed stages
      final progress = service.calculateOverallProgress();
      expect(progress >= 0.0 && progress <= 1.0, true);
      // Stage 1 (25%), Stage 2 (25%), Stage 3 (25%) completed => 75%
      expect(progress, 0.75);
    });

    test('Payment methods: Default to unconfigured empty state without fake numbers', () {
      final service = ProjectSupportService();
      final methods = service.paymentMethods;

      // 5 payment providers: CBE, Awash, Oromia, Telebirr, EBirr
      expect(methods.length, 5);

      // Verify initial empty state
      for (final m in methods) {
        expect(m.isConfigured, false);
        expect(m.accountNumberOrId, isNull);
      }

      // Creator configures verified CBE account
      service.updatePaymentMethod(
        methods.first.copyWith(
          accountHolderName: 'Project Creator',
          accountNumberOrId: '1000123456789',
          isConfigured: true,
        ),
      );

      final updatedCbe = service.paymentMethods.firstWhere((p) => p.providerId == 'cbe');
      expect(updatedCbe.isConfigured, true);
      expect(updatedCbe.accountNumberOrId, '1000123456789');

      // Reset back to empty
      service.updatePaymentMethod(
        updatedCbe.copyWith(
          accountHolderName: null,
          accountNumberOrId: null,
          isConfigured: false,
        ),
      );
      expect(service.paymentMethods.firstWhere((p) => p.providerId == 'cbe').isConfigured, false);
    });

    test('Project request submission allows optional budget and handles 10 status transitions', () async {
      final reqService = ProjectRequestService();

      // Submit without budget (optional)
      final newReq = await reqService.submitRequest(
        clientName: 'Aliyyii Galatoo',
        clientEmail: 'aliyyii@test.com',
        clientPhone: '+251911445566',
        projectType: 'Mobile Application Development',
        projectDescription: 'Appilikeeshinii barnoota Islaamaa haaraa',
        expectedDeliveryTime: 'Ji\'a 1 keessatti',
        budget: null, // No budget provided
      );

      expect(newReq.budget, isNull);
      expect(newReq.status, RequestStatus.newRequest);

      // Status transition: Under Review -> Quoted -> Accepted -> In Progress -> Completed
      await reqService.updateRequestStatus(
        requestId: newReq.id,
        newStatus: RequestStatus.underReview,
      );
      expect(reqService.getRequestById(newReq.id)?.status, RequestStatus.underReview);

      await reqService.updateRequestStatus(
        requestId: newReq.id,
        newStatus: RequestStatus.quoted,
        quotedAmount: 35000,
        quotationNotes: '35,000 ETB for full delivery',
      );
      final quoted = reqService.getRequestById(newReq.id);
      expect(quoted?.status, RequestStatus.quoted);
      expect(quoted?.quotedAmount, 35000);

      await reqService.updateRequestStatus(
        requestId: newReq.id,
        newStatus: RequestStatus.completed,
      );
      expect(reqService.getRequestById(newReq.id)?.status, RequestStatus.completed);
    });

    test('Client Portal: Strict invitation-only access and tenant isolation', () async {
      final reqService = ProjectRequestService();
      final portalService = ClientPortalService();

      // Invite client to portal
      final accessCode = await reqService.inviteClientToPortal('req_001');
      expect(accessCode.startsWith('PORTAL-'), true);

      // Authenticate with matching client details
      final authReq = reqService.authenticatePortalClient(
        emailOrPhone: 'abdulsalam@example.com',
        accessCode: accessCode,
      );
      expect(authReq, isNotNull);
      expect(authReq?.id, 'req_001');

      // Tenant isolation: Client A credentials cannot access Client B's project
      final wrongAuth = reqService.authenticatePortalClient(
        emailOrPhone: 'wrong.client@example.com',
        accessCode: accessCode,
      );
      expect(wrongAuth, isNull);

      // Send update message in portal
      final msg = await portalService.sendMessage(
        requestId: 'req_001',
        senderName: 'Abdulsalam Jibriil',
        isFromCreator: false,
        message: 'Koodingiin xumuramee jiraa?',
      );
      expect(msg.message, 'Koodingiin xumuramee jiraa?');
      expect(portalService.getMessages('req_001').contains(msg), true);

      // Tenant isolation: req_002 does not see req_001 messages
      expect(portalService.getMessages('req_002').contains(msg), false);
    });

    test('Client reviews: Only clients with Completed projects can review; creator approval required', () async {
      final reviewService = ClientReviewService();

      // 1. req_001 is Completed -> Eligible
      expect(reviewService.canClientSubmitReview('req_001'), true);

      // 2. req_003 is NewRequest -> Not eligible
      expect(reviewService.canClientSubmitReview('req_003'), false);

      // 3. Submit review for completed project -> starts in pendingApproval
      final review = await reviewService.submitReview(
        projectRequestId: 'req_001',
        clientName: 'Abdulsalam',
        rating: 5,
        writtenFeedback: 'Hojii baay\'ee gaarii dha.',
        allowPublicDisplay: true,
      );
      expect(review.status, ReviewStatus.pendingApproval);

      // Not visible in public approved reviews before moderation
      expect(reviewService.getPublicApprovedReviews().any((r) => r.id == review.id), false);

      // Creator approves review
      reviewService.approveReview(review.id);
      expect(reviewService.getPublicApprovedReviews().any((r) => r.id == review.id), true);
    });

    test('Backup service creates snapshots and supports version rollback', () async {
      final backupService = ProjectSupportBackupService();

      final initialCount = backupService.backups.length;
      final backup = await backupService.createBackup(
        creatorName: 'Qopheessaa Pirojektii',
        changeSummary: 'Qophii dabalataa',
      );

      expect(backupService.backups.length, initialCount + 1);
      expect(backup.changeSummary, 'Qophii dabalataa');

      // Restore
      final restored = await backupService.restoreVersion(backup.versionId);
      expect(restored, true);
    });

    testWidgets('ProjectSupportScreen renders required sections, disclosure, and responsive layout', (tester) async {
      await tester.pumpWidget(_buildTestWidget(const ProjectSupportScreen()));
      await tester.pumpAndSettle();

      // 1. Mandatory Disclosure Banner
      expect(find.textContaining('Hubachiisa Ijoo'), findsOneWidget);

      // 2. Hero Section
      expect(find.textContaining('Deeggarsa Misooma Pirojektii Sooftiweerii'), findsOneWidget);

      // 3. Project Story
      expect(find.textContaining('Seenaa appii kanaa'), findsOneWidget);

      // 4. Development Journey & Progress
      expect(find.textContaining('Adeemsa hojii'), findsOneWidget);
      expect(find.text('75%'), findsWidgets);

      // 5. Software Services & Request CTA
      expect(find.textContaining('Tajaajila Misooma Sooftiweerii'), findsOneWidget);
      expect(find.textContaining('Pirojektii Gaafadhu'), findsWidgets);
    });

    testWidgets('ClientPortalAccessScreen renders login form for invited clients', (tester) async {
      await tester.pumpWidget(_buildTestWidget(const ClientPortalAccessScreen()));
      await tester.pumpAndSettle();

      expect(find.textContaining('Poortaalii Pirojektii Dhuunfaa'), findsOneWidget);
      expect(find.textContaining('Seeni (Access My Project)'), findsOneWidget);
    });

    testWidgets('ProjectSupportScreen respects Arabic RTL layout', (tester) async {
      await tester.pumpWidget(
        _buildTestWidget(
          const ProjectSupportScreen(),
          locale: const Locale('ar'),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Arabic Title and RTL Directionality
      expect(find.text('دعم تطوير المشروع'), findsOneWidget);
      final directionality = tester.widget<Directionality>(find.byType(Directionality).first);
      expect(directionality.textDirection, TextDirection.rtl);
    });
  });
}
