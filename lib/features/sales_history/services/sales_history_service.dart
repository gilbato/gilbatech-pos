import 'package:flutter/foundation.dart';

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

import '../../sales/models/sale_model.dart';
import '../../sales/services/sales_service.dart';

class SalesHistoryService {
  SalesHistoryService._();

  //////////////////////////////////////////////////
  // SAFE DOUBLE
  //////////////////////////////////////////////////

  static double safeDouble(
    dynamic value,
  ) {
    try {
      if (value == null) {
        return 0;
      }

      if (value is double) {
        return value;
      }

      if (value is int) {
        return value.toDouble();
      }

      return double.tryParse(
            value.toString(),
          ) ??
          0;
    } catch (_) {
      return 0;
    }
  }

  //////////////////////////////////////////////////
  // SAFE STRING
  //////////////////////////////////////////////////

  static String safeString(
    dynamic value,
  ) {
    try {
      if (value == null) {
        return '';
      }

      return value
          .toString()
          .trim();
    } catch (_) {
      return '';
    }
  }

  //////////////////////////////////////////////////
  // VALID SALE
  //////////////////////////////////////////////////

  static bool isValidSale(
    SaleModel sale,
  ) {
    try {
      //////////////////////////////////////////////////
      // INVALID ID
      //////////////////////////////////////////////////

      if (sale.id
          .trim()
          .isEmpty) {
        return false;
      }

      //////////////////////////////////////////////////
      // INVALID RECEIPT
      //////////////////////////////////////////////////

      if (sale.receiptNumber
          .trim()
          .isEmpty) {
        return false;
      }

      //////////////////////////////////////////////////
      // NEGATIVE TOTAL
      //////////////////////////////////////////////////

      if (sale.total < 0) {
        return false;
      }

      //////////////////////////////////////////////////
      // INVALID DATE
      //////////////////////////////////////////////////

      if (sale.createdAt
          .year <
          2020) {
        return false;
      }

      return true;
    } catch (_) {
      return false;
    }
  }

  //////////////////////////////////////////////////
  // NET SALE
  //////////////////////////////////////////////////

  static double calculateNetSale(
    SaleModel sale,
  ) {
    try {
      if (sale.isVoided) {
        return 0;
      }

      double total =
          safeDouble(
        sale.total,
      );

      //////////////////////////////////////////////////
      // REFUNDS
      //////////////////////////////////////////////////

      if (sale.isRefunded) {
        total -=
            safeDouble(
          sale.refundedAmount,
        );
      }

      //////////////////////////////////////////////////
      // NEGATIVE BLOCK
      //////////////////////////////////////////////////

      if (total < 0) {
        return 0;
      }

      return total;
    } catch (_) {
      return 0;
    }
  }

  //////////////////////////////////////////////////
  // CLEAN SALES
  //////////////////////////////////////////////////

  static List<SaleModel>
      cleanSales(
    List<SaleModel> sales,
  ) {
    try {
      //////////////////////////////////////////////////
      // REMOVE DUPLICATES
      //////////////////////////////////////////////////

      final Map<String, SaleModel>
          unique = {};

      for (final sale
          in sales) {
        if (!isValidSale(
          sale,
        )) {
          continue;
        }

        unique[sale.id] =
            sale;
      }

      //////////////////////////////////////////////////
      // LIST
      //////////////////////////////////////////////////

      final cleaned =
          unique.values
              .toList();

      //////////////////////////////////////////////////
      // SORT
      //////////////////////////////////////////////////

      cleaned.sort(
        (
          a,
          b,
        ) {
          return b.createdAt
              .compareTo(
            a.createdAt,
          );
        },
      );

      return cleaned;
    } catch (_) {
      return [];
    }
  }

  //////////////////////////////////////////////////
  // GET SALES
  //////////////////////////////////////////////////

