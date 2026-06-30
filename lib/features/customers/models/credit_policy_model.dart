class CreditPolicyModel {
  final double cashierLimit;
  final double managerLimit;
  final double ownerLimit;

  final bool requireManagerApproval;
  final bool enableAutoApproval;

  const CreditPolicyModel({
    required this.cashierLimit,
    required this.managerLimit,
    required this.ownerLimit,
    required this.requireManagerApproval,
    required this.enableAutoApproval,
  });
}