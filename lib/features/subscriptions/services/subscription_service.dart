import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/annual_subscription_model.dart';
import '../../../core/models/notification_model.dart';
import '../../../core/models/payment_method_model.dart';
import '../../../core/models/payment_model.dart';
import '../../../core/models/subscription_settings_model.dart';
import '../../../core/models/user_model.dart';
import '../../notifications/services/notifications_service.dart';

class SubscriptionService {
  SupabaseClient? get _client => SupabaseConfig.client;
  final NotificationsService _notifService = NotificationsService();

  // In-memory demo state for resilient offline/development fallback
  static SubscriptionSettingsModel _demoSettings =
      const SubscriptionSettingsModel(
        annualFee: 500.0,
        currency: 'ETB',
        isConfigured: true,
        durationMonths: 12,
        subscriptionStartPolicy: 'approval_date',
        notes: 'Kaffaltiin waggaa darsiilee hundaaf 500 ETB dha.',
      );

  static final List<PaymentMethodModel> _demoPaymentMethods = [
    const PaymentMethodModel(
      id: 'pm_telebirr',
      name: 'Telebirr',
      code: 'telebirr',
      accountNumber: '0911223344',
      accountHolder: 'Sheekh Dawid Mohammed Shune',
      bankName: 'Ethio Telecom Telebirr',
      instructions: 'Kaffaltii raawwachuuf lakkoofsa kanatti Telebirr fayyadamaa ergaa, nagahee qabadhaa.',
      referenceInstructions: 'Lakkoofsa herregaa/Transaction ID galchaa.',
      isActive: true,
      displayOrder: 1,
    ),
    const PaymentMethodModel(
      id: 'pm_cbe',
      name: 'Commercial Bank of Ethiopia (CBE)',
      code: 'cbe',
      accountNumber: '1000123456789',
      accountHolder: 'MAADDAA HARAASHII SHEEKH ADAM TUULA',
      bankName: 'Commercial Bank of Ethiopia',
      instructions: 'Baankii Daldala Itoophiyaa (CBE) lakkoofsa herregaa kanaan kaffalaa.',
      referenceInstructions: 'Lakkoofsa nagahee (FT number) asitti galchaa.',
      isActive: true,
      displayOrder: 2,
    ),
    const PaymentMethodModel(
      id: 'pm_cbe_birr',
      name: 'CBE Birr',
      code: 'cbe_birr',
      accountNumber: '0911223344',
      accountHolder: 'MAADDAA HARAASHII',
      bankName: 'CBE Birr Mobile Banking',
      instructions: 'CBE Birr fayyadamuun kaffaltii waggaa raawwadhaa.',
      referenceInstructions: 'Lakkoofsa nagahee ergaa.',
      isActive: true,
      displayOrder: 3,
    ),
    const PaymentMethodModel(
      id: 'pm_awash',
      name: 'Awash Bank',
      code: 'awash',
      accountNumber: '01320987654321',
      accountHolder: 'MAADDAA HARAASHII',
      bankName: 'Awash International Bank',
      instructions: 'Baankii Awaash kaffaltii nagahee qabaachuu mirkaneessaa.',
      referenceInstructions: 'Lakkoofsa nagahee galchaa.',
      isActive: true,
      displayOrder: 4,
    ),
    const PaymentMethodModel(
      id: 'pm_cash',
      name: 'Kaffaltii Callaa (Cash Payment)',
      code: 'cash',
      accountHolder: 'Biiroo Dhaabbataa',
      bankName: 'Biiroo Maddaa Haraashii',
      instructions: 'Biiroo dhaabbataatti qaamaan dhiyaachuun nagahee kaffaltii callaa fudhadhaa.',
      referenceInstructions: 'Lakkoofsa nagahee biiroo galchaa.',
      isActive: true,
      displayOrder: 5,
    ),
  ];

