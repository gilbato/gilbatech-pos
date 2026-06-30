class SmartBudgetTransactionTypes {
  SmartBudgetTransactionTypes._();

  //////////////////////////////////////////////////
  // MONEY IN
  //////////////////////////////////////////////////

  static const String deposit =
      'DEPOSIT';

  static const String topUp =
      'TOP_UP';

  //////////////////////////////////////////////////
  // MONEY OUT
  //////////////////////////////////////////////////

  static const String purchase =
      'PURCHASE';

  static const String withdrawal =
      'WITHDRAWAL';

  //////////////////////////////////////////////////
  // CORRECTIONS
  //////////////////////////////////////////////////

  static const String refund =
      'REFUND';

  static const String adjustment =
      'ADJUSTMENT';

  static const String reversal =
      'REVERSAL';

  //////////////////////////////////////////////////
  // LIST
  //////////////////////////////////////////////////

  static const List<String> values = [
    deposit,
    topUp,
    purchase,
    withdrawal,
    refund,
    adjustment,
    reversal,
  ];

  //////////////////////////////////////////////////
  // HELPERS
  //////////////////////////////////////////////////

  static bool isMoneyIn(
    String type,
  ) {
    return type == deposit ||
        type == topUp ||
        type == refund;
  }

  static bool isMoneyOut(
    String type,
  ) {
    return type == purchase ||
        type == withdrawal;
  }
}