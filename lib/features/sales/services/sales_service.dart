
import '../models/sale_model.dart';

import 'sales_box_service.dart';
import 'sales_creation_service.dart';

class SalesService {
  SalesService._();

  //////////////////////////////////////////////////
  // CREATE SALE
  //////////////////////////////////////////////////

  static Future<SaleModel> createSale({
    required String cashierId,
    required String cashierName,
    required String cashierRole,
    required double total,
    required double subtotal,
    required double profit,
    required int totalItems,
    required String paymentMethod,
    required String paymentStatus,
    double taxAmount = 0,
    double discountAmount = 0,
    double cashAmount = 0,
    double mobileAmount = 0,
    double bankAmount = 0,
    double cardAmount = 0,
    double creditAmount = 0,
    double amountPaid = 0,
    double balance = 0,
    String customerId = '',
    String customerName = '',
    String customerPhone = '',
    bool isCreditSale = false,
    DateTime? dueDate,
    String transactionReference = '',
    String transactionStatus = 'completed',
    bool isHeld = false,
    String holdReference = '',
    String notes = '',
    required List<Map<String, dynamic>> cartItems,
  }) {
    return SalesCreationService.createSale(
      cashierId: cashierId,
      cashierName: cashierName,
      cashierRole: cashierRole,
      total: total,
      subtotal: subtotal,
      profit: profit,
      totalItems: totalItems,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus,
      taxAmount: taxAmount,
      discountAmount: discountAmount,
      cashAmount: cashAmount,
      mobileAmount: mobileAmount,
      bankAmount: bankAmount,
      cardAmount: cardAmount,
      creditAmount: creditAmount,
      amountPaid: amountPaid,
      balance: balance,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      isCreditSale: isCreditSale,
      dueDate: dueDate,
      transactionReference: transactionReference,
      transactionStatus: transactionStatus,
      isHeld: isHeld,
      holdReference: holdReference,
      notes: notes,
      cartItems: cartItems,
    );
  }

  //////////////////////////////////////////////////
  // GET SALES
  //////////////////////////////////////////////////

  static Future<List<SaleModel>> getSales() async {
    final box =
        await SalesBoxService.openBox();

    final List<SaleModel> sales = [];

    for (final item in box.values) {
      try {
        sales.add(
          SaleModel.fromMap(
            Map<String, dynamic>.from(item),
          ),
        );
      } catch (_) {}
    }

    sales.sort(
      (a, b) =>
          b.createdAt.compareTo(
        a.createdAt,
      ),
    );

    return sales;
  }

  //////////////////////////////////////////////////
  // GET SALE
  //////////////////////////////////////////////////

  static Future<SaleModel?> getSaleById(
    String saleId,
  ) async {
    final sales =
        await getSales();

    try {
      return sales.firstWhere(
        (sale) =>
            sale.id == saleId,
      );
    } catch (_) {
      return null;
    }
  }

  //////////////////////////////////////////////////
  // UPDATE
  //////////////////////////////////////////////////

  static Future<void> updateSale(
    SaleModel sale,
  ) async {
    final box =
        await SalesBoxService.openBox();

    await box.put(
      sale.id,
      sale.toMap(),
    );

    await box.flush();
  }

  //////////////////////////////////////////////////
  // TODAY SALES
  //////////////////////////////////////////////////

  static Future<double>
      getTodaySalesTotal() async {
    final sales =
        await getSales();

    final today =
        DateTime.now();

    double total = 0;

    for (final sale in sales) {
      if (sale.createdAt.year ==
              today.year &&
          sale.createdAt.month ==
              today.month &&
          sale.createdAt.day ==
              today.day &&
          !sale.isVoided) {
        total += sale.total;
      }
    }

    return total;
  }

  //////////////////////////////////////////////////
  // TODAY PROFIT
  //////////////////////////////////////////////////

  static Future<double>
      getTodayProfitTotal() async {
    final sales =
        await getSales();

    final today =
        DateTime.now();

    double profit = 0;

    for (final sale in sales) {
      if (sale.createdAt.year ==
              today.year &&
          sale.createdAt.month ==
              today.month &&
          sale.createdAt.day ==
              today.day &&
          !sale.isVoided) {
        profit += sale.profit;
      }
    }

    return profit;
  }

  //////////////////////////////////////////////////
  // TODAY COUNT
  //////////////////////////////////////////////////

  static Future<int>
      getTodaySalesCount() async {
    final sales =
        await getSales();

    final today =
        DateTime.now();

    return sales.where(
      (sale) {
        return sale.createdAt.year ==
                today.year &&
            sale.createdAt.month ==
                today.month &&
            sale.createdAt.day ==
                today.day &&
            !sale.isVoided;
      },
    ).length;
  }