  static final List<PaymentModel> _demoPayments = [
    PaymentModel(
      id: 'pay_001',
      studentId: 'demo-student-id',
      studentName: 'Aliyyii Ahmad (Abbaa Keenya)',
      studentPhone: '+251911223344',
      paymentMethodId: 'pm_telebirr',
      paymentMethodName: 'Telebirr',
      amount: 500.0,
      currency: 'ETB',
      transactionReference: 'TB26110599182',
      paymentDate: DateTime.now().subtract(const Duration(days: 53)),
      status: PaymentStatus.approved,
      verifiedBy: 'admin_001',
      verifiedAt: DateTime.now().subtract(const Duration(days: 53)),
      createdAt: DateTime.now().subtract(const Duration(days: 53)),
    ),
    PaymentModel(
      id: 'pay_002',
      studentId: 'student_hassan',
      studentName: 'Hassan Usmaan',
      studentPhone: '+251922334455',
      paymentMethodId: 'pm_cbe',
      paymentMethodName: 'Commercial Bank of Ethiopia (CBE)',
      amount: 500.0,
      currency: 'ETB',
      transactionReference: 'FT26110512345',
      paymentDate: DateTime.now().subtract(const Duration(hours: 4)),
      status: PaymentStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    PaymentModel(
      id: 'pay_003',
      studentId: 'student_fatima',
      studentName: 'Faaximaa Mahaammad',
      studentPhone: '+251933445566',
      paymentMethodId: 'pm_telebirr',
      paymentMethodName: 'Telebirr',
      amount: 500.0,
      currency: 'ETB',
      transactionReference: 'TB26110488991',
      paymentDate: DateTime.now().subtract(const Duration(days: 2)),
      status: PaymentStatus.rejected,
      rejectionReason: 'Nagaheen bilbilaa fi lakkoofsi nagahee wal hin simne.',
      verifiedBy: 'admin_001',
      verifiedAt: DateTime.now().subtract(const Duration(days: 1)),
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  static final Map<String, AnnualSubscriptionModel> _demoSubscriptions = {
    'demo-student-id': AnnualSubscriptionModel(
      id: 'sub_demo_01',
      studentId: 'demo-student-id',
      amount: 500.0,
      currency: 'ETB',
      status: SubscriptionStatus.approved,
      startDate: DateTime.now().subtract(const Duration(days: 53)),
      expiryDate: DateTime.now().add(const Duration(days: 312)),
      bankName: 'Commercial Bank of Ethiopia (CBE)',
      transactionReference: 'FT261105991823',
    ),
  };

  // ==========================================================================
  // 1. SETTINGS & PRICING
  // ==========================================================================

  Future<SubscriptionSettingsModel> fetchSubscriptionSettings() async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      return SupabaseConfig.demoDataEnabled
          ? _demoSettings
          : const SubscriptionSettingsModel(
              annualFee: null,
              currency: 'ETB',
              isConfigured: false,
              durationMonths: 12,
              subscriptionStartPolicy: 'approval_date',
              notes: '',
            );
    }

    try {
      final data = await client
          .from('subscription_settings')
          .select('*')
          .order('updated_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (data != null) {
        return SubscriptionSettingsModel.fromJson(data);
      }
      // No row in DB yet — return unconfigured sentinel so UI prompts admin setup.
      return const SubscriptionSettingsModel(
        annualFee: null,
        currency: 'ETB',
        isConfigured: false,
        durationMonths: 12,
        subscriptionStartPolicy: 'approval_date',
        notes: '',
      );
    } catch (e) {
      debugPrint('[SubscriptionService] fetchSubscriptionSettings failed: $e');
      rethrow; // Let the provider handle and surface the error (D-3).
    }
  }

  Future<bool> updateSubscriptionSettings(
    SubscriptionSettingsModel settings,
  ) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      _demoSettings = settings;
      return true;
    }

