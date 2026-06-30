class CheckoutTotalsModel {
  final double subtotal;

  final double discountPercent;

  final double discountAmount;

  final double taxableAmount;

  final double taxAmount;

  final double grandTotal;

  const CheckoutTotalsModel({
    required this.subtotal,
    required this.discountPercent,
    required this.discountAmount,
    required this.taxableAmount,
    required this.taxAmount,
    required this.grandTotal,
  });
}