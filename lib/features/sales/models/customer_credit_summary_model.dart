class CustomerCreditSummaryModel {

  //////////////////////////////////////////////////
  // CUSTOMER
  //////////////////////////////////////////////////

  final String customerId;

  final String customerName;

  final String customerPhone;

  //////////////////////////////////////////////////
  // CREDIT
  //////////////////////////////////////////////////

  final double outstandingBalance;

  final double creditLimit;

  final double availableCredit;

  final int activeLoans;

  final int overdueLoans;

  //////////////////////////////////////////////////
  // RISK
  //////////////////////////////////////////////////

  final String riskLevel;

  //////////////////////////////////////////////////
  // HISTORY
  //////////////////////////////////////////////////

  final DateTime? lastCreditDate;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const CustomerCreditSummaryModel({

    required this.customerId,

    required this.customerName,

    required this.customerPhone,

    required this.outstandingBalance,

    required this.creditLimit,

    required this.availableCredit,

    required this.activeLoans,

    required this.overdueLoans,

    required this.riskLevel,

    this.lastCreditDate,
  });

  //////////////////////////////////////////////////
  // HELPERS
  //////////////////////////////////////////////////

  bool get hasDebt =>
      outstandingBalance > 0;

  bool get hasOverdueLoans =>
      overdueLoans > 0;

  bool get isHighRisk =>
      riskLevel == 'HIGH';

  bool get isMediumRisk =>
      riskLevel == 'MEDIUM';

  bool get isLowRisk =>
      riskLevel == 'LOW';

  bool get isBlocked =>
      riskLevel == 'BLOCKED';
}