  static Future<List<SaleModel>>
      getSales() async {
    try {
      final sales =
          await SalesService
              .getSales();

      return cleanSales(
        sales,
      );
    } catch (e) {
      debugPrint(
        '[GET SALES ERROR] $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // SEARCH SALES
  //////////////////////////////////////////////////

  static Future<List<SaleModel>>
      searchSales(
    String query,
  ) async {
    try {
      final sales =
          await getSales();

      if (query
          .trim()
          .isEmpty) {
        return sales;
      }

      final q =
          query
              .trim()
              .toLowerCase();

      return sales.where((
        sale,
      ) {
        return sale
                .receiptNumber
                .toLowerCase()
                .contains(
                  q,
                ) ||
            sale.cashierName
                .toLowerCase()
                .contains(
                  q,
                ) ||
            sale.customerName
                .toLowerCase()
                .contains(
                  q,
                ) ||
            sale.paymentMethod
                .toLowerCase()
                .contains(
                  q,
                );
      }).toList();
    } catch (e) {
      debugPrint(
        '[SEARCH SALES ERROR] $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // SALES BY CASHIER
  //////////////////////////////////////////////////

  static Future<List<SaleModel>>
      getSalesByCashier(
    String cashierId,
  ) async {
    try {
      if (cashierId
          .trim()
          .isEmpty) {
        return [];
      }

      final sales =
          await getSales();

      return sales.where((
        sale,
      ) {
        return sale.cashierId ==
            cashierId;
      }).toList();
    } catch (e) {
      debugPrint(
        '[CASHIER SALES ERROR] $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // CREDIT SALES
  //////////////////////////////////////////////////

  static Future<List<SaleModel>>
      getCreditSales() async {
    try {
      final sales =
          await getSales();

      return sales.where((
        sale,
      ) {
        return sale.balance >
            0;
      }).toList();
    } catch (e) {
      debugPrint(
        '[CREDIT SALES ERROR] $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // VOIDED SALES
  //////////////////////////////////////////////////

  static Future<List<SaleModel>>
      getVoidedSales() async {
    try {
      final sales =
          await getSales();

      return sales.where((
        sale,
      ) {
        return sale.isVoided;
      }).toList();
    } catch (e) {
      debugPrint(
        '[VOIDED SALES ERROR] $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // REFUNDED SALES
  //////////////////////////////////////////////////

  static Future<List<SaleModel>>
      getRefundedSales() async {
    try {
      final sales =
          await getSales();

      return sales.where((
        sale,
      ) {
        return sale.isRefunded;
      }).toList();
    } catch (e) {
      debugPrint(
        '[REFUNDED SALES ERROR] $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // HELD SALES
  //////////////////////////////////////////////////

  static Future<List<SaleModel>>
      getHeldSales() async {
    try {
      final sales =
          await getSales();

      return sales.where((
        sale,
      ) {
        return sale.isHeld;
      }).toList();
    } catch (e) {
      debugPrint(
        '[HELD SALES ERROR] $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // SALES BY DATE
  //////////////////////////////////////////////////

  static Future<List<SaleModel>>
      getSalesByDate(
    DateTime date,
  ) async {
    try {
      final sales =
          await getSales();

      return sales.where((
        sale,
      ) {
        return sale.createdAt.year ==
                date.year &&
            sale.createdAt.month ==
                date.month &&
            sale.createdAt.day ==
                date.day;
      }).toList();
    } catch (e) {
      debugPrint(
        '[DATE SALES ERROR] $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // TODAY SALES
  //////////////////////////////////////////////////

  static Future<List<SaleModel>>
      getTodaySales() async {
    return await getSalesByDate(
      DateTime.now(),
    );
  }

  //////////////////////////////////////////////////
  // TOTAL SALES VALUE
  //////////////////////////////////////////////////

  static Future<double>
      getTotalSalesValue() async {
    try {
      final sales =
          await getSales();

      double total = 0;

      for (final sale
          in sales) {
        total +=
            calculateNetSale(
          sale,
        );
      }

      if (total < 0) {
        return 0;
      }

      return total;
    } catch (e) {
      debugPrint(
        '[TOTAL SALES ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // TOTAL PROFIT
  //////////////////////////////////////////////////

  static Future<double>
      getTotalProfit() async {
    try {
      final sales =
          await getSales();

      double total = 0;

      for (final sale
          in sales) {
        //////////////////////////////////////////////////
        // SKIP VOIDED
        //////////////////////////////////////////////////

        if (sale.isVoided) {
          continue;
        }

        //////////////////////////////////////////////////
        // SKIP REFUNDED
        //////////////////////////////////////////////////

        if (sale.isRefunded) {
          continue;
        }

        total += safeDouble(
          sale.profit,
        );
      }

      if (total < 0) {
        return 0;
      }

      return total;
    } catch (e) {
      debugPrint(
        '[TOTAL PROFIT ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // TOTAL ORDERS
  //////////////////////////////////////////////////

  static Future<int>
      getTotalOrders() async {
    try {
      final sales =
          await getSales();

      int count = 0;

      for (final sale
          in sales) {
        if (sale.isVoided) {
          continue;
        }

        count++;
      }

      return count;
    } catch (e) {
      debugPrint(
        '[TOTAL ORDERS ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // TOTAL REFUNDED
  //////////////////////////////////////////////////

  static Future<int>
      getRefundedCount() async {
    try {
      final sales =
          await getSales();

      int count = 0;

      for (final sale
          in sales) {
        if (sale.isRefunded) {
          count++;
        }
      }

      return count;
    } catch (e) {
      debugPrint(
        '[REFUNDED COUNT ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // TOTAL VOIDED
  //////////////////////////////////////////////////

  static Future<int>
      getVoidedCount() async {
    try {
      final sales =
          await getSales();

      int count = 0;

      for (final sale
          in sales) {
        if (sale.isVoided) {
          count++;
        }
      }

      return count;
    } catch (e) {
      debugPrint(
        '[VOIDED COUNT ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // TOTAL HELD
  //////////////////////////////////////////////////

  static Future<int>
      getHeldCount() async {
    try {
      final sales =
          await getSales();

      int count = 0;

      for (final sale
          in sales) {
        if (sale.isHeld) {
          count++;
        }
      }

      return count;
    } catch (e) {
      debugPrint(
        '[HELD COUNT ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // CASHIER SALES VALUE
  //////////////////////////////////////////////////

  static Future<double>
      getCashierSalesValue(
    String cashierId,
  ) async {
    try {
      final sales =
          await getSalesByCashier(
        cashierId,
      );

      double total = 0;

      for (final sale
          in sales) {
        total +=
            calculateNetSale(
          sale,
        );
      }

      return total;
    } catch (e) {
      debugPrint(
        '[CASHIER VALUE ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // CASHIER ORDERS
  //////////////////////////////////////////////////

  static Future<int>
      getCashierOrders(
    String cashierId,
  ) async {
    try {
      final sales =
          await getSalesByCashier(
        cashierId,
      );

      return sales.length;
    } catch (e) {
      debugPrint(
        '[CASHIER ORDERS ERROR] $e',
      );

      return 0;
    }
  }
}