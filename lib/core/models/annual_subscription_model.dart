import 'user_model.dart';

class AnnualSubscriptionModel {
  final String id;
  final String studentId;
  final double amount;
  final String currency;
  final SubscriptionStatus status;
  final DateTime? startDate;
  final DateTime? expiryDate;
  final String? rejectionReason;
  final String? bankName;
  final String? transactionReference;
  final String? receiptStoragePath;
  final String? approvedBy;
  final DateTime? approvedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AnnualSubscriptionModel({
    required this.id,
    required this.studentId,
    required this.amount,
    this.currency = 'ETB',
    this.status = SubscriptionStatus.none,
    this.startDate,
    this.expiryDate,
    this.rejectionReason,
    this.bankName,
    this.transactionReference,
    this.receiptStoragePath,
    this.approvedBy,
    this.approvedAt,
    this.createdAt,
    this.updatedAt,
  });

  bool get isApproved =>
      status == SubscriptionStatus.approved &&
      expiryDate != null &&
      expiryDate!.isAfter(DateTime.now());

  bool get isPending => status == SubscriptionStatus.pending;
  bool get isRejected => status == SubscriptionStatus.rejected;
  bool get isExpired =>
      status == SubscriptionStatus.expired ||
      (status == SubscriptionStatus.approved &&
          expiryDate != null &&
          expiryDate!.isBefore(DateTime.now()));

  int get daysRemaining {
    if (expiryDate == null) return 0;
    final diff = expiryDate!.difference(DateTime.now()).inDays;
    return diff > 0 ? diff : 0;
  }

  factory AnnualSubscriptionModel.fromJson(Map<String, dynamic> json) {
    return AnnualSubscriptionModel(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'ETB',
      status: UserModel.parseSubStatus(json['status'] as String?),
      startDate: json['start_date'] != null
          ? DateTime.tryParse(json['start_date'] as String)
          : null,
      expiryDate: json['expiry_date'] != null
          ? DateTime.tryParse(json['expiry_date'] as String)
          : null,
      rejectionReason: json['rejection_reason'] as String?,
      bankName: json['bank_name'] as String?,
      transactionReference: json['transaction_reference'] as String?,
      receiptStoragePath: json['receipt_storage_path'] as String?,
      approvedBy: json['approved_by']?.toString(),
      approvedAt: json['approved_at'] != null
          ? DateTime.tryParse(json['approved_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'amount': amount,
      'currency': currency,
      'status': status.name,
      if (startDate != null) 'start_date': startDate!.toIso8601String(),
      if (expiryDate != null) 'expiry_date': expiryDate!.toIso8601String(),
      if (rejectionReason != null) 'rejection_reason': rejectionReason,
      if (bankName != null) 'bank_name': bankName,
      if (transactionReference != null)
        'transaction_reference': transactionReference,
      if (receiptStoragePath != null)
        'receipt_storage_path': receiptStoragePath,
      if (approvedBy != null) 'approved_by': approvedBy,
      if (approvedAt != null) 'approved_at': approvedAt!.toIso8601String(),
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }
}
