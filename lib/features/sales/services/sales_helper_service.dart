import 'package:flutter/foundation.dart';

import '../models/sale_model.dart';

class SalesHelperService {
  SalesHelperService._();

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
      if (sale.id.trim().isEmpty) {
        return false;
      }

      if (sale.receiptNumber
          .trim()
          .isEmpty) {
        return false;
      }

      if (sale.total < 0) {
        return false;
      }

      if (sale.createdAt.year <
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

      if (sale.isRefunded) {
        total -=
            safeDouble(
          sale.refundedAmount,
        );
      }

      return total < 0
          ? 0
          : total;
    } catch (_) {
      return 0;
    }
  }

  //////////////////////////////////////////////////
  // SANITIZE CART
  //////////////////////////////////////////////////

  static List<Map<String, dynamic>>
      sanitizeCartItems(
    List<Map<String, dynamic>>
        items,
  ) {
    final List<
            Map<String, dynamic>>
        sanitized = [];

    for (final item in items) {
      try {
        final safeItem =
            Map<String, dynamic>.from(
          item,
        );

        final quantity =
            safeInt(
          safeItem['quantity'],
        );

        final product =
            Map<String, dynamic>.from(
          safeItem['product'] ??
              {},
        );

        final sellingPrice =
            safeDouble(
          product[
                  'sellingPrice'] ??
              safeItem['price'],
        );

        final costPrice =
            safeDouble(
          product['costPrice'] ??
              safeItem[
                  'costPrice'],
        );

        safeItem['quantity'] =
            quantity;

        safeItem['price'] =
            sellingPrice;

        safeItem['costPrice'] =
            costPrice;

        safeItem['profit'] =
            (sellingPrice -
                    costPrice) *
                quantity;

        safeItem['total'] =
            sellingPrice *
                quantity;

        sanitized.add(
          safeItem,
        );
      } catch (e) {
        debugPrint(
          '[SANITIZE ERROR] $e',
        );
      }
    }

    return sanitized;
  }
}