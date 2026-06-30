import '../models/payment_distribution_model.dart';

class PaymentDistributionService {
  Future<PaymentDistributionModel>
      getDistribution() async {
    double cash = 0;
    double mobile = 0;
    double bank = 0;
    double card = 0;
    double credit = 0;

    // Loop through sales

    // Example:
    //
    // for (final sale in sales)
    // {
    //   for (final payment in sale.payments)
    //   {
    //     switch(payment.method)
    //   }
    // }

    return PaymentDistributionModel(
      cash: cash,
      mobileMoney: mobile,
      bank: bank,
      card: card,
      credit: credit,
    );
  }
}