    try {
      // Fetch the existing row ID so we UPDATE it rather than INSERT a new row.
      // upsert without an id creates a duplicate row on every save (D-2).
      final existing = await client
          .from('subscription_settings')
          .select('id')
          .order('updated_at', ascending: false)
          .limit(1)
          .maybeSingle();

      final payload = {
        'annual_fee': settings.annualFee,
        if (settings.quarterlyFee != null)
          'quarterly_fee': settings.quarterlyFee,
        'currency': settings.currency,
        'is_configured': settings.isConfigured,
        'duration_months': settings.durationMonths,
        'subscription_start_policy': settings.subscriptionStartPolicy,
        'updated_by': settings.updatedBy,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (existing != null) {
        await client
            .from('subscription_settings')
            .update(payload)
            .eq('id', existing['id'] as String);
      } else {
        await client.from('subscription_settings').insert(payload);
      }
      return true;
    } catch (e) {
      debugPrint('[SubscriptionService] updateSubscriptionSettings failed: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // 2. PAYMENT METHODS (Configurable by Admin)
  // ==========================================================================

  Future<List<PaymentMethodModel>> fetchActivePaymentMethods() async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      return SupabaseConfig.demoDataEnabled
          ? _demoPaymentMethods.where((m) => m.isActive).toList()
          : [];
    }

    try {
      final data = await client
          .from('payment_methods')
          .select('*')
          .eq('is_active', true)
          .order('display_order', ascending: true);

      return (data as List<dynamic>)
          .map((m) => PaymentMethodModel.fromJson(m as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[SubscriptionService] fetchActivePaymentMethods failed: $e');
      return [];
    }
  }

  Future<List<PaymentMethodModel>> fetchAllPaymentMethodsForAdmin() async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      return SupabaseConfig.demoDataEnabled ? _demoPaymentMethods : [];
    }

    try {
      final data = await client
          .from('payment_methods')
          .select('*')
          .order('display_order', ascending: true);

      return (data as List<dynamic>)
          .map((m) => PaymentMethodModel.fromJson(m as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint(
        '[SubscriptionService] fetchAllPaymentMethodsForAdmin failed: $e',
      );
      rethrow;
    }
  }

  Future<bool> savePaymentMethod(PaymentMethodModel method) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      final index = _demoPaymentMethods.indexWhere((m) => m.id == method.id);
      if (index == -1) {
        _demoPaymentMethods.add(method);
      } else {
        _demoPaymentMethods[index] = method;
      }
      return true;
    }

    try {
      final payload = {
        'name': method.name,
        'code': method.code,
        'account_number': method.accountNumber,
        'account_holder': method.accountHolder,
        'bank_name': method.bankName,
        'instructions': method.instructions,
        'reference_instructions': method.referenceInstructions,
        'is_active': method.isActive,
        'display_order': method.displayOrder,
      };
      if (method.id.isEmpty) {
        await client.from('payment_methods').insert(payload);
      } else {
        await client
            .from('payment_methods')
            .update(payload)
            .eq('id', method.id);
      }
      return true;
    } catch (e) {
      debugPrint('[SubscriptionService] savePaymentMethod failed: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // 3. STUDENT PAYMENT SUBMISSION & RECEIPT STORAGE
  // ==========================================================================

  Future<String?> uploadReceiptBytes({
    required String studentId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      return null;
    }
    try {
      final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final path =
          '$studentId/${DateTime.now().millisecondsSinceEpoch}_$safeName';
      await client.storage
          .from('payment-receipts')
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: false,
            ),
          );
      return path;
    } catch (e) {
      debugPrint('[SubscriptionService] uploadReceiptBytes failed: $e');
      return null;
    }
  }

  Future<String?> getReceiptSignedUrl(String storagePath) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      return null;
    }
    if (storagePath.startsWith('http://') ||
        storagePath.startsWith('https://')) {
      return storagePath;
    }
    try {
      final url = await client.storage
          .from('payment-receipts')
          .createSignedUrl(storagePath, 3600);
      return url;
    } catch (e) {
      debugPrint('[SubscriptionService] getReceiptSignedUrl failed: $e');
      return null;
    }
  }

