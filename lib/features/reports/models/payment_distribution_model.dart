class PaymentDistributionModel {
  final double cash;
  final double mobileMoney;
  final double bank;
  final double card;
  final double credit;

  const PaymentDistributionModel({
    required this.cash,
    required this.mobileMoney,
    required this.bank,
    required this.card,
    required this.credit,
  });

  double get total =>
      cash +
      mobileMoney +
      bank +
      card +
      credit;

  double percentage(
    double value,
  ) {
    if (total <= 0) {
      return 0;
    }

    return (value / total) * 100;
  }
}