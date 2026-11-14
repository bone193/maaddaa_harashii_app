import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/models/annual_subscription_model.dart';
import '../../../core/models/payment_method_model.dart';
import '../../../core/models/payment_model.dart';
import '../../../core/models/subscription_model.dart';
import '../../../core/models/subscription_settings_model.dart';
import '../services/subscription_service.dart';

class SubscriptionProvider with ChangeNotifier {
  final SubscriptionService _service = SubscriptionService();

  // Start unconfigured — real values loaded from DB in loadInitialData().
  // Prevents showing "500 ETB configured" before the first DB fetch completes.
  SubscriptionSettingsModel _settings = const SubscriptionSettingsModel(
    annualFee: null,
    currency: 'ETB',
    isConfigured: false,
    durationMonths: 12,
    subscriptionStartPolicy: 'approval_date',
    notes: '',
  );

  List<PaymentMethodModel> _paymentMethods = [];
  List<PaymentModel> _studentPayments = [];
  List<PaymentModel> _adminPayments = [];
  AnnualSubscriptionModel? _currentSubscription;

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  PaymentStatus? _adminFilterStatus;
  String _adminSearchQuery = '';

  SubscriptionSettingsModel get settings => _settings;
  List<PaymentMethodModel> get paymentMethods => _paymentMethods;
  List<PaymentModel> get studentPayments => _studentPayments;
  List<PaymentModel> get adminPayments => _adminPayments;
  AnnualSubscriptionModel? get currentSubscription => _currentSubscription;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  PaymentStatus? get adminFilterStatus => _adminFilterStatus;
  String get adminSearchQuery => _adminSearchQuery;

  bool get isSubscribed =>
      _currentSubscription != null && _currentSubscription!.isApproved;
  bool get isPendingReview =>
      _currentSubscription != null && _currentSubscription!.isPending;
  bool get isRejected =>
      _currentSubscription != null && _currentSubscription!.isRejected;
  bool get isExpired =>
      _currentSubscription != null && _currentSubscription!.isExpired;

  // Stats for Admin Dashboard
  int get totalPaymentsCount => _adminPayments.length;
  int get pendingPaymentsCount =>
      _adminPayments.where((p) => p.isPending).length;
  int get approvedPaymentsCount =>
      _adminPayments.where((p) => p.isApproved).length;
  int get rejectedPaymentsCount =>
      _adminPayments.where((p) => p.isRejected).length;
  double get totalRevenue => _adminPayments
      .where((p) => p.isApproved)
      .fold(0.0, (sum, p) => sum + p.amount);

  SubscriptionPlanModel get currentPlan => SubscriptionPlanModel(
        id: 'plan_annual',
        title: 'Kaffaltii Waggaa (Annual Subscription)',
        price: _settings.annualFee ?? 0.0,
        currency: _settings.currency,
        durationMonths: '${_settings.durationMonths}',
        benefits: const [
          'Darsiilee hunda (Aqidah, Fiqh, Siiraa) daangaa malee dhaggeeffachuu',
          'Barreeffamoota, PDF, fi Viidiyoo darsiiwwanii hunda banuu',
          'Sagalee (Audio) fi Kitaabota bilbilatti fe\'achuu (Offline)',
          'Barsiisotaaf gaaffii dhiyeessuu fi deebii dhuunfaa argachuu (Q&A)',
          'Qormaata seera qabeessa fudhachuu fi ragaa xumuraa argachuu',
        ],
        bankAccounts: [
          BankAccountInfo(
            bankName: 'Commercial Bank of Ethiopia (CBE)',
            accountHolder: 'MAADDAA HARAASHII SHEEKH ADAM TUULA',
            accountNumber: '1000123456789',
          ),
          BankAccountInfo(
            bankName: 'Awash Bank',
            accountHolder: 'MAADDAA HARAASHII',
            accountNumber: '01320987654321',
          ),
          BankAccountInfo(
            bankName: 'Telebirr',
            accountHolder: 'Sheekh Dawid Mohammed Shune',
            accountNumber: '0911223344',
          ),
        ],
      );

