import 'package:flutter/foundation.dart';

//////////////////////////////////////////////////
// CUSTOMERS
//////////////////////////////////////////////////

import '../../customers/models/customer_model.dart';

import '../../customers/services/customer_service.dart';

import '../../customers/services/customer_credit_control_service.dart';

import '../../customers/services/credit_policy_service.dart';

import '../../customers/services/credit_approval_service.dart';

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

import '../models/sale_model.dart';

class CreditSaleIntegrationService {
  CreditSaleIntegrationService._();

  //////////////////////////////////////////////////
  // VALIDATE CREDIT SALE
  //////////////////////////////////////////////////

  static Future<String?>
      validateCreditSale({
    required CustomerModel
        customer,

    required double amount,

    required String userRole,
  }) async {
    try {
      //////////////////////////////////////////////////
      // CREDIT ENABLED
      //////////////////////////////////////////////////

      final enabled =
          await CreditPolicyService
              .isCreditEnabled();

      if (!enabled) {
        return 'Credit sales are disabled';
      }

      //////////////////////////////////////////////////
      // BLOCKED
      //////////////////////////////////////////////////

      if (customer.isBlocked) {
        return 'Customer account is blocked';
      }

      //////////////////////////////////////////////////
      // OVERDUE
      //////////////////////////////////////////////////

      if (customer
          .hasOverdueDebt) {
        return 'Customer has overdue unpaid balances';
      }

      //////////////////////////////////////////////////
      // INVALID
      //////////////////////////////////////////////////

      if (amount <= 0) {
        return 'Invalid credit amount';
      }

      //////////////////////////////////////////////////
      // POLICY
      //////////////////////////////////////////////////

      final policy =
          await CreditPolicyService
              .getPolicy();

      //////////////////////////////////////////////////
      // CURRENT
      //////////////////////////////////////////////////

      final projected =
          customer
                  .outstandingBalance +
              amount;

      //////////////////////////////////////////////////
      // ROLE LIMITS
      //////////////////////////////////////////////////

      switch (userRole
          .toLowerCase()) {
        //////////////////////////////////////////////////
        // CASHIER
        //////////////////////////////////////////////////

        case 'cashier':
          if (projected >
              policy
                  .cashierLimit) {
            return 'Credit exceeds cashier authorization limit';
          }
          break;

        //////////////////////////////////////////////////
        // MANAGER
        //////////////////////////////////////////////////

        case 'manager':
          if (projected >
              policy
                  .managerLimit) {
            return 'Credit exceeds manager authorization limit';
          }
          break;

        //////////////////////////////////////////////////
        // OWNER
        //////////////////////////////////////////////////

        case 'owner':
          if (projected >
              policy
                  .ownerLimit) {
            return 'Credit exceeds owner authorization limit';
          }
          break;
      }

      //////////////////////////////////////////////////
      // SUCCESS
      //////////////////////////////////////////////////

      return null;
    } catch (e) {
      return 'Credit validation failed';
    }
  }

  //////////////////////////////////////////////////
  // REQUIRES APPROVAL
  //////////////////////////////////////////////////

  static Future<bool>
      requiresApproval({
    required double amount,

    required String userRole,
  }) async {
    try {
      //////////////////////////////////////////////////
      // POLICY
      //////////////////////////////////////////////////

      final policy =
          await CreditPolicyService
              .getPolicy();

      //////////////////////////////////////////////////
      // DISABLED
      //////////////////////////////////////////////////

      if (!policy
          .requireManagerApproval) {
        return false;
      }

      //////////////////////////////////////////////////
      // OWNER
      //////////////////////////////////////////////////

      if (userRole
              .toLowerCase() ==
          'owner') {
        return false;
      }

      //////////////////////////////////////////////////
      // CASHIER
      //////////////////////////////////////////////////

      if (userRole
              .toLowerCase() ==
          'cashier' &&
          amount >
              policy
                  .cashierLimit) {
        return true;
      }

      //////////////////////////////////////////////////
      // MANAGER
      //////////////////////////////////////////////////

      if (userRole
              .toLowerCase() ==
          'manager' &&
          amount >
              policy
                  .managerLimit) {
        return true;
      }

      return false;
    } catch (_) {
      return false;
    }
  }

