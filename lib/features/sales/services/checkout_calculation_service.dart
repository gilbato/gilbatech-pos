import '../models/checkout_totals_model.dart';

class CheckoutCalculationService {
  const CheckoutCalculationService();

  CheckoutTotalsModel calculate({
    required double subtotal,
    required double discountPercent,
    required bool enableTax,
    required double taxPercent,
  }) {
    final double discountAmount =
        subtotal * (discountPercent / 100);

    final double taxableAmount =
        subtotal - discountAmount;

    final double taxAmount = enableTax
        ? taxableAmount * (taxPercent / 100)
        : 0;

    final double grandTotal =
        taxableAmount + taxAmount;

    return CheckoutTotalsModel(
      subtotal: subtotal,
      discountPercent: discountPercent,
      discountAmount: discountAmount,
      taxableAmount: taxableAmount,
      taxAmount: taxAmount,
      grandTotal: grandTotal,
    );
  }
}