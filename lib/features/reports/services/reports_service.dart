import 'package:flutter/foundation.dart';

//////////////////////////////////////////////////
// PRODUCTS
//////////////////////////////////////////////////

import '../../products/models/product_model.dart';
import '../../products/services/product_service.dart';

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

import '../../sales/models/sale_model.dart';
import '../../sales/services/sales_service.dart';

class ReportsService {
  ReportsService._();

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
  // SAFE INT
  //////////////////////////////////////////////////

  static int safeInt(
    dynamic value,
  ) {
    try {
      if (value == null) {
        return 0;
      }

      if (value is int) {
        return value;
      }

      return int.tryParse(
            value.toString(),
          ) ??
          0;
    } catch (_) {
      return 0;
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
      // VOIDED
      //////////////////////////////////////////////////

      if (sale.isVoided) {
        return false;
      }

      //////////////////////////////////////////////////
      // HELD
      //////////////////////////////////////////////////

      if (sale.isHeld) {
        return false;
      }

      //////////////////////////////////////////////////
      // INVALID TOTAL
      //////////////////////////////////////////////////

      if (sale.total < 0) {
        return false;
      }

      return true;
    } catch (_) {
      return false;
    }
  }

  //////////////////////////////////////////////////
  // VALID PRODUCT
  //////////////////////////////////////////////////

  static bool isValidProduct(
    ProductModel product,
  ) {
    try {
      if (product.id
          .trim()
          .isEmpty) {
        return false;
      }

      if (product.name
          .trim()
          .isEmpty) {
        return false;
      }

      return true;
    } catch (_) {
      return false;
    }
  }

  //////////////////////////////////////////////////
  // FILTER SALES
  //////////////////////////////////////////////////

