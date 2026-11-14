class PaymentMethodModel {
  final String id;
  final String name;
  final String code;
  final String? accountNumber;
  final String? accountHolder;
  final String? bankName;
  final String? instructions;
  final String? referenceInstructions;
  final bool isActive;
  final int displayOrder;
  final DateTime? createdAt;

  const PaymentMethodModel({
    required this.id,
    required this.name,
    required this.code,
    this.accountNumber,
    this.accountHolder,
    this.bankName,
    this.instructions,
    this.referenceInstructions,
    this.isActive = true,
    this.displayOrder = 1,
    this.createdAt,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      accountNumber: json['account_number'] as String?,
      accountHolder: json['account_holder'] as String?,
      bankName: json['bank_name'] as String?,
      instructions: json['instructions'] as String?,
      referenceInstructions: json['reference_instructions'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 1,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      if (accountNumber != null) 'account_number': accountNumber,
      if (accountHolder != null) 'account_holder': accountHolder,
      if (bankName != null) 'bank_name': bankName,
      if (instructions != null) 'instructions': instructions,
      if (referenceInstructions != null)
        'reference_instructions': referenceInstructions,
      'is_active': isActive,
      'display_order': displayOrder,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  PaymentMethodModel copyWith({
    String? id,
    String? name,
    String? code,
    String? accountNumber,
    String? accountHolder,
    String? bankName,
    String? instructions,
    String? referenceInstructions,
    bool? isActive,
    int? displayOrder,
    DateTime? createdAt,
  }) {
    return PaymentMethodModel(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      accountNumber: accountNumber ?? this.accountNumber,
      accountHolder: accountHolder ?? this.accountHolder,
      bankName: bankName ?? this.bankName,
      instructions: instructions ?? this.instructions,
      referenceInstructions:
          referenceInstructions ?? this.referenceInstructions,
      isActive: isActive ?? this.isActive,
      displayOrder: displayOrder ?? this.displayOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
