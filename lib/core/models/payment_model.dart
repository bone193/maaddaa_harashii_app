enum PaymentStatus {
  unpaid,
  pending,
  approved,
  rejected,
  expired;

  static PaymentStatus fromString(String? val) {
    switch (val?.toLowerCase()) {
      case 'pending':
        return PaymentStatus.pending;
      case 'approved':
        return PaymentStatus.approved;
      case 'rejected':
        return PaymentStatus.rejected;
      case 'expired':
        return PaymentStatus.expired;
      default:
        return PaymentStatus.unpaid;
    }
  }

  String toDbString() => name;
}

class PaymentModel {
  final String id;
  final String studentId;
  final String? studentName;
  final String? studentPhone;
  final String? paymentMethodId;
  final String paymentMethodName;
  final double amount;
  final String currency;
  final String transactionReference;
  final DateTime paymentDate;
  final String? receiptStoragePath;
  final String? studentNote;
  final PaymentStatus status;
  final String? rejectionReason;
  final String? verifiedBy;
  final DateTime? verifiedAt;
  final DateTime? createdAt;

  const PaymentModel({
    required this.id,
    required this.studentId,
    this.studentName,
    this.studentPhone,
    this.paymentMethodId,
    required this.paymentMethodName,
    required this.amount,
    this.currency = 'ETB',
    required this.transactionReference,
    required this.paymentDate,
    this.receiptStoragePath,
    this.studentNote,
    this.status = PaymentStatus.pending,
    this.rejectionReason,
    this.verifiedBy,
    this.verifiedAt,
    this.createdAt,
  });

  bool get isApproved => status == PaymentStatus.approved;
  bool get isPending => status == PaymentStatus.pending;
  bool get isRejected => status == PaymentStatus.rejected;
  bool get isExpired => status == PaymentStatus.expired;
  bool get isUnpaid => status == PaymentStatus.unpaid;

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      studentName: json['profiles']?['full_name'] as String? ??
          json['student_name'] as String?,
      studentPhone: json['profiles']?['phone_number'] as String? ??
          json['student_phone'] as String?,
      paymentMethodId: json['payment_method_id']?.toString(),
      paymentMethodName: json['payment_method_name'] as String? ??
          json['bank_name'] as String? ??
          'Telebirr',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'ETB',
      transactionReference:
          json['transaction_reference'] as String? ?? 'TXN000',
      paymentDate: json['payment_date'] != null
          ? DateTime.tryParse(json['payment_date'] as String) ?? DateTime.now()
          : DateTime.now(),
      receiptStoragePath: json['receipt_storage_path'] as String?,
      studentNote: json['student_note'] as String?,
      status: PaymentStatus.fromString(json['status'] as String?),
      rejectionReason: json['rejection_reason'] as String?,
      verifiedBy: json['verified_by']?.toString(),
      verifiedAt: json['verified_at'] != null
          ? DateTime.tryParse(json['verified_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      if (paymentMethodId != null) 'payment_method_id': paymentMethodId,
      'payment_method_name': paymentMethodName,
      'amount': amount,
      'currency': currency,
      'transaction_reference': transactionReference,
      'payment_date': paymentDate.toIso8601String(),
      if (receiptStoragePath != null)
        'receipt_storage_path': receiptStoragePath,
      if (studentNote != null) 'student_note': studentNote,
      'status': status.toDbString(),
      if (rejectionReason != null) 'rejection_reason': rejectionReason,
      if (verifiedBy != null) 'verified_by': verifiedBy,
      if (verifiedAt != null) 'verified_at': verifiedAt!.toIso8601String(),
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  PaymentModel copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? studentPhone,
    String? paymentMethodId,
    String? paymentMethodName,
    double? amount,
    String? currency,
    String? transactionReference,
    DateTime? paymentDate,
    String? receiptStoragePath,
    String? studentNote,
    PaymentStatus? status,
    String? rejectionReason,
    String? verifiedBy,
    DateTime? verifiedAt,
    DateTime? createdAt,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      studentPhone: studentPhone ?? this.studentPhone,
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      paymentMethodName: paymentMethodName ?? this.paymentMethodName,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      transactionReference: transactionReference ?? this.transactionReference,
      paymentDate: paymentDate ?? this.paymentDate,
      receiptStoragePath: receiptStoragePath ?? this.receiptStoragePath,
      studentNote: studentNote ?? this.studentNote,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
