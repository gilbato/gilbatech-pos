import '../models/payment_model.dart';

class PaymentMapperService {
  const PaymentMapperService();

  double cash(
    List<PaymentModel> payments,
  ) {
    return _sum(
      payments,
      PaymentMethod.cash,
    );
  }

  double mobile(
    List<PaymentModel> payments,
  ) {
    return _sum(
      payments,
      PaymentMethod.mobileMoney,
    );
  }

  double bank(
    List<PaymentModel> payments,
  ) {
    return _sum(
      payments,
      PaymentMethod.bank,
    );
  }

  double card(
    List<PaymentModel> payments,
  ) {
    return _sum(
      payments,
      PaymentMethod.card,
    );
  }

  double credit(
    List<PaymentModel> payments,
  ) {
    return _sum(
      payments,
      PaymentMethod.credit,
    );
  }

  double _sum(
    List<PaymentModel> payments,
    PaymentMethod method,
  ) {
    return payments
        .where(
          (e) => e.method == method,
        )
        .fold(
          0.0,
          (sum, payment) =>
              sum + payment.amount,
        );
  }
}