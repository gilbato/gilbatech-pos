import 'package:flutter/foundation.dart';

//////////////////////////////////////////////////
// MODEL
//////////////////////////////////////////////////

import '../models/low_stock_alert_model.dart';

//////////////////////////////////////////////////
// PRODUCTS
//////////////////////////////////////////////////

import '../../products/models/product_model.dart';

import '../../products/services/product_service.dart';

class LowStockService {
  LowStockService._();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  static bool isLoading =
      false;

  //////////////////////////////////////////////////
  // CACHE
  //////////////////////////////////////////////////

  static List<
          LowStockAlertModel>
      _cachedAlerts = [];

  static DateTime?
      _lastRefresh;

  //////////////////////////////////////////////////
  // CACHE DURATION
  //////////////////////////////////////////////////

  static const Duration
      cacheDuration =
      Duration(
    seconds: 15,
  );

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
  // VALID PRODUCT
  //////////////////////////////////////////////////

  static bool isValidProduct(
    ProductModel product,
  ) {
    //////////////////////////////////////////////////
    // INVALID ID
    //////////////////////////////////////////////////

    if (product.id
        .trim()
        .isEmpty) {
      return false;
    }

    //////////////////////////////////////////////////
    // INVALID NAME
    //////////////////////////////////////////////////

    if (product.name
        .trim()
        .isEmpty) {
      return false;
    }

    return true;
  }

  //////////////////////////////////////////////////
  // IS CRITICAL
  //////////////////////////////////////////////////

  static bool isCritical(
    int stock,
  ) {
    return stock <= 0;
  }

  //////////////////////////////////////////////////
  // IS LOW STOCK
  //////////////////////////////////////////////////

  static bool isLowStock({
    required int stock,
    required int minimum,
  }) {
    return stock <= minimum;
  }

  //////////////////////////////////////////////////
  // HAS VALID CACHE
  //////////////////////////////////////////////////

  static bool hasValidCache() {
    try {
      //////////////////////////////////////////////////
      // NO CACHE
      //////////////////////////////////////////////////

      if (_lastRefresh ==
          null) {
        return false;
      }

      //////////////////////////////////////////////////
      // AGE
      //////////////////////////////////////////////////

      final age =
          DateTime.now()
              .difference(
        _lastRefresh!,
      );

      return age <
          cacheDuration;
    } catch (_) {
      return false;
    }
  }

  //////////////////////////////////////////////////
  // GET ALERTS
  //////////////////////////////////////////////////

  static Future<
          List<
              LowStockAlertModel>>
      getAlerts({
    bool forceRefresh =
        false,
  }) async {
    //////////////////////////////////////////////////
    // CACHE
    //////////////////////////////////////////////////

    if (!forceRefresh &&
        hasValidCache()) {
      return _cachedAlerts;
    }

    //////////////////////////////////////////////////
    // DUPLICATE LOAD PROTECTION
    //////////////////////////////////////////////////

    if (isLoading) {
      return _cachedAlerts;
    }

    try {
      //////////////////////////////////////////////////
      // LOADING
      //////////////////////////////////////////////////

      isLoading = true;

      //////////////////////////////////////////////////
      // PRODUCTS
      //////////////////////////////////////////////////

      final List<ProductModel>
          products =
          await ProductService
              .getProducts();

      //////////////////////////////////////////////////
      // ALERTS
      //////////////////////////////////////////////////

      final List<
              LowStockAlertModel>
          alerts = [];

      //////////////////////////////////////////////////
      // DUPLICATE PROTECTION
      //////////////////////////////////////////////////

      final Set<String>
          processedIds = {};

      //////////////////////////////////////////////////
      // LOOP PRODUCTS
      //////////////////////////////////////////////////

      for (final product
          in products) {
        try {
          //////////////////////////////////////////////////
          // VALIDATION
          //////////////////////////////////////////////////

          if (!isValidProduct(
            product,
          )) {
            continue;
          }

          //////////////////////////////////////////////////
          // DUPLICATE PRODUCT
          //////////////////////////////////////////////////

          if (processedIds
              .contains(
            product.id,
          )) {
            continue;
          }

          processedIds.add(
            product.id,
          );

          //////////////////////////////////////////////////
          // STOCK
          //////////////////////////////////////////////////

          final int minimumStock =
              safeInt(
            product.minStock,
          );

          int currentStock =
              safeInt(
            product.stock,
          );

          //////////////////////////////////////////////////
          // NEGATIVE STOCK PROTECTION
          //////////////////////////////////////////////////

          if (currentStock < 0) {
            currentStock = 0;
          }

          //////////////////////////////////////////////////
          // INVALID MINIMUM
          //////////////////////////////////////////////////

          if (minimumStock <
              0) {
            continue;
          }

          //////////////////////////////////////////////////
          // LOW STOCK
          //////////////////////////////////////////////////

          if (isLowStock(
            stock:
                currentStock,
            minimum:
                minimumStock,
          )) {
            alerts.add(
              LowStockAlertModel(
                //////////////////////////////////////////////////
                // PRODUCT
                //////////////////////////////////////////////////

                productId:
                    product.id,

                productName:
                    product.name
                            .trim()
                            .isEmpty
                        ? 'Unknown Product'
                        : product
                            .name,

                category:
                    product
                            .category
                            .trim()
                            .isEmpty
                        ? 'General'
                        : product
                            .category,

                //////////////////////////////////////////////////
                // STOCK
                //////////////////////////////////////////////////

                currentStock:
                    currentStock
                        .toDouble(),

                minimumStock:
                    minimumStock
                        .toDouble(),

                //////////////////////////////////////////////////
                // STATUS
                //////////////////////////////////////////////////

                isCritical:
                    isCritical(
                  currentStock,
                ),
              ),
            );
          }
        } catch (e) {
          //////////////////////////////////////////////////
          // SKIP CORRUPTED PRODUCT
          //////////////////////////////////////////////////

          debugPrint(
            'Low stock product error: $e',
          );
        }
      }

      //////////////////////////////////////////////////
      // SORT
      //////////////////////////////////////////////////

      alerts.sort(
        (a, b) {
          //////////////////////////////////////////////////
          // CRITICAL FIRST
          //////////////////////////////////////////////////

          if (a.isCritical &&
              !b.isCritical) {
            return -1;
          }

          if (!a.isCritical &&
              b.isCritical) {
            return 1;
          }

          //////////////////////////////////////////////////
          // LOWEST STOCK FIRST
          //////////////////////////////////////////////////

          return a.currentStock
              .compareTo(
            b.currentStock,
          );
        },
      );

      //////////////////////////////////////////////////
      // CACHE
      //////////////////////////////////////////////////

      _cachedAlerts =
          alerts;

      _lastRefresh =
          DateTime.now();

      return alerts;
    } catch (e) {
      debugPrint(
        'Low stock alerts error: $e',
      );

      return _cachedAlerts;
    } finally {
      //////////////////////////////////////////////////
      // RELEASE
      //////////////////////////////////////////////////

      isLoading = false;
    }
  }

