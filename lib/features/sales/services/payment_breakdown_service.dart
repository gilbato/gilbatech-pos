import '../models/payment_model.dart';

class PaymentBreakdownService {
  const PaymentBreakdownService();

  double cash(
    List<PaymentModel> payments,
  ) {
    return _method(
      payments,
      PaymentMethod.cash,
    );
  }

  double mobile(
    List<PaymentModel> payments,
  ) {
    return _method(
      payments,
      PaymentMethod.mobileMoney,
    );
  }

  double bank(
    List<PaymentModel> payments,
  ) {
    return _method(
      payments,
      PaymentMethod.bank,
    );
  }

  double card(
    List<PaymentModel> payments,
  ) {
    return _method(
      payments,
      PaymentMethod.card,
    );
  }

  double credit(
    List<PaymentModel> payments,
  ) {
    return _method(
      payments,
      PaymentMethod.credit,
    );
  }

  double _method(
    List<PaymentModel> payments,
    PaymentMethod method,
  ) {
    return payments
        .where(
          (e) => e.method == method,
        )
        .fold(
          0.0,
          (sum, e) =>
              sum + e.amount,
        );
  }
}