 //////////////////////////////////////////////////
// PAYMENT TOTALS
//////////////////////////////////////////////////

static Future<double>
    getTodayCashTotal() async {

  final sales =
      await getSales();

  double total = 0.0;

  for (final sale in sales) {
    total += sale.cashAmount;
  }

  return total;
}

static Future<double>
    getTodayMobileTotal() async {

  final sales =
      await getSales();

  double total = 0.0;

  for (final sale in sales) {
    total += sale.mobileAmount;
  }

  return total;
}

static Future<double>
    getTodayBankTotal() async {

  final sales =
      await getSales();

  double total = 0.0;

  for (final sale in sales) {
    total += sale.bankAmount;
  }

  return total;
}

static Future<double>
    getTodayCardTotal() async {

  final sales =
      await getSales();

  double total = 0.0;

  for (final sale in sales) {
    total += sale.cardAmount;
  }

  return total;
}

//////////////////////////////////////////////////
// OTHER TOTALS
//////////////////////////////////////////////////

static Future<double>
    getWeeklySalesTotal() async {
  return await getTodaySalesTotal();
}

static Future<double>
    getMonthlySalesTotal() async {
  return await getTodaySalesTotal();
}

static Future<double>
    getCreditSalesTotal() async {

  final sales =
      await getSales();

  double total = 0.0;

  for (final sale in sales) {
    total += sale.creditAmount;
  }

  return total;
}

static Future<int>
    getHeldSalesCount() async {

  final sales =
      await getSales();

  return sales
      .where(
        (sale) =>
            sale.isHeld,
      )
      .length;
}
  //////////////////////////////////////////////////
  // CUSTOMER CREDIT
  //////////////////////////////////////////////////

  static Future<List<SaleModel>>
      getCustomerCreditSales(
    String customerId,
  ) async {
    final sales =
        await getSales();

    return sales.where(
      (sale) {
        return sale.customerId ==
                customerId &&
            sale.creditAmount > 0;
      },
    ).toList();
  }

  static Future<void>
      applyCustomerPayment({
    required String customerId,
    required double paymentAmount,
  }) async {}

  //////////////////////////////////////////////////
  // VOID
  //////////////////////////////////////////////////

  static Future<void> voidSale({
    required String saleId,
    String approvedBy = '',
  }) async {
    final sale =
        await getSaleById(
      saleId,
    );

    if (sale == null) {
      return;
    }

    await updateSale(
      sale.copyWith(
        isVoided: true,
        approvedBy:
            approvedBy,
        updatedAt:
            DateTime.now(),
      ),
    );
  }

 //////////////////////////////////////////////////
// REFUND
//////////////////////////////////////////////////

static Future<void> markSaleRefunded({
  required String saleId,
  required double refundedAmount,
  String refundReference = '',
}) async {
  final sale = await getSaleById(saleId);

  if (sale == null) {
    return;
  }

  final updatedSale = sale.copyWith(
    //////////////////////////////////////////////////
    // REFUND
    //////////////////////////////////////////////////

    isRefunded: true,
    refundedAmount: refundedAmount,
    refundReference: refundReference,
    refundedAt: DateTime.now(),

    //////////////////////////////////////////////////
    // CREDIT
    //////////////////////////////////////////////////

    balance: 0,

    //////////////////////////////////////////////////
    // UPDATE
    //////////////////////////////////////////////////

    updatedAt: DateTime.now(),
  );

  await updateSale(updatedSale);
}

//////////////////////////////////////////////////
// PARTIAL REFUND
//////////////////////////////////////////////////

static Future<void> markSalePartiallyRefunded({
  required String saleId,
  required double refundedAmount,
  String refundReference = '',
}) async {
  final sale = await getSaleById(saleId);

  if (sale == null) {
    return;
  }

  final totalRefunded = sale.refundedAmount + refundedAmount;

  await updateSale(
    sale.copyWith(
      //////////////////////////////////////////////////
      // REFUND
      //////////////////////////////////////////////////

      refundedAmount: totalRefunded,
      refundReference: refundReference,
      refundedAt: DateTime.now(),

      //////////////////////////////////////////////////
      // ONLY MARK FULLY REFUNDED
      //////////////////////////////////////////////////

      isRefunded: totalRefunded >= sale.total,

      //////////////////////////////////////////////////
      // UPDATE
      //////////////////////////////////////////////////

      updatedAt: DateTime.now(),
    ),
  );
}
}
  