class CreditSaleService {

  CreditSaleService._();

  //////////////////////////////////////////////////
  // REMAINING CREDIT
  //////////////////////////////////////////////////

  static double
  calculateRemainingCredit({

    required double creditLimit,

    required double currentDebt,

  }) {

    final remaining =
        creditLimit -
        currentDebt;

    return remaining < 0
        ? 0
        : remaining;
  }

  //////////////////////////////////////////////////
  // HAS AVAILABLE CREDIT
  //////////////////////////////////////////////////

  static bool
  hasCreditAvailable({

    required double creditLimit,

    required double currentDebt,

  }) {

    return calculateRemainingCredit(

      creditLimit:
          creditLimit,

      currentDebt:
          currentDebt,

    ) > 0;

  }

  //////////////////////////////////////////////////
  // LIMIT EXCEEDED
  //////////////////////////////////////////////////

  static bool
  isLimitExceeded({

    required double total,

    required double creditLimit,

    required double currentDebt,

  }) {

    return total >

        calculateRemainingCredit(

          creditLimit:
              creditLimit,

          currentDebt:
              currentDebt,

        );

  }

  //////////////////////////////////////////////////
  // CREDIT ELIGIBILITY
  //////////////////////////////////////////////////

  static Future<bool>
  canSellOnCredit({

    required double total,

    required double creditLimit,

    required double currentDebt,

    required bool managerApproved,

    required bool customerExists,

    required bool customerBlocked,

    required bool customerHighRisk,

    required DateTime? dueDate,

  }) async {

    //////////////////////////////////////////////////
    // CUSTOMER REQUIRED
    //////////////////////////////////////////////////

    if(
    !customerExists
    ){
      return false;
    }

    //////////////////////////////////////////////////
    // BLOCKED CUSTOMER
    //////////////////////////////////////////////////

    if(
    customerBlocked
    ){
      return false;
    }

    //////////////////////////////////////////////////
    // HIGH RISK CUSTOMER
    //////////////////////////////////////////////////

    if(
    customerHighRisk
    ){
      return false;
    }

    //////////////////////////////////////////////////
    // MANAGER APPROVAL
    //////////////////////////////////////////////////

    if(
    !managerApproved
    ){
      return false;
    }

    //////////////////////////////////////////////////
    // DUE DATE
    //////////////////////////////////////////////////

    if(
    dueDate ==
    null
    ){
      return false;
    }

    //////////////////////////////////////////////////
    // CREDIT LIMIT
    //////////////////////////////////////////////////

    final availableCredit =

    calculateRemainingCredit(

      creditLimit:
      creditLimit,

      currentDebt:
      currentDebt,

    );

    return total <=
        availableCredit;

  }

  //////////////////////////////////////////////////
  // CREDIT MESSAGE
  //////////////////////////////////////////////////

  static String
  getCreditMessage({

    required double total,

    required double creditLimit,

    required double currentDebt,

  }) {

    final remaining =

    calculateRemainingCredit(

      creditLimit:
          creditLimit,

      currentDebt:
          currentDebt,

    );

    if(
    remaining <= 0
    ){

      return
      'Customer has no available credit';

    }

    if(
    total > remaining
    ){

      return
      'Credit limit exceeded';

    }

    return
    'Credit approved';

  }

}