  SubscriptionProvider() {
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    _isLoading = true;
    notifyListeners();
    try {
      _settings = await _service.fetchSubscriptionSettings();
      _paymentMethods = await _service.fetchActivePaymentMethods();
    } catch (e) {
      debugPrint('⚠️ Error loading subscription initial data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load student data (subscription status & payment history)
  Future<void> loadStudentData(String studentId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _settings = await _service.fetchSubscriptionSettings();
      _paymentMethods = await _service.fetchActivePaymentMethods();
      _currentSubscription =
          await _service.fetchStudentSubscription(studentId);
      _studentPayments = await _service.fetchStudentPaymentHistory(studentId);
    } catch (e) {
      _errorMessage = 'Rakkoo kaffaltii sakatta\'uu: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load admin data (all payments, methods & settings)
  Future<void> loadAdminData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _settings = await _service.fetchSubscriptionSettings();
      _paymentMethods = await _service.fetchAllPaymentMethodsForAdmin();
      _adminPayments = await _service.fetchAllPaymentsForAdmin(
        filterStatus: _adminFilterStatus,
        searchQuery: _adminSearchQuery,
      );
    } catch (e) {
      _errorMessage = 'Rakkoo kaffaltii bulchaa: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setAdminFilterStatus(PaymentStatus? status) {
    _adminFilterStatus = status;
    loadAdminData();
  }

  void setAdminSearchQuery(String query) {
    _adminSearchQuery = query;
    loadAdminData();
  }

  /// Submit a new payment from student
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
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    final success = await _service.submitPayment(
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
    );

    if (success) {
      await loadStudentData(studentId);
    } else {
      _errorMessage = 'Kaffaltiin hin ergamne. Maaloo deebisaa yaalaa.';
    }

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  /// Backward compatible submitReceipt method
  Future<bool> submitReceipt({
    required String studentId,
    required String studentName,
    required String studentPhone,
    required String bankName,
    required String transactionReference,
    required double amount,
    String? receiptImagePath,
  }) async {
    return submitPayment(
      studentId: studentId,
      studentName: studentName,
      studentPhone: studentPhone,
      paymentMethodId: 'pm_custom',
      paymentMethodName: bankName,
      amount: amount,
      currency: _settings.currency,
      transactionReference: transactionReference,
      paymentDate: DateTime.now(),
      receiptStoragePath: receiptImagePath,
    );
  }

  /// Admin approve payment
  Future<bool> adminApprovePayment({
    required String paymentId,
    required String studentId,
    required String adminId,
    int durationMonths = 12,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _service.approvePayment(
        paymentId: paymentId,
        studentId: studentId,
        adminId: adminId,
        durationMonths: durationMonths,
      );
      if (success) {
        await loadAdminData();
      }
      return success;
    } on PostgrestException catch (e) {
      _errorMessage = e.message.isNotEmpty
          ? e.message
          : 'Mirkaaneessaan kaffaltii hin milkoofne. Deebisaa yaalaa.';
      return false;
    } catch (e) {
      _errorMessage = 'Rakkoon darbuu dhabe. Deebisaa yaalaa.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Admin reject payment
  Future<bool> adminRejectPayment({
    required String paymentId,
    required String studentId,
    required String adminId,
    required String reason,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _service.rejectPayment(
        paymentId: paymentId,
        studentId: studentId,
        adminId: adminId,
        reason: reason,
      );
      if (success) {
        await loadAdminData();
      }
      return success;
    } on PostgrestException catch (e) {
      _errorMessage = e.message.isNotEmpty
          ? e.message
          : 'Didu kaffaltii hin milkoofne. Deebisaa yaalaa.';
      return false;
    } catch (e) {
      _errorMessage = 'Rakkoon darbuu dhabe. Deebisaa yaalaa.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Admin update settings
  Future<bool> adminUpdateSettings(SubscriptionSettingsModel newSettings) async {
    _isLoading = true;
    notifyListeners();

    final success = await _service.updateSubscriptionSettings(newSettings);
    if (success) {
      _settings = newSettings;
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<bool> adminSavePaymentMethod(PaymentMethodModel method) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    final success = await _service.savePaymentMethod(method);
    if (success) {
      _paymentMethods = await _service.fetchAllPaymentMethodsForAdmin();
    } else {
      _errorMessage = 'Malli kaffaltii kuusuu hin dandeenye.';
    }
    _isLoading = false;
    notifyListeners();
    return success;
  }
}
