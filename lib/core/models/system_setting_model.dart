class AnnualFeeSettingModel {
  final bool isConfigured;
  final double? amount;
  final String currency;
  final String? message;
  final String? notes;

  const AnnualFeeSettingModel({
    this.isConfigured = false,
    this.amount,
    this.currency = 'ETB',
    this.message,
    this.notes,
  });

  factory AnnualFeeSettingModel.fromJson(Map<String, dynamic> json) {
    return AnnualFeeSettingModel(
      isConfigured: json['is_configured'] as bool? ?? false,
      amount: (json['amount'] as num?)?.toDouble(),
      currency: json['currency'] as String? ?? 'ETB',
      message: json['message'] as String?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'is_configured': isConfigured,
      if (amount != null) 'amount': amount,
      'currency': currency,
      if (message != null) 'message': message,
      if (notes != null) 'notes': notes,
    };
  }

  AnnualFeeSettingModel copyWith({
    bool? isConfigured,
    double? amount,
    String? currency,
    String? message,
    String? notes,
  }) {
    return AnnualFeeSettingModel(
      isConfigured: isConfigured ?? this.isConfigured,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      message: message ?? this.message,
      notes: notes ?? this.notes,
    );
  }
}
