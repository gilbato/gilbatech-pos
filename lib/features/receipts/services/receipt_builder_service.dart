import '../models/receipt_item_model.dart';
import '../models/receipt_model.dart';

import '../../sales/models/sale_model.dart';

class ReceiptBuilderService {
  ReceiptBuilderService._();

  //////////////////////////////////////////////////
  // BUILD RECEIPT
  //////////////////////////////////////////////////

  static ReceiptModel build(
    SaleModel sale,
  ) {
    //////////////////////////////////////////////////
    // ITEMS
    //////////////////////////////////////////////////

    final List<ReceiptItemModel> items =
        sale.cartItems
            .map(
              (item) => ReceiptItemModel.fromMap(item),
            )
            .toList();

    //////////////////////////////////////////////////
    // TOTALS
    //////////////////////////////////////////////////

    final double subtotal =
        calculateSubtotal(items);

    final double tax =
        sale.taxAmount;

    final double discount =
        sale.discountAmount;

    final double profit =
        calculateProfit(items);

    //////////////////////////////////////////////////
    // CUSTOMER
    //////////////////////////////////////////////////

    final String customerName =
        sale.customerName.trim().isEmpty
            ? 'Walk-in Customer'
            : sale.customerName.trim();

    //////////////////////////////////////////////////
    // CASHIER
    //////////////////////////////////////////////////

    final String cashierName =
        sale.cashierName.trim().isEmpty
            ? 'Cashier'
            : sale.cashierName.trim();

    //////////////////////////////////////////////////
    // PAYMENTS
    //////////////////////////////////////////////////

    final List<ReceiptPayment> payments =
        buildPayments(sale);

    //////////////////////////////////////////////////
    // RECEIPT
    //////////////////////////////////////////////////

    return ReceiptModel(
      receiptNo: sale.receiptNumber,

      customerName:
          customerName,

      cashier:
          cashierName,

      createdAt:
          sale.createdAt,

      customerPhone:
          sale.customerPhone,

      //////////////////////////////////////////////////
      // TOTALS
      //////////////////////////////////////////////////

      subtotal:
          subtotal,

      tax:
          tax,

      discount:
          discount,

      total:
          sale.total,

      profit:
          profit,

      //////////////////////////////////////////////////
      // PAYMENT
      //////////////////////////////////////////////////

      balance:
          sale.balance,

      payments:
          payments,

      //////////////////////////////////////////////////
      // CREDIT
      //////////////////////////////////////////////////

      isCreditSale:
          sale.isCreditSale,

      dueDate:
          sale.dueDate,

      //////////////////////////////////////////////////
      // ITEMS
      //////////////////////////////////////////////////

      items:
          items,
    );
  }

  //////////////////////////////////////////////////
  // BUILD PAYMENTS
  //////////////////////////////////////////////////

  static List<ReceiptPayment>
      buildPayments(
    SaleModel sale,
  ) {
    final List<ReceiptPayment>
        payments = [];

    void addPayment(
      String method,
      double amount,
    ) {
      if (amount > 0) {
        payments.add(
          ReceiptPayment(
            method: method,
            amount: amount,
          ),
        );
      }
    }

    addPayment(
      'CASH',
      sale.cashAmount,
    );

    addPayment(
      'MOBILE MONEY',
      sale.mobileAmount,
    );

    addPayment(
      'CARD',
      sale.cardAmount,
    );

    addPayment(
      'BANK',
      sale.bankAmount,
    );

    addPayment(
      'CREDIT',
      sale.creditAmount,
    );

    //////////////////////////////////////////////////
    // FALLBACK
    //////////////////////////////////////////////////

    if (payments.isEmpty) {
      payments.add(
        ReceiptPayment(
          method:
              sale.paymentMethod
                      .trim()
                      .isEmpty
                  ? 'UNKNOWN'
                  : sale.paymentMethod
                      .toUpperCase(),
          amount:
              sale.amountPaid,
        ),
      );
    }

    return payments;
  }

  //////////////////////////////////////////////////
  // SUBTOTAL
  //////////////////////////////////////////////////

  static double calculateSubtotal(
    List<ReceiptItemModel> items,
  ) {
    return items.fold(
      0.0,
      (sum, item) =>
          sum + item.total,
    );
  }

  //////////////////////////////////////////////////
  // PROFIT
  //////////////////////////////////////////////////

  static double calculateProfit(
    List<ReceiptItemModel> items,
  ) {
    return items.fold(
      0.0,
      (sum, item) =>
          sum + item.profit,
    );
  }

  //////////////////////////////////////////////////
  // QUANTITY
  //////////////////////////////////////////////////

  static double calculateQuantity(
    List<ReceiptItemModel> items,
  ) {
    return items.fold(
      0.0,
      (sum, item) =>
          sum + item.quantity,
    );
  }

  //////////////////////////////////////////////////
  // PAYMENT SUMMARY
  //////////////////////////////////////////////////

  static Map<String, double>
      buildPaymentSummary(
    ReceiptModel receipt,
  ) {
    final Map<String, double>
        summary = {};

    for (final payment
        in receipt.payments) {
      summary.update(
        payment.method,
        (existing) =>
            existing +
            payment.amount,
        ifAbsent: () =>
            payment.amount,
      );
    }

    return summary;
  }

  //////////////////////////////////////////////////
  // TOTAL PAID
  //////////////////////////////////////////////////

  static double
      calculatePaidAmount(
    ReceiptModel receipt,
  ) {
    return receipt.payments.fold(
      0.0,
      (sum, payment) {
        if (payment.method ==
            'CREDIT') {
          return sum;
        }

        return sum +
            payment.amount;
      },
    );
  }

  //////////////////////////////////////////////////
  // CREDIT AMOUNT
  //////////////////////////////////////////////////

  static double
      calculateCreditAmount(
    ReceiptModel receipt,
  ) {
    return receipt.payments.fold(
      0.0,
      (sum, payment) {
        if (payment.method ==
            'CREDIT') {
          return sum +
              payment.amount;
        }

        return sum;
      },
    );
  }

  //////////////////////////////////////////////////
  // CASH
  //////////////////////////////////////////////////

  static double cashAmount(
    ReceiptModel receipt,
  ) {
    return receipt.cashAmount;
  }

  //////////////////////////////////////////////////
  // MOBILE
  //////////////////////////////////////////////////

  static double mobileAmount(
    ReceiptModel receipt,
  ) {
    return receipt
        .mobileMoneyAmount;
  }

  //////////////////////////////////////////////////
  // CARD
  //////////////////////////////////////////////////

  static double cardAmount(
    ReceiptModel receipt,
  ) {
    return receipt.cardAmount;
  }

  //////////////////////////////////////////////////
  // BANK
  //////////////////////////////////////////////////

  static double bankAmount(
    ReceiptModel receipt,
  ) {
    return receipt.bankAmount;
  }

  //////////////////////////////////////////////////
  // METHODS USED
  //////////////////////////////////////////////////

  static List<String>
      paymentMethods(
    ReceiptModel receipt,
  ) {
    return receipt.payments
        .map((e) => e.method)
        .toSet()
        .toList();
  }
}