  Future<bool> submitPayment({
    required String studentId,
    required String studentName,
    required String studentPhone,
    required String paymentMethodId,
    required String paymentMethodName,
    required double amount,
    required String currency,
    required String transactionReference,
    required DateTime paymentDate,
    String? receiptStoragePath,
    String? studentNote,
  }) async {
    final client = _client;
    final newPayment = PaymentModel(
      id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
      studentId: studentId,
      studentName: studentName,
      studentPhone: studentPhone,
      paymentMethodId: paymentMethodId,
      paymentMethodName: paymentMethodName,
      amount: amount,
      currency: currency,
      transactionReference: transactionReference,
      paymentDate: paymentDate,
      receiptStoragePath: receiptStoragePath,
      studentNote: studentNote,
      status: PaymentStatus.pending,
      createdAt: DateTime.now(),
    );

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      _demoPayments.insert(0, newPayment);
      _demoSubscriptions[studentId] = AnnualSubscriptionModel(
        id: 'sub_${DateTime.now().millisecondsSinceEpoch}',
        studentId: studentId,
        amount: amount,
        currency: currency,
        status: SubscriptionStatus.pending,
        bankName: paymentMethodName,
        transactionReference: transactionReference,
      );

      // Trigger Task 2 notification for pending submission
      await _notifService.createNotification(
        recipientUserId: studentId,
        title: 'Kaffaltiin Keessan Ergamerra (Payment Submitted)',
        message:
            'Kaffaltiin $amount $currency bulchiinsaan mirkaneessa eegaa jira. Yeroo mirkanaa\'u darsiileen hundi isiniif banamu.',
        category: NotificationCategory.payment,
      );
      return true;
    }

    try {
      await client.from('payments').insert({
        'student_id': studentId,
        'payment_method_id': paymentMethodId,
        'payment_method_name': paymentMethodName,
        'amount': amount,
        'currency': currency,
        'transaction_reference': transactionReference,
        'payment_date': paymentDate.toIso8601String(),
        'receipt_storage_path': receiptStoragePath,
        'student_note': studentNote,
        'status': 'pending',
      });

      // NOTE: annual_subscriptions state is managed by the admin approval/rejection
      // RPC only. Do NOT upsert subscription status from the Flutter client (B-5).

      return true;
    } catch (e) {
      debugPrint('[SubscriptionService] submitPayment failed: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // 4. STUDENT PAYMENT HISTORY
  // ==========================================================================

  Future<List<PaymentModel>> fetchStudentPaymentHistory(
    String studentId,
  ) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      return SupabaseConfig.demoDataEnabled
          ? _demoPayments.where((p) => p.studentId == studentId).toList()
          : [];
    }

    try {
      final data = await client
          .from('payments')
          .select('*')
          .eq('student_id', studentId)
          .order('payment_date', ascending: false);

      return (data as List<dynamic>)
          .map((p) => PaymentModel.fromJson(p as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('⚠️ Error fetching student payments: $e');
      return SupabaseConfig.demoDataEnabled
          ? _demoPayments.where((p) => p.studentId == studentId).toList()
          : [];
    }
  }

  // ==========================================================================
  // 5. ADMIN PAYMENT VERIFICATION DASHBOARD
  // ==========================================================================

  Future<List<PaymentModel>> fetchAllPaymentsForAdmin({
    PaymentStatus? filterStatus,
    String? searchQuery,
  }) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return [];
      var list = List<PaymentModel>.from(_demoPayments);
      if (filterStatus != null) {
        list = list.where((p) => p.status == filterStatus).toList();
      }
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.toLowerCase().trim();
        list = list.where((p) {
          final name = (p.studentName ?? '').toLowerCase();
          final phone = (p.studentPhone ?? '').toLowerCase();
          final ref = p.transactionReference.toLowerCase();
          return name.contains(q) || phone.contains(q) || ref.contains(q);
        }).toList();
      }
      return list;
    }

    try {
      dynamic query = client
          .from('payments')
          .select('*, profiles!student_id(full_name, phone_number)');

      if (filterStatus != null) {
        query = query.eq('status', filterStatus.toDbString());
      }

      final data = await query.order('created_at', ascending: false);
      var list = (data as List<dynamic>)
          .map((p) => PaymentModel.fromJson(p as Map<String, dynamic>))
          .toList();

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.toLowerCase().trim();
        list = list.where((p) {
          final name = (p.studentName ?? '').toLowerCase();
          final phone = (p.studentPhone ?? '').toLowerCase();
          final ref = p.transactionReference.toLowerCase();
          return name.contains(q) || phone.contains(q) || ref.contains(q);
        }).toList();
      }

