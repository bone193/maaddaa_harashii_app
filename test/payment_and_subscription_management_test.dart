import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/models/annual_subscription_model.dart';
import 'package:maaddaa_harashii_app/core/models/payment_model.dart';
import 'package:maaddaa_harashii_app/core/models/subscription_settings_model.dart';
import 'package:maaddaa_harashii_app/core/models/user_model.dart';
import 'package:maaddaa_harashii_app/features/courses/services/academic_service.dart';
import 'package:maaddaa_harashii_app/features/subscriptions/services/subscription_service.dart';
import 'test_bootstrap.dart';

void main() {
  enableDemoFixturesForTest();
  group('TASK 4: Annual Subscription & Payment Management Tests', () {
    late SubscriptionService subService;
    late AcademicService academicService;

    setUp(() {
      subService = SubscriptionService();
      academicService = AcademicService();
    });

    test('Scenario 1 & 2: Admin can configure annual fee and student views configured fee', () async {
      const newSettings = SubscriptionSettingsModel(
        annualFee: 650.0,
        currency: 'ETB',
        isConfigured: true,
        durationMonths: 12,
        notes: 'Updated institutional fee',
      );

      final updateSuccess = await subService.updateSubscriptionSettings(newSettings);
      expect(updateSuccess, isTrue);

      final fetched = await subService.fetchSubscriptionSettings();
      expect(fetched.isConfigured, isTrue);
      expect(fetched.annualFee, equals(650.0));
      expect(fetched.currency, equals('ETB'));
    });

    test('Scenario 3: Student sees only active approved payment methods', () async {
      final activeMethods = await subService.fetchActivePaymentMethods();
      expect(activeMethods, isNotEmpty);
      for (final m in activeMethods) {
        expect(m.isActive, isTrue);
      }
      expect(activeMethods.any((m) => m.name.contains('Telebirr')), isTrue);
      expect(activeMethods.any((m) => m.name.contains('Commercial Bank of Ethiopia')), isTrue);
    });

    test('Scenario 4 & 5: Student can submit payment and status is PENDING', () async {
      const studentId = 'test_student_001';
      final success = await subService.submitPayment(
        studentId: studentId,
        studentName: 'Aliyyii Ahmad',
        studentPhone: '+251911223344',
        paymentMethodId: 'pm_telebirr',
        paymentMethodName: 'Telebirr',
        amount: 650.0,
        currency: 'ETB',
        transactionReference: 'TXN_TEST_999',
        paymentDate: DateTime.now(),
        receiptStoragePath: 'receipts/test.jpg',
      );

      expect(success, isTrue);

      final history = await subService.fetchStudentPaymentHistory(studentId);
      expect(history, isNotEmpty);
      final submitted = history.firstWhere((p) => p.transactionReference == 'TXN_TEST_999');
      expect(submitted.status, equals(PaymentStatus.pending));
      expect(submitted.isPending, isTrue);
      expect(submitted.isApproved, isFalse);
    });

    test('Scenario 6: Pending payment does NOT unlock protected learning content', () async {
      // Non-negotiable access control rule
      const isSubscribed = false; // Pending is NOT approved
      final accessResult = await academicService.getSecureLessonContent(
        lessonId: 'l_01_1',
        metadata: testLessonMetadata('l_01_1'),
        isStudentSubscribed: isSubscribed,
        isAdminOrTeacher: false,
      );

      expect(accessResult.isSuccess, isFalse);
      expect(accessResult.isLocked, isTrue);
      expect(accessResult.lesson?.contentText, isNull);
      expect(accessResult.lesson?.storagePath, isNull);
    });

    test('Scenario 7 & 8: Payment approval fails closed without backend', () async {
      const studentId = 'student_approval_test';

      await subService.submitPayment(
        studentId: studentId,
        studentName: 'Hassan Usmaan',
        studentPhone: '+251922334455',
        paymentMethodId: 'pm_cbe',
        paymentMethodName: 'CBE',
        amount: 500.0,
        currency: 'ETB',
        transactionReference: 'FT_TEST_APPROVE',
        paymentDate: DateTime.now(),
      );

      final allPayments = await subService.fetchAllPaymentsForAdmin();
      final target = allPayments.firstWhere((p) => p.transactionReference == 'FT_TEST_APPROVE');

      final approveSuccess = await subService.approvePayment(
        paymentId: target.id,
        studentId: studentId,
        adminId: 'admin_root',
        durationMonths: 12,
      );

      expect(approveSuccess, isFalse);
    });

    test('Scenario 9 & 10: Approval cannot activate a local subscription or unlock content', () async {
      const studentId = 'student_approval_test';
      final sub = await subService.fetchStudentSubscription(studentId);

      expect(sub, isNull);

      final accessResult = await academicService.getSecureLessonContent(
        lessonId: 'l_01_1',
        metadata: testLessonMetadata('l_01_1'),
        isStudentSubscribed: false,
        isAdminOrTeacher: false,
      );

      expect(accessResult.isSuccess, isFalse);
      expect(accessResult.isLocked, isTrue);
    });

    test('Scenario 11: Rejected payment does NOT unlock lessons', () async {
      const studentId = 'student_reject_test';
      await subService.submitPayment(
        studentId: studentId,
        studentName: 'Faaximaa',
        studentPhone: '+251933445566',
        paymentMethodId: 'pm_telebirr',
        paymentMethodName: 'Telebirr',
        amount: 500.0,
        currency: 'ETB',
        transactionReference: 'TB_REJECT_TEST',
        paymentDate: DateTime.now(),
      );

      final allPayments = await subService.fetchAllPaymentsForAdmin();
      final target = allPayments.firstWhere((p) => p.transactionReference == 'TB_REJECT_TEST');

      final rejectSuccess = await subService.rejectPayment(
        paymentId: target.id,
        studentId: studentId,
        adminId: 'admin_root',
        reason: 'Nagaheen bilbilaa fi lakkoofsi wal hin simne.',
      );

      expect(rejectSuccess, isTrue);

      final sub = await subService.fetchStudentSubscription(studentId);
      expect(sub, isNull);

      final accessResult = await academicService.getSecureLessonContent(
        lessonId: 'l_01_1',
        metadata: testLessonMetadata('l_01_1'),
        isStudentSubscribed: sub?.isApproved ?? false,
        isAdminOrTeacher: false,
      );

      expect(accessResult.isSuccess, isFalse);
      expect(accessResult.isLocked, isTrue);
    });

    test('Scenario 12: Expired subscription locks protected lessons', () async {
      final expiredSub = AnnualSubscriptionModel(
        id: 'sub_expired_test',
        studentId: 'student_expired',
        amount: 500.0,
        status: SubscriptionStatus.approved,
        startDate: DateTime.now().subtract(const Duration(days: 400)),
        expiryDate: DateTime.now().subtract(const Duration(days: 35)),
      );

      expect(expiredSub.isExpired, isTrue);
      expect(expiredSub.isApproved, isFalse);

      final accessResult = await academicService.getSecureLessonContent(
        lessonId: 'l_01_1',
        metadata: testLessonMetadata('l_01_1'),
        isStudentSubscribed: expiredSub.isApproved,
        isAdminOrTeacher: false,
      );

      expect(accessResult.isSuccess, isFalse);
      expect(accessResult.isLocked, isTrue);
    });

    test('Scenario 13 & 14: Student payment isolation', () async {
      final student1History = await subService.fetchStudentPaymentHistory('test_student_001');
      for (final p in student1History) {
        expect(p.studentId, equals('test_student_001'));
      }
    });

    test('Scenario 15: Subscription dates are calculated accurately (12 months / 365 days)', () {
      final now = DateTime.now();
      final expiry = now.add(const Duration(days: 365));
      final sub = AnnualSubscriptionModel(
        id: 'sub_calc',
        studentId: 'std_01',
        amount: 500.0,
        status: SubscriptionStatus.approved,
        startDate: now,
        expiryDate: expiry,
      );

      expect(sub.daysRemaining, inInclusiveRange(364, 365));
    });

    test('Scenario 16: Arabic interface text direction and localized payment keys', () {
      const arLocale = Locale('ar');
      final loc = AppLocalizations(arLocale);

      expect(loc.translate('annualSubscriptionTitle'), contains('الاشتراك السنوي'));
      expect(loc.translate('approvePayment'), contains('اعتماد الدفعة'));
      expect(loc.translate('rejectPayment'), contains('رفض الدفعة'));
      expect(loc.translate('paymentHistory'), contains('سجل المدفوعات'));
    });
  });
}