  //////////////////////////////////////////////////
  // ALERT COUNT
  //////////////////////////////////////////////////

  static Future<int>
      getAlertsCount() async {
    try {
      final alerts =
          await getAlerts();

      return alerts.length;
    } catch (e) {
      debugPrint(
        'Low stock count error: $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // CRITICAL COUNT
  //////////////////////////////////////////////////

  static Future<int>
      getCriticalCount() async {
    try {
      final alerts =
          await getAlerts();

      return alerts
          .where(
            (alert) =>
                alert
                    .isCritical,
          )
          .length;
    } catch (e) {
      debugPrint(
        'Critical stock count error: $e',
      );

      return 0;
    }
  }

  //////////////////////////////////////////////////
  // HAS ALERTS
  //////////////////////////////////////////////////

  static Future<bool>
      hasAlerts() async {
    try {
      final count =
          await getAlertsCount();

      return count > 0;
    } catch (_) {
      return false;
    }
  }

  //////////////////////////////////////////////////
  // HAS CRITICAL ALERTS
  //////////////////////////////////////////////////

  static Future<bool>
      hasCriticalAlerts() async {
    try {
      final count =
          await getCriticalCount();

      return count > 0;
    } catch (_) {
      return false;
    }
  }

  //////////////////////////////////////////////////
  // FORCE REFRESH
  //////////////////////////////////////////////////

  static Future<void>
      refreshAlerts() async {
    await getAlerts(
      forceRefresh: true,
    );
  }

  //////////////////////////////////////////////////
  // CLEAR CACHE
  //////////////////////////////////////////////////

  static void clearCache() {
    _cachedAlerts = [];

    _lastRefresh = null;
  }

  //////////////////////////////////////////////////
  // INVENTORY HEALTH SCORE
  //////////////////////////////////////////////////

  static Future<double>
      getInventoryHealthScore() async {
    try {
      final products =
          await ProductService
              .getProducts();

      //////////////////////////////////////////////////
      // EMPTY
      //////////////////////////////////////////////////

      if (products.isEmpty) {
        return 100;
      }

      //////////////////////////////////////////////////
      // ALERTS
      //////////////////////////////////////////////////

      final alerts =
          await getAlerts();

      //////////////////////////////////////////////////
      // HEALTH
      //////////////////////////////////////////////////

      final affected =
          alerts.length;

      final total =
          products.length;

      final healthy =
          total - affected;

      //////////////////////////////////////////////////
      // SCORE
      //////////////////////////////////////////////////

      return ((healthy /
                      total) *
                  100)
              .clamp(
        0,
        100,
      );
    } catch (_) {
      return 0;
    }
  }
}