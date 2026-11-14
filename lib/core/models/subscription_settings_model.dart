class SubscriptionSettingsModel {
  final String? id;
  final double? annualFee;
  final String currency;
  final bool isConfigured;
  final int durationMonths;
  final String subscriptionStartPolicy;
  final String? notes;
  final String? updatedBy;
  final DateTime? updatedAt;

  const SubscriptionSettingsModel({
    this.id,
    this.annualFee,
    this.currency = 'ETB',
    this.isConfigured = false,
    this.durationMonths = 12,
    this.subscriptionStartPolicy = 'approval_date',
    this.notes,
    this.updatedBy,
    this.updatedAt,
  });

  factory SubscriptionSettingsModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionSettingsModel(
      id: json['id']?.toString(),
      annualFee: (json['annual_fee'] as num?)?.toDouble() ??
          (json['amount'] as num?)?.toDouble(),
      currency: json['currency'] as String? ?? 'ETB',
      isConfigured: json['is_configured'] as bool? ?? false,
      durationMonths: (json['duration_months'] as num?)?.toInt() ?? 12,
      subscriptionStartPolicy:
          json['subscription_start_policy'] as String? ?? 'approval_date',
      notes: json['notes'] as String?,
      updatedBy: json['updated_by']?.toString(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (annualFee != null) 'annual_fee': annualFee,
      'currency': currency,
      'is_configured': isConfigured,
      'duration_months': durationMonths,
      'subscription_start_policy': subscriptionStartPolicy,
      if (notes != null) 'notes': notes,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  SubscriptionSettingsModel copyWith({
    String? id,
    double? annualFee,
    String? currency,
    bool? isConfigured,
    int? durationMonths,
    String? subscriptionStartPolicy,
    String? notes,
    String? updatedBy,
    DateTime? updatedAt,
  }) {
    return SubscriptionSettingsModel(
      id: id ?? this.id,
      annualFee: annualFee ?? this.annualFee,
      currency: currency ?? this.currency,
      isConfigured: isConfigured ?? this.isConfigured,
      durationMonths: durationMonths ?? this.durationMonths,
      subscriptionStartPolicy:
          subscriptionStartPolicy ?? this.subscriptionStartPolicy,
      notes: notes ?? this.notes,
      updatedBy: updatedBy ?? this.updatedBy,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
