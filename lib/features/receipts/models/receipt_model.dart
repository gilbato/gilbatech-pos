import 'receipt_item_model.dart';

//////////////////////////////////////////////////
// PAYMENT MODEL
//////////////////////////////////////////////////

class ReceiptPayment {
  final String method;
  final double amount;

  const ReceiptPayment({
    required this.method,
    required this.amount,
  });
}

//////////////////////////////////////////////////
// RECEIPT MODEL
//////////////////////////////////////////////////

class ReceiptModel {

  //////////////////////////////////////////////////
  // BASIC INFO
  //////////////////////////////////////////////////

  final String receiptNo;
  final String customerName;
  final String cashier;
  final DateTime createdAt;

  //////////////////////////////////////////////////
  // CUSTOMER
  //////////////////////////////////////////////////

  final String? customerPhone;

  //////////////////////////////////////////////////
  // TOTALS
  //////////////////////////////////////////////////

  final double subtotal;
  final double tax;
  final double discount;
  final double total;

  //////////////////////////////////////////////////
  // PROFIT
  //////////////////////////////////////////////////

  final double profit;

  //////////////////////////////////////////////////
  // PAYMENT
  //////////////////////////////////////////////////

  final double balance;
  final List<ReceiptPayment> payments;

  //////////////////////////////////////////////////
  // CREDIT
  //////////////////////////////////////////////////

  final bool isCreditSale;
  final DateTime? dueDate;

  //////////////////////////////////////////////////
  // ITEMS
  //////////////////////////////////////////////////

  final List<ReceiptItemModel> items;

  const ReceiptModel({
    required this.receiptNo,
    required this.customerName,
    required this.cashier,
    required this.createdAt,
    this.customerPhone,

    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.total,

    required this.profit,

    required this.balance,
    required this.isCreditSale,
    required this.dueDate,

    required this.items,
    required this.payments,
  });

  //////////////////////////////////////////////////
  // PAYMENT TOTALS
  //////////////////////////////////////////////////

  double get amountPaid {
    return payments
        .where(
          (payment) =>
              payment.method.toUpperCase() !=
              'CREDIT',
        )
        .fold(
          0.0,
          (sum, payment) =>
              sum + payment.amount,
        );
  }

  double get creditAmount {
    return payments
        .where(
          (payment) =>
              payment.method.toUpperCase() ==
              'CREDIT',
        )
        .fold(
          0.0,
          (sum, payment) =>
              sum + payment.amount,
        );
  }

  double get change {
    if (amountPaid > total) {
      return amountPaid - total;
    }

    return 0.0;
  }

  //////////////////////////////////////////////////
  // PROFIT ANALYTICS
  //////////////////////////////////////////////////

  double get profitMargin {
    if (total <= 0) {
      return 0;
    }

    return (profit / total) * 100;
  }

  double get profitPerItem {
    if (totalQuantity <= 0) {
      return 0;
    }

    return profit / totalQuantity;
  }

  //////////////////////////////////////////////////
  // PAYMENT BREAKDOWN
  //////////////////////////////////////////////////

  double get cashAmount =>
      _paymentAmount('CASH');

  double get cardAmount =>
      _paymentAmount('CARD');

  double get mobileMoneyAmount =>
      _paymentAmount('MOBILE MONEY');

  double get bankAmount =>
      _paymentAmount('BANK');

  double get creditBalance =>
      _paymentAmount('CREDIT');

  double _paymentAmount(
    String method,
  ) {
    return payments
        .where(
          (payment) =>
              payment.method.toUpperCase() ==
              method,
        )
        .fold(
          0.0,
          (sum, payment) =>
              sum + payment.amount,
        );
  }

  //////////////////////////////////////////////////
  // PAYMENT METHODS
  //////////////////////////////////////////////////

  String get paymentMethod {

    if (payments.isEmpty) {
      return 'Unknown';
    }

    final methods = payments
        .where(
          (payment) =>
              payment.amount > 0,
        )
        .map(
          (payment) =>
              payment.method,
        )
        .toSet()
        .toList();

    if (methods.isEmpty) {
      return 'Unknown';
    }

    if (methods.length == 1) {
      return methods.first;
    }

    return 'Mixed Payment';
  }

  String get paymentMethodsText {

    if (payments.isEmpty) {
      return 'Unknown';
    }

    return payments
        .where(
          (payment) =>
              payment.amount > 0,
        )
        .map(
          (payment) =>
              payment.method,
        )
        .toSet()
        .join(', ');
  }

  //////////////////////////////////////////////////
  // STATUS
  //////////////////////////////////////////////////

  bool get fullyPaid =>
      balance <= 0;

  bool get hasBalance =>
      balance > 0;

  bool get hasChange =>
      change > 0;

  //////////////////////////////////////////////////
  // ITEMS
  //////////////////////////////////////////////////

  int get itemCount =>
      items.length;

  double get totalQuantity {
    return items.fold(
      0.0,
      (sum, item) =>
          sum + item.quantity,
    );
  }

  //////////////////////////////////////////////////
  // DISPLAY HELPERS
  //////////////////////////////////////////////////

  String get customerDisplayName {

    if (customerName
        .trim()
        .isEmpty) {
      return 'Walk-in Customer';
    }

    return customerName.trim();
  }

  String get cashierName =>
      cashier.trim().isEmpty
          ? 'Cashier'
          : cashier.trim();

  //////////////////////////////////////////////////
  // ANALYTICS
  //////////////////////////////////////////////////

  double get paymentPercentage {

    if (total <= 0) {
      return 100;
    }

    return (amountPaid / total) *
        100;
  }

  bool get isPartiallyPaid {
    return amountPaid > 0 &&
        balance > 0;
  }

  bool get isUnpaid {
    return amountPaid <= 0 &&
        balance > 0;
  }
}