  static List<SaleModel>
      filterValidSales(
    List<SaleModel> sales,
  ) {
    try {
      final Map<String, SaleModel>
          uniqueSales = {};

      for (final sale
          in sales) {
        if (!isValidSale(
          sale,
        )) {
          continue;
        }

        uniqueSales[sale.id] =
            sale;
      }

      final cleaned =
          uniqueSales.values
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
      _getSales() async {
    try {
      final sales =
          await SalesService
              .getSales();

      return filterValidSales(
        sales,
      );
    } catch (e) {
      debugPrint(
        '[REPORT SALES ERROR] $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // TODAY FILTER
  //////////////////////////////////////////////////

  static bool isToday(
    DateTime date,
  ) {
    final now =
        DateTime.now();

    return date.year ==
            now.year &&
        date.month ==
            now.month &&
        date.day == now.day;
  }

  //////////////////////////////////////////////////
  // SAME MONTH
  //////////////////////////////////////////////////

  static bool isCurrentMonth(
    DateTime date,
  ) {
    final now =
        DateTime.now();

    return date.year ==
            now.year &&
        date.month ==
            now.month;
  }

  //////////////////////////////////////////////////
  // NET SALE
  //////////////////////////////////////////////////

  static double calculateNetSale(
    SaleModel sale,
  ) {
    try {
      double total =
          safeDouble(
        sale.total,
      );

      //////////////////////////////////////////////////
      // REFUND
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
  // TODAY SALES
  //////////////////////////////////////////////////

  static Future<double>
      getTodaySales() async {
    try {
      final sales =
          await _getSales();

      double total = 0;

      for (final sale
          in sales) {
        if (!isToday(
          sale.createdAt,
        )) {
          continue;
        }

        total +=
            calculateNetSale(
          sale,
        );
      }

      return total;
    } catch (e) {
      debugPrint(
        '[TODAY SALES ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // TODAY PROFIT
  //////////////////////////////////////////////////

  static Future<double>
      getTodayProfit() async {
    try {
      final sales =
          await _getSales();

      double total = 0;

      for (final sale
          in sales) {
        if (!isToday(
          sale.createdAt,
        )) {
          continue;
        }

        //////////////////////////////////////////////////
        // SKIP REFUNDS
        //////////////////////////////////////////////////

        if (sale.isRefunded) {
          continue;
        }

        total += safeDouble(
          sale.profit,
        );
      }

      return total;
    } catch (e) {
      debugPrint(
        '[TODAY PROFIT ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // TODAY ORDERS
  //////////////////////////////////////////////////

  static Future<int>
      getTodayOrders() async {
    try {
      final sales =
          await _getSales();

      int count = 0;

      for (final sale
          in sales) {
        if (isToday(
          sale.createdAt,
        )) {
          count++;
        }
      }

      return count;
    } catch (e) {
      debugPrint(
        '[TODAY ORDERS ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // TOTAL SALES
  //////////////////////////////////////////////////

  static Future<double>
      getTotalSales() async {
    try {
      final sales =
          await _getSales();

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
          await _getSales();

      double total = 0;

      for (final sale
          in sales) {
        if (sale.isRefunded) {
          continue;
        }

        total += safeDouble(
          sale.profit,
        );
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
  // WEEKLY SALES
  //////////////////////////////////////////////////

  static Future<double>
      getWeeklySales() async {
    try {
      final sales =
          await _getSales();

      final weekAgo =
          DateTime.now()
              .subtract(
        const Duration(
          days: 7,
        ),
      );

      double total = 0;

      for (final sale
          in sales) {
        if (sale.createdAt
            .isAfter(
          weekAgo,
        )) {
          total +=
              calculateNetSale(
            sale,
          );
        }
      }

      return total;
    } catch (e) {
      debugPrint(
        '[WEEKLY SALES ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // MONTHLY SALES
  //////////////////////////////////////////////////

  static Future<double>
      getMonthlySales() async {
    try {
      final sales =
          await _getSales();

      double total = 0;

      for (final sale
          in sales) {
        if (isCurrentMonth(
          sale.createdAt,
        )) {
          total +=
              calculateNetSale(
            sale,
          );
        }
      }

      return total;
    } catch (e) {
      debugPrint(
        '[MONTHLY SALES ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // LOW STOCK PRODUCTS
  //////////////////////////////////////////////////

  static Future<
          List<ProductModel>>
      getLowStockProducts() async {
    try {
      final products =
          await ProductService
              .getProducts();

      final List<ProductModel>
          results = [];

      for (final product
          in products) {
        if (!isValidProduct(
          product,
        )) {
          continue;
        }

        if (product.stock <=
            product.minStock) {
          results.add(
            product,
          );
        }
      }

      //////////////////////////////////////////////////
      // SORT
      //////////////////////////////////////////////////

      results.sort(
        (
          a,
          b,
        ) {
          return a.stock
              .compareTo(
            b.stock,
          );
        },
      );

      return results;
    } catch (e) {
      debugPrint(
        '[LOW STOCK ERROR] $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // OUT OF STOCK
  //////////////////////////////////////////////////

  static Future<
          List<ProductModel>>
      getOutOfStockProducts() async {
    try {
      final products =
          await ProductService
              .getProducts();

      final List<ProductModel>
          results = [];

      for (final product
          in products) {
        if (!isValidProduct(
          product,
        )) {
          continue;
        }

        if (product.stock <=
            0) {
          results.add(
            product,
          );
        }
      }

      return results;
    } catch (e) {
      debugPrint(
        '[OUT OF STOCK ERROR] $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // INVENTORY VALUE
  //////////////////////////////////////////////////

  static Future<double>
      getInventoryValue() async {
    try {
      final products =
          await ProductService
              .getProducts();

      double total = 0;

      for (final product
          in products) {
        if (!isValidProduct(
          product,
        )) {
          continue;
        }

        if (product.stock < 0) {
          continue;
        }

        total +=
            safeDouble(
              product.costPrice,
            ) *
            safeInt(
              product.stock,
            );
      }

      if (total < 0) {
        return 0;
      }

      return total;
    } catch (e) {
      debugPrint(
        '[INVENTORY VALUE ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // TOTAL PRODUCTS
  //////////////////////////////////////////////////

  static Future<int>
      getTotalProducts() async {
    try {
      final products =
          await ProductService
              .getProducts();

      int count = 0;

      for (final product
          in products) {
        if (!isValidProduct(
          product,
        )) {
          continue;
        }

        count++;
      }

      return count;
    } catch (e) {
      debugPrint(
        '[TOTAL PRODUCTS ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // HELD SALES
  //////////////////////////////////////////////////

  static Future<int>
      getHeldSalesCount() async {
    try {
      return await SalesService
          .getHeldSalesCount();
    } catch (e) {
      debugPrint(
        '[HELD SALES ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // CREDIT SALES
  //////////////////////////////////////////////////

  static Future<double>
      getCreditSalesTotal() async {
    try {
      final sales =
          await _getSales();

      double total = 0;

      for (final sale
          in sales) {
        if (sale.balance >
            0) {
          total += safeDouble(
            sale.balance,
          );
        }
      }

      return total;
    } catch (e) {
      debugPrint(
        '[CREDIT SALES ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // CASH SALES
  //////////////////////////////////////////////////

  static Future<double>
      getCashSalesTotal() async {
    try {
      final sales =
          await _getSales();

      double total = 0;

      for (final sale
          in sales) {
        total += safeDouble(
          sale.cashAmount,
        );
      }

      return total;
    } catch (e) {
      debugPrint(
        '[CASH SALES ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // MOBILE SALES
  //////////////////////////////////////////////////

  static Future<double>
      getMobileSalesTotal() async {
    try {
      final sales =
          await _getSales();

      double total = 0;

      for (final sale
          in sales) {
        total += safeDouble(
          sale.mobileAmount,
        );
      }

      return total;
    } catch (e) {
      debugPrint(
        '[MOBILE SALES ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // BANK SALES
  //////////////////////////////////////////////////

  static Future<double>
      getBankSalesTotal() async {
    try {
      final sales =
          await _getSales();

      double total = 0;

      for (final sale
          in sales) {
        total += safeDouble(
          sale.bankAmount,
        );
      }

      return total;
    } catch (e) {
      debugPrint(
        '[BANK SALES ERROR] $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // CASHIER SALES
  //////////////////////////////////////////////////

  static Future<double>
      getCashierSales(
    String cashierId,
  ) async {
    try {
      if (cashierId
          .trim()
          .isEmpty) {
        return 0;
      }

      final sales =
          await _getSales();

      double total = 0;

      for (final sale
          in sales) {
        if (sale.cashierId ==
            cashierId) {
          total +=
              calculateNetSale(
            sale,
          );
        }
      }

      return total;
    } catch (e) {
      debugPrint(
        '[CASHIER SALES ERROR] $e',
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
      if (cashierId
          .trim()
          .isEmpty) {
        return 0;
      }

      final sales =
          await _getSales();

      int count = 0;

      for (final sale
          in sales) {
        if (sale.cashierId ==
            cashierId) {
          count++;
        }
      }

      return count;
    } catch (e) {
      debugPrint(
        '[CASHIER ORDERS ERROR] $e',
      );

      return 0;
    }
  }
}