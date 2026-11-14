import 'user_model.dart';

class SubscriptionPlanModel {
  final String id;
  final String title;
  final double price;
  final String currency;
  final String durationMonths;
  final List<String> benefits;
  final List<BankAccountInfo> bankAccounts;

  SubscriptionPlanModel({
    required this.id,
    required this.title,
    required this.price,
    required this.currency,
    required this.durationMonths,
    required this.benefits,
    required this.bankAccounts,
  });
}

class BankAccountInfo {
  final String bankName;
  final String accountHolder;
  final String accountNumber;

  BankAccountInfo({
    required this.bankName,
    required this.accountHolder,
    required this.accountNumber,
  });
}

class PaymentReceiptSubmission {
  final String id;
  final String studentId;
  final String studentName;
  final String studentPhone;
  final String bankName;
  final String transactionReference;
  final double amountPaid;
  final String? receiptImageUrl;
  final DateTime submittedAt;
  final SubscriptionStatus status;
  final String? rejectionReason;

  PaymentReceiptSubmission({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentPhone,
    required this.bankName,
    required this.transactionReference,
    required this.amountPaid,
    this.receiptImageUrl,
    required this.submittedAt,
    this.status = SubscriptionStatus.pending,
    this.rejectionReason,
  });
}