      return list;
    } catch (e) {
      debugPrint('[SubscriptionService] fetchAllPaymentsForAdmin failed: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // 6. APPROVE & REJECT PAYMENT (Admin Only)
  // ==========================================================================

  Future<bool> approvePayment({
    required String paymentId,
    required String studentId,
    required String adminId,
    int durationMonths = 12,
  }) async {
    final client = _client;

    if (!SupabaseConfig.isConfigured || client == null) {
      // Approval is an authoritative database transition. Never simulate it
      // locally when the backend is unavailable.
      debugPrint(
        '[SubscriptionService] Payment approval unavailable: backend is not configured.',
      );
      return false;
    }

    // RPC-only: no direct-table fallback.
    // The DB function verifies auth.uid() == p_admin_id and DB role atomically.
    try {
      await client.rpc(
        'approve_student_payment',
        params: {
          'p_payment_id': paymentId,
          'p_admin_id': adminId,
          'p_duration_months': durationMonths,
        },
      );
      return true;
    } on PostgrestException catch (e) {
      debugPrint(
        '[SubscriptionService] approvePayment RPC failed: '
        'code=${e.code} message=${e.message}',
      );
      rethrow;
    } catch (e) {
      debugPrint('[SubscriptionService] approvePayment unexpected error: $e');
      rethrow;
    }
  }

  Future<bool> rejectPayment({
    required String paymentId,
    required String studentId,
    required String adminId,
    required String reason,
  }) async {
    final client = _client;
    final now = DateTime.now();

    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      final pIdx = _demoPayments.indexWhere((p) => p.id == paymentId);
      if (pIdx != -1) {
        _demoPayments[pIdx] = _demoPayments[pIdx].copyWith(
          status: PaymentStatus.rejected,
          rejectionReason: reason,
          verifiedBy: adminId,
          verifiedAt: now,
        );
      }

      _demoSubscriptions[studentId] = AnnualSubscriptionModel(
        id: 'sub_rejected_$studentId',
        studentId: studentId,
        amount: 500.0,
        currency: 'ETB',
        status: SubscriptionStatus.rejected,
        rejectionReason: reason,
      );

      // Trigger Task 2 notification to student
      await _notifService.createNotification(
        recipientUserId: studentId,
        title: 'Kaffaltiin Hin Fudhatamne (Payment Rejected)',
        message:
            'Kaffaltiin keessan sababa kanaan hin fudhatamne: $reason. Maaloo sirreessuun deebisaa ergaa.',
        category: NotificationCategory.payment,
      );
      return true;
    }

    // RPC-only: no direct-table fallback.
    // The DB function verifies auth.uid() == p_admin_id and DB role atomically.
    try {
      await client.rpc(
        'reject_student_payment',
        params: {
          'p_payment_id': paymentId,
          'p_admin_id': adminId,
          'p_rejection_reason': reason,
        },
      );
      return true;
    } on PostgrestException catch (e) {
      debugPrint(
        '[SubscriptionService] rejectPayment RPC failed: '
        'code=${e.code} message=${e.message}',
      );
      rethrow;
    } catch (e) {
      debugPrint('[SubscriptionService] rejectPayment unexpected error: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // 7. STUDENT SUBSCRIPTION STATUS
  // ==========================================================================

  Future<AnnualSubscriptionModel?> fetchStudentSubscription(
    String studentId,
  ) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      // A missing backend means subscription status is unknown, not approved.
      debugPrint(
        '[SubscriptionService] Subscription status unavailable: backend is not configured.',
      );
      return null;
    }

    try {
      final data = await client
          .from('annual_subscriptions')
          .select('*')
          .eq('student_id', studentId)
          .maybeSingle();

      if (data != null) {
        return AnnualSubscriptionModel.fromJson(data);
      }
      return null;
    } catch (e) {
      // Return null so the UI shows "status unavailable — try again"
      // rather than silently granting approved access to real students (C-3).
      debugPrint('[SubscriptionService] fetchStudentSubscription failed: $e');
      return null;
    }
  }
}
