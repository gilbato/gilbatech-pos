import '../models/credit_policy_model.dart';

class CreditPolicyService {
  CreditPolicyService._();

  static Future<bool>
      isCreditEnabled() async {
    return true;
  }

  static Future<CreditPolicyModel>
      getPolicy() async {
    return const CreditPolicyModel(
      cashierLimit: 100000,
      managerLimit: 500000,
      ownerLimit: 1000000,
      requireManagerApproval: false,
      enableAutoApproval: true,
    );
  }

  static Future<bool>
      canIssueCredit(
    dynamic customer,
  ) async {
    return true;
  }
}