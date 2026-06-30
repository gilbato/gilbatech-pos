class CreditLimitResult {

  final bool approved;

  final String reason;

  final double currentDebt;

  final double creditLimit;

  final double availableCredit;

  const CreditLimitResult({

    required this.approved,

    required this.reason,

    required this.currentDebt,

    required this.creditLimit,

    required this.availableCredit,
  });
}