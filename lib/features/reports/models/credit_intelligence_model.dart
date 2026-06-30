class CreditIntelligenceModel {
  final double totalOutstanding;
  final double totalCreditLimit;
  final double availableCredit;
  final double totalCreditIssued;
  final double totalCollected;
  final double collectionRate;

  final int creditCustomers;
  final int overdueCustomers;
  final int highRiskCustomers;

  const CreditIntelligenceModel({
    required this.totalOutstanding,
    required this.totalCreditLimit,
    required this.availableCredit,
    required this.totalCreditIssued,
    required this.totalCollected,
    required this.collectionRate,
    required this.creditCustomers,
    required this.overdueCustomers,
    required this.highRiskCustomers,
  });
}