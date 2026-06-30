import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../products/services/product_service.dart';
import '../../transactions/models/pending_transaction_model.dart';

import '../enums/stock_movement_type.dart';
import '../models/stock_movement_model.dart';
import 'stock_movement_service.dart';
import 'stock_validation_service.dart';

class InventoryTransactionService {

  InventoryTransactionService();

  static const Uuid _uuid = Uuid();

  static final StockMovementService
      _movementService =
      StockMovementService();

  static final Set<String>
      _movementLocks = {};

//////////////////////////////////////////////////
// SAFE INT
//////////////////////////////////////////////////

  static int safeInt(
    dynamic value,
  ) {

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
  }

//////////////////////////////////////////////////
// PROCESS SALE
//////////////////////////////////////////////////

  static Future<void>
  processSale(
    dynamic sale,
  ) async {

    try {

      final items =
          sale.cartItems
              as List;

      for (final item
          in items) {

        await deductStockFromMap(

          item:
          Map<String,
              dynamic>.from(
            item,
          ),

          cashierId:
              sale.cashierId,

          referenceId:
              sale.id,

          transactionId:
              sale.id,

        );
      }

    } catch (e) {

      debugPrint(
        '[PROCESS SALE] $e',
      );

    }

  }

//////////////////////////////////////////////////
// DEDUCT STOCK
//////////////////////////////////////////////////

  static Future<void>
  deductStockFromMap({

    required Map<String,dynamic>
        item,

    required String
        cashierId,

    required String
        referenceId,

    required String
        transactionId,

  }) async {

    final productId =
        item['productId']
            ?.toString() ??
            '';

    final quantity =
        safeInt(
      item['quantity'],
    );

    final product =
        await ProductService
            .getProductById(
      productId,
    );

    if (product == null) {
      return;
    }

    final canSell =
        StockValidationService
            .canSell(

      availableStock:
          product.stock,

      requestedQuantity:
          quantity,

    );

    if (!canSell) {

      throw Exception(
        'Insufficient stock',
      );

    }

    final updated =
        product.copyWith(

      stock:
          product.stock -
              quantity,

      updatedAt:
          DateTime.now(),

    );

    await ProductService
        .updateProduct(
      updated,
    );

    await _saveMovement(

      product:
          product,

      quantity:
          quantity,

      previousStock:
          product.stock,

      newStock:
          product.stock -
              quantity,

      type:
          StockMovementType
              .sale,

      cashierId:
          cashierId,

      referenceId:
          referenceId,

      transactionId:
          transactionId,

    );

  }

//////////////////////////////////////////////////
// RESTORE STOCK
//////////////////////////////////////////////////

  static Future<void>
  restoreStockFromMap(
    Map<String,dynamic>
        item,
  ) async {

    final productId =
        item['productId']
            ?.toString() ??
            '';

    final quantity =
        safeInt(
      item['quantity'],
    );

    final product =
        await ProductService
            .getProductById(
      productId,
    );

    if (product == null) {
      return;
    }

    await ProductService
        .updateProduct(

      product.copyWith(

        stock:
            product.stock +
                quantity,

        updatedAt:
            DateTime.now(),

      ),

    );

  }

//////////////////////////////////////////////////
// SAVE MOVEMENT
//////////////////////////////////////////////////

  static Future<void>
  _saveMovement({

    required dynamic
        product,

    required int
        quantity,

    required int
        previousStock,

    required int
        newStock,

    required
    StockMovementType
        type,

    required String
        cashierId,

    required String
        referenceId,

    required String
        transactionId,

  }) async {

    final movement =
        StockMovementModel(

      id:
          _uuid.v4(),

      transactionId:
          transactionId,

      referenceId:
          referenceId,

      recoveryId: '',

      recoveryRequired:
          false,

      isReconciled:
          true,

      movementVersion:
          1,

      productId:
          product.id,

      productName:
          product.name,

      quantity:
          quantity,

      previousStock:
          previousStock,

      newStock:
          newStock,

      type:
          type,

      cashierId:
          cashierId,

      metadata:
          const {},

      createdAt:
          DateTime.now(),

    );

    await _movementService
        .saveMovement(
      movement:
          movement,
    );

  }

//////////////////////////////////////////////////
// RECOVERY
//////////////////////////////////////////////////

  static Future<void>
  repairInventoryTransaction(
    PendingTransactionModel
        transaction,
  ) async {

    debugPrint(
      'Repair: ${transaction.id}',
    );

  }

//////////////////////////////////////////////////
// ACTIVE MOVEMENTS
//////////////////////////////////////////////////

  static List<String>
  getActiveMovements() {

    return _movementLocks
        .toList();

  }

}