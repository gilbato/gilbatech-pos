
import '../services/credit_customer_service.dart';

class CreditLimitResult {

  //////////////////////////////////////////////////
  // STATUS
  //////////////////////////////////////////////////

  final bool approved;

  final String reason;

  //////////////////////////////////////////////////
  // CREDIT
  //////////////////////////////////////////////////

  final double currentDebt;

  final double saleAmount;

  final double creditLimit;

  final double projectedDebt;

  final double availableCredit;

  //////////////////////////////////////////////////
  // RISK
  //////////////////////////////////////////////////

  final String riskLevel;

  const CreditLimitResult({

    required this.approved,

    required this.reason,

    required this.currentDebt,

    required this.saleAmount,

    required this.creditLimit,

    required this.projectedDebt,

    required this.availableCredit,

    required this.riskLevel,
  });
}

class CreditLimitService {

  //////////////////////////////////////////////////
  // DEPENDENCIES
  //////////////////////////////////////////////////

  final CreditCustomerService
      _customerService =
      CreditCustomerService();

  //////////////////////////////////////////////////
  // DEFAULT LIMITS
  //////////////////////////////////////////////////

  static const double
      lowRiskLimit =
      5000000;

  static const double
      mediumRiskLimit =
      2500000;

  static const double
      highRiskLimit =
      1000000;

  //////////////////////////////////////////////////
  // DETERMINE LIMIT
  //////////////////////////////////////////////////

  double _determineLimit(
    String riskLevel,
  ) {

    switch (
        riskLevel.toUpperCase()) {

      case 'HIGH':
        return highRiskLimit;

      case 'MEDIUM':
        return mediumRiskLimit;

      default:
        return lowRiskLimit;
    }
  }

  //////////////////////////////////////////////////
  // VALIDATE CREDIT
  //////////////////////////////////////////////////

  Future<CreditLimitResult>
      validateCredit({

    required String customerPhone,

    required double saleAmount,

  }) async {

    final summary =
        await _customerService
            .getSummary(
      customerPhone,
    );

    final limit =
        _determineLimit(
      summary.riskLevel,
    );

    final projectedDebt =
        summary
            .outstandingBalance +
        saleAmount;

    final availableCredit =
        limit -
        summary.outstandingBalance;

    //////////////////////////////////////////////////
    // OVERDUE LOANS
    //////////////////////////////////////////////////

    if (summary.overdueLoans >
        0) {

      return CreditLimitResult(

        approved: false,

        reason:
            'Customer has overdue credit.',

        currentDebt:
            summary
                .outstandingBalance,

        saleAmount:
            saleAmount,

        creditLimit:
            limit,

        projectedDebt:
            projectedDebt,

        availableCredit:
            availableCredit,

        riskLevel:
            summary.riskLevel,
      );
    }

    //////////////////////////////////////////////////
    // LIMIT EXCEEDED
    //////////////////////////////////////////////////

    if (projectedDebt >
        limit) {

      return CreditLimitResult(

        approved: false,

        reason:
            'Credit limit exceeded.',

        currentDebt:
            summary
                .outstandingBalance,

        saleAmount:
            saleAmount,

        creditLimit:
            limit,

        projectedDebt:
            projectedDebt,

        availableCredit:
            availableCredit,

        riskLevel:
            summary.riskLevel,
      );
    }

    //////////////////////////////////////////////////
    // APPROVED
    //////////////////////////////////////////////////

    return CreditLimitResult(

      approved: true,

      reason:
          'Credit approved.',

      currentDebt:
          summary
              .outstandingBalance,

      saleAmount:
          saleAmount,

      creditLimit:
          limit,

      projectedDebt:
          projectedDebt,

      availableCredit:
          availableCredit,

      riskLevel:
          summary.riskLevel,
    );
  }

  //////////////////////////////////////////////////
  // AVAILABLE CREDIT
  //////////////////////////////////////////////////

  Future<double>
      getAvailableCredit(
    String customerPhone,
  ) async {

    final summary =
        await _customerService
            .getSummary(
      customerPhone,
    );

    final limit =
        _determineLimit(
      summary.riskLevel,
    );

    return limit -
        summary
            .outstandingBalance;
  }

  //////////////////////////////////////////////////
  // CUSTOMER LIMIT
  //////////////////////////////////////////////////

  Future<double>
      getCustomerLimit(
    String customerPhone,
  ) async {

    final summary =
        await _customerService
            .getSummary(
      customerPhone,
    );

    return _determineLimit(
      summary.riskLevel,
    );
  }
}