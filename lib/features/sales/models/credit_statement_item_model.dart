class CreditStatementItemModel {

  final String receiptNumber;

  final DateTime date;

  final double total;

  final double amountPaid;

  final double balance;

  final String status;

  const CreditStatementItemModel({

    required this.receiptNumber,

    required this.date,

    required this.total,

    required this.amountPaid,

    required this.balance,

    required this.status,

  });
}