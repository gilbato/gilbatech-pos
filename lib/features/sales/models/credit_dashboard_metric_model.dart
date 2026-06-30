class CreditDashboardMetricModel {

  final double outstanding;

  final double overdue;

  final double collectedToday;

  final double collectedMonth;

  final int customersWithDebt;

  final int activeLoans;

  const CreditDashboardMetricModel({

    required this.outstanding,

    required this.overdue,

    required this.collectedToday,

    required this.collectedMonth,

    required this.customersWithDebt,

    required this.activeLoans,
  });
}