  //////////////////////////////////////////////////
  // CREATE APPROVAL
  //////////////////////////////////////////////////

  static Future<void>
      createApprovalRequest({
    required CustomerModel
        customer,

    required SaleModel sale,

    required double amount,

    required String requestedBy,

    required String requesterRole,
  }) async {
    try {
      await CreditApprovalService
          .createApprovalRequest(
        //////////////////////////////////////////////////
        // CUSTOMER
        //////////////////////////////////////////////////

        customerId:
            customer.id,

        customerName:
            customer.fullName,

        //////////////////////////////////////////////////
        // SALE
        //////////////////////////////////////////////////

        saleId: sale.id,

        receiptNumber:
            sale.receiptNumber,

        //////////////////////////////////////////////////
        // REQUEST
        //////////////////////////////////////////////////

        requestedAmount:
            amount,

        //////////////////////////////////////////////////
        // REQUESTED BY
        //////////////////////////////////////////////////

        requestedBy:
            requestedBy,

        requesterRole:
            requesterRole,

        //////////////////////////////////////////////////
        // NOTES
        //////////////////////////////////////////////////

        notes:
            'Auto-generated approval request from sales checkout.',
      );
    } catch (e) {
      debugPrint(
        'Approval request error: $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // PROCESS CREDIT SALE
  //////////////////////////////////////////////////

  static Future<void>
      processCreditSale({
    required CustomerModel
        customer,

    required SaleModel sale,

    required double amount,
  }) async {
    try {
      //////////////////////////////////////////////////
      // ADD DEBT
      //////////////////////////////////////////////////

      await CustomerService
          .addCreditDebt(
        customerId:
            customer.id,

        amount: amount,
      );

      //////////////////////////////////////////////////
      // RISK EVALUATION
      //////////////////////////////////////////////////

      await CustomerCreditControlService
          .evaluateCustomerRisk(
        customer,
      );
    } catch (e) {
      debugPrint(
        'Process credit sale error: $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // AUTO APPROVE
  //////////////////////////////////////////////////

  static Future<bool>
      canAutoApprove({
    required double amount,

    required String role,
  }) async {
    try {
      //////////////////////////////////////////////////
      // POLICY
      //////////////////////////////////////////////////

      final policy =
          await CreditPolicyService
              .getPolicy();

      //////////////////////////////////////////////////
      // DISABLED
      //////////////////////////////////////////////////

      if (!policy
          .enableAutoApproval) {
        return false;
      }

      //////////////////////////////////////////////////
      // CASHIER
      //////////////////////////////////////////////////

      if (role
              .toLowerCase() ==
          'cashier') {
        return amount <=
            policy
                .cashierLimit;
      }

      //////////////////////////////////////////////////
      // MANAGER
      //////////////////////////////////////////////////

      if (role
              .toLowerCase() ==
          'manager') {
        return amount <=
            policy
                .managerLimit;
      }

      //////////////////////////////////////////////////
      // OWNER
      //////////////////////////////////////////////////

      if (role
              .toLowerCase() ==
          'owner') {
        return amount <=
            policy
                .ownerLimit;
      }

      return false;
    } catch (_) {
      return false;
    }
  }

  //////////////////////////////////////////////////
  // CREDIT WARNING
  //////////////////////////////////////////////////

  static String getCreditWarning(
    CustomerModel customer,
  ) {
    //////////////////////////////////////////////////
    // BLOCKED
    //////////////////////////////////////////////////

    if (customer.isBlocked) {
      return 'BLOCKED CUSTOMER';
    }

    //////////////////////////////////////////////////
    // OVERDUE
    //////////////////////////////////////////////////

    if (customer
        .hasOverdueDebt) {
      return 'OVERDUE DEBT';
    }

    //////////////////////////////////////////////////
    // HIGH BALANCE
    //////////////////////////////////////////////////

    if (customer
            .outstandingBalance >=
        100000) {
      return 'HIGH CREDIT EXPOSURE';
    }

    //////////////////////////////////////////////////
    // SAFE
    //////////////////////////////////////////////////

    return 'SAFE';
  }
}