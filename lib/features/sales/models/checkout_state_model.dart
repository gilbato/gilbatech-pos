class CheckoutStateModel {
  final double subtotal;

  final double discountPercent;

  final double discountAmount;

  final double taxAmount;

  final double grandTotal;

  final double paid;

  final double remaining;

  final double change;

  const CheckoutStateModel({
    required this.subtotal,
    required this.discountPercent,
    required this.discountAmount,
    required this.taxAmount,
    required this.grandTotal,
    required this.paid,
    required this.remaining,
    required this.change,
  });

  CheckoutStateModel copyWith({
    double? subtotal,
    double? discountPercent,
    double? discountAmount,
    double? taxAmount,
    double? grandTotal,
    double? paid,
    double? remaining,
    double? change,
  }) {
    return CheckoutStateModel(
      subtotal:
          subtotal ?? this.subtotal,
      discountPercent:
          discountPercent ??
          this.discountPercent,
      discountAmount:
          discountAmount ??
          this.discountAmount,
      taxAmount:
          taxAmount ?? this.taxAmount,
      grandTotal:
          grandTotal ?? this.grandTotal,
      paid:
          paid ?? this.paid,
      remaining:
          remaining ?? this.remaining,
      change:
          change ?? this.change,
    );
  }
}