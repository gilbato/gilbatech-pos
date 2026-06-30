class CustomerIntelligenceModel {
  final String topCustomer;
  final double topCustomerSpend;

  final String highestDebtor;
  final double highestDebt;

  final int totalCustomers;

  final double averageSpend;

  final double collectionRate;

  const CustomerIntelligenceModel({
    required this.topCustomer,
    required this.topCustomerSpend,
    required this.highestDebtor,
    required this.highestDebt,
    required this.totalCustomers,
    required this.averageSpend,
    required this.collectionRate,
  });
}