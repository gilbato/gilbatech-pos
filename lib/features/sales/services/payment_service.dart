import '../models/payment_model.dart';

class PaymentService {
  const PaymentService();

  //////////////////////////////////////////////////
  // CREATE PAYMENT
  //////////////////////////////////////////////////

  PaymentModel createPayment({
    required PaymentMethod method,
    required double amount,
    String reference = '',
    String customerId = '',
    String customerName = '',
    String customerPhone = '',
    DateTime? dueDate,
    bool isCreditPayment = false,
    String approvedBy = '',
  }) {
    return PaymentModel(
      method: method,
      amount: amount,
      reference: reference,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      dueDate: dueDate,
      isCreditPayment: isCreditPayment,
      approvedBy: approvedBy,
      createdAt: DateTime.now(),
    );
  }

  //////////////////////////////////////////////////
  // TOTAL PAID
  //////////////////////////////////////////////////

  double calculatePaid(
    List<PaymentModel> payments,
  ) {
    return payments.fold(
      0.0,
      (sum, payment) =>
          sum + payment.amount,
    );
  }

  //////////////////////////////////////////////////
  // REMAINING
  //////////////////////////////////////////////////

  double calculateRemaining({
    required double total,
    required double paid,
  }) {
    final value = total - paid;

    return value < 0 ? 0 : value;
  }

  //////////////////////////////////////////////////
  // CHANGE
  //////////////////////////////////////////////////

  double calculateChange({
    required double total,
    required double paid,
  }) {
    final value = paid - total;

    return value > 0 ? value : 0;
  }

  //////////////////////////////////////////////////
  // PAYMENT METHOD TOTAL
  //////////////////////////////////////////////////

  double methodTotal({
    required List<PaymentModel> payments,
    required PaymentMethod method,
  }) {
    return payments
        .where((p) => p.method == method)
        .fold(
          0.0,
          (sum, payment) =>
              sum + payment.amount,
        );
  }
}