import 'package:flutter/foundation.dart';

//////////////////////////////////////////////////
// PRODUCTS
//////////////////////////////////////////////////

import '../../products/models/product_model.dart';
import '../../products/services/product_service.dart';

//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////

import '../../audit_logs/services/audit_log_service.dart';

//////////////////////////////////////////////////
// ENUMS
//////////////////////////////////////////////////

import '../enums/stock_movement_type.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/stock_movement_model.dart';

//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import 'stock_movement_service.dart';

class InventoryReconciliationService {
  //////////////////////////////////////////////////
  // SERVICES
  //////////////////////////////////////////////////

  final StockMovementService
      _movementService =
      StockMovementService();

  //////////////////////////////////////////////////
  // NEGATIVE STOCK PRODUCTS
  //////////////////////////////////////////////////

  Future<List<ProductModel>>
      findNegativeStockProducts() async {
    try {
      final products =
          await ProductService
              .getAllProducts();

      return products.where((
        product,
      ) {
        return product.stock < 0 ||
            product
                .inventoryCorrupted;
      }).toList();
    } catch (e) {
      debugPrint(
        'NEGATIVE STOCK SCAN ERROR -> $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // CORRUPTED MOVEMENTS
  //////////////////////////////////////////////////

  Future<List<StockMovementModel>>
      findCorruptedMovements() async {
    try {
      final movements =
          await _movementService
              .getAllMovements();

      return movements.where((
        movement,
      ) {
        return movement
            .isCorrupted;
      }).toList();
    } catch (e) {
      debugPrint(
        'CORRUPTED MOVEMENT SCAN ERROR -> $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // DUPLICATE MOVEMENTS
  //////////////////////////////////////////////////

  Future<List<StockMovementModel>>
      findDuplicateMovements() async {
    try {
      final movements =
          await _movementService
              .getAllMovements();

      final Map<
          String,
          List<
              StockMovementModel>> map = {};

      //////////////////////////////////////////////////
      // BUILD FINGERPRINTS
      //////////////////////////////////////////////////

      for (final movement
          in movements) {
        final fingerprint =
            '${movement.transactionId}|'
            '${movement.productId}|'
            '${movement.type.name}|'
            '${movement.quantity}';

        map.putIfAbsent(
          fingerprint,
          () => [],
        );

        map[fingerprint]!
            .add(
          movement,
        );
      }

      //////////////////////////////////////////////////
      // DUPLICATES
      //////////////////////////////////////////////////

      final List<
              StockMovementModel>
          duplicates = [];

      map.forEach((
        key,
        values,
      ) {
        if (values.length > 1) {
          duplicates.addAll(
            values,
          );
        }
      });

      return duplicates;
    } catch (e) {
      debugPrint(
        'DUPLICATE MOVEMENT SCAN ERROR -> $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // ORPHAN MOVEMENTS
  //////////////////////////////////////////////////

  Future<List<StockMovementModel>>
      findOrphanMovements() async {
    try {
      final movements =
          await _movementService
              .getAllMovements();

      final products =
          await ProductService
              .getAllProducts();

      final Set<String>
          productIds =
          products
              .map(
                (e) => e.id,
              )
              .toSet();

      final List<
              StockMovementModel>
          orphans = [];

      //////////////////////////////////////////////////
      // CHECK PRODUCTS
      //////////////////////////////////////////////////

      for (final movement
          in movements) {
        if (!productIds.contains(
          movement.productId,
        )) {
          orphans.add(
            movement,
          );
        }
      }

      return orphans;
    } catch (e) {
      debugPrint(
        'ORPHAN MOVEMENT SCAN ERROR -> $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // REBUILD PRODUCT STOCK
  //////////////////////////////////////////////////

  Future<int>
      rebuildProductStock(
    String productId,
  ) async {
    try {
      //////////////////////////////////////////////////
      // PRODUCT
      //////////////////////////////////////////////////

      final product =
          await ProductService
              .getProductById(
        productId,
      );

      if (product == null) {
        throw Exception(
          'Product not found.',
        );
      }

      //////////////////////////////////////////////////
      // MOVEMENTS
      //////////////////////////////////////////////////

      final allMovements =
          await _movementService
              .getAllMovements();

      final movements =
          allMovements.where((
        movement,
      ) {
        return movement
                .productId ==
            productId;
      }).toList();

      //////////////////////////////////////////////////
      // SORT
      //////////////////////////////////////////////////

      movements.sort((
        a,
        b,
      ) {
        return a.createdAt
            .compareTo(
          b.createdAt,
        );
      });

      //////////////////////////////////////////////////
      // REBUILD
      //////////////////////////////////////////////////

      int stock = 0;

      for (final movement
          in movements) {
        //////////////////////////////////////////////////
        // SKIP CORRUPTED
        //////////////////////////////////////////////////

        if (movement
            .isCorrupted) {
          continue;
        }

        //////////////////////////////////////////////////
        // SALES
        //////////////////////////////////////////////////

        if (movement.type ==
            StockMovementType
                .sale) {
          stock -=
              movement.quantity;
        }

        //////////////////////////////////////////////////
        // REFUNDS
        //////////////////////////////////////////////////

        else if (movement
                .type ==
            StockMovementType
                .refund) {
          stock +=
              movement.quantity;
        }

        //////////////////////////////////////////////////
        // ADJUSTMENTS
        //////////////////////////////////////////////////

        else if (movement
                .type ==
            StockMovementType
                .adjustment) {
          stock =
              movement.newStock;
        }
      }

      //////////////////////////////////////////////////
      // NEVER NEGATIVE
      //////////////////////////////////////////////////

      if (stock < 0) {
        stock = 0;
      }

      //////////////////////////////////////////////////
      // UPDATE PRODUCT
      //////////////////////////////////////////////////

      final updatedProduct =
          product.copyWith(
        stock: stock,

        inventoryVersion:
            product
                    .inventoryVersion +
                1,

        recoveryRequired:
            false,

        inventoryCorrupted:
            false,

        updatedAt:
            DateTime.now(),

        metadata: {
          ...product.metadata,
          'lastRebuild':
              DateTime.now()
                  .toIso8601String(),
        },
      );

      await ProductService
          .updateProduct(
        updatedProduct,
      );

      //////////////////////////////////////////////////
      // AUDIT
      //////////////////////////////////////////////////

      try {
        await AuditLogService
            .logSystemEvent(
          action:
              'INVENTORY_REBUILT',

          description:
              'Inventory rebuilt for ${product.name}',

          metadata: {
            'productId':
                product.id,
            'newStock':
                stock,
          },
        );
      } catch (_) {}

      return stock;
    } catch (e) {
      debugPrint(
        'REBUILD INVENTORY ERROR -> $e',
      );

      rethrow;
    }
  }

  //////////////////////////////////////////////////
  // RECONCILE INVENTORY
  //////////////////////////////////////////////////

  Future<void>
      reconcileEntireInventory() async {
    try {
      //////////////////////////////////////////////////
      // PRODUCTS
      //////////////////////////////////////////////////

      final products =
          await ProductService
              .getAllProducts();

      //////////////////////////////////////////////////
      // REBUILD EACH
      //////////////////////////////////////////////////

      for (final product
          in products) {
        try {
          await rebuildProductStock(
            product.id,
          );
        } catch (e) {
          debugPrint(
            'RECONCILIATION ERROR -> $e',
          );
        }
      }

      //////////////////////////////////////////////////
      // AUDIT
      //////////////////////////////////////////////////

      try {
        await AuditLogService
            .logSystemEvent(
          action:
              'FULL_INVENTORY_RECONCILIATION',

          description:
              'Entire inventory reconciled.',
        );
      } catch (_) {}
    } catch (e) {
      debugPrint(
        'FULL RECONCILIATION ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // DETECT INVENTORY CORRUPTION
  //////////////////////////////////////////////////

  Future<List<String>>
      detectInventoryCorruption() async {
    final List<String>
        issues = [];

    try {
      //////////////////////////////////////////////////
      // PRODUCTS
      //////////////////////////////////////////////////

      final products =
          await ProductService
              .getAllProducts();

      for (final product
          in products) {
        if (product
            .inventoryCorrupted) {
          issues.add(
            'Corrupted inventory -> ${product.name}',
          );
        }

        if (product.stock < 0) {
          issues.add(
            'Negative stock -> ${product.name}',
          );
        }
      }

      //////////////////////////////////////////////////
      // MOVEMENTS
      //////////////////////////////////////////////////

      final movements =
          await _movementService
              .getAllMovements();

      for (final movement
          in movements) {
        if (movement
            .isCorrupted) {
          issues.add(
            'Corrupted movement -> ${movement.id}',
          );
        }
      }
    } catch (e) {
      debugPrint(
        'CORRUPTION DETECTION ERROR -> $e',
      );
    }

    return issues;
  }
}