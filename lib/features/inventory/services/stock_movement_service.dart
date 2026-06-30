import 'package:flutter/foundation.dart';

import 'package:hive/hive.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/stock_movement_model.dart';

//////////////////////////////////////////////////
// CONSTANTS
//////////////////////////////////////////////////

import '../utils/inventory_constants.dart';

class StockMovementService {
  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  StockMovementService();

  //////////////////////////////////////////////////
  // BOX
  //////////////////////////////////////////////////

  static const String
      _boxName =
      InventoryConstants
          .stockMovementsBox;

  //////////////////////////////////////////////////
  // OPEN BOX
  //////////////////////////////////////////////////

  static Future<Box> openBox() async {
    try {
      if (!Hive.isBoxOpen(
        _boxName,
      )) {
        return await Hive.openBox(
          _boxName,
        );
      }

      return Hive.box(
        _boxName,
      );
    } catch (e) {
      throw Exception(
        'Failed to open stock movement box: $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // SAVE MOVEMENT
  //////////////////////////////////////////////////

  Future<void> saveMovement({
    required StockMovementModel
        movement,
  }) async {
    try {
      //////////////////////////////////////////////////
      // VALIDATION
      //////////////////////////////////////////////////

      if (!movement.isValid) {
        throw Exception(
          'Invalid stock movement.',
        );
      }

      //////////////////////////////////////////////////
      // BOX
      //////////////////////////////////////////////////

      final box =
          await openBox();

      //////////////////////////////////////////////////
      // DUPLICATE BLOCK
      //////////////////////////////////////////////////

      final exists =
          box.containsKey(
        movement.id,
      );

      if (exists) {
        debugPrint(
          'Duplicate movement blocked -> ${movement.id}',
        );

        return;
      }

      //////////////////////////////////////////////////
      // SAVE
      //////////////////////////////////////////////////

      await box.put(
        movement.id,
        movement.toMap(),
      );

      //////////////////////////////////////////////////
      // FLUSH
      //////////////////////////////////////////////////

      await box.flush();

      debugPrint(
        'MOVEMENT SAVED -> ${movement.id}',
      );
    } catch (e) {
      debugPrint(
        'Save movement error: $e',
      );

      rethrow;
    }
  }

  //////////////////////////////////////////////////
  // UPDATE MOVEMENT
  //////////////////////////////////////////////////

  Future<void> updateMovement({
    required StockMovementModel
        movement,
  }) async {
    try {
      final box =
          await openBox();

      await box.put(
        movement.id,
        movement.toMap(),
      );

      await box.flush();
    } catch (e) {
      debugPrint(
        'Update movement error: $e',
      );

      rethrow;
    }
  }

  //////////////////////////////////////////////////
  // GET ALL MOVEMENTS
  //////////////////////////////////////////////////

  Future<
          List<
              StockMovementModel>>
      getAllMovements() async {
    try {
      final box =
          await openBox();

      final List<
              StockMovementModel>
          movements = [];

      for (final item
          in box.values) {
        try {
          //////////////////////////////////////////////////
          // INVALID
          //////////////////////////////////////////////////

          if (item == null) {
            continue;
          }

          if (item is! Map) {
            continue;
          }

          //////////////////////////////////////////////////
          // PARSE
          //////////////////////////////////////////////////

          final movement =
              StockMovementModel
                  .fromMap(
            Map<dynamic,
                dynamic>.from(
              item,
            ),
          );

          //////////////////////////////////////////////////
          // CORRUPTED
          //////////////////////////////////////////////////

          if (movement
              .isCorrupted) {
            continue;
          }

          movements.add(
            movement,
          );
        } catch (e) {
          debugPrint(
            'Movement parse error: $e',
          );
        }
      }

      //////////////////////////////////////////////////
      // SORT
      //////////////////////////////////////////////////

      movements.sort(
        (a, b) => b.createdAt
            .compareTo(
          a.createdAt,
        ),
      );

      return movements;
    } catch (e) {
      debugPrint(
        'Get movements error: $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // GET MOVEMENT BY ID
  //////////////////////////////////////////////////

  Future<
          StockMovementModel?>
      getMovementById(
    String id,
  ) async {
    try {
      if (id.trim().isEmpty) {
        return null;
      }

      final box =
          await openBox();

      final raw =
          box.get(id);

      if (raw == null) {
        return null;
      }

      if (raw is! Map) {
        return null;
      }

      final movement =
          StockMovementModel
              .fromMap(
        Map<dynamic,
            dynamic>.from(
          raw,
        ),
      );

      if (movement
          .isCorrupted) {
        return null;
      }

      return movement;
    } catch (e) {
      debugPrint(
        'Get movement error: $e',
      );

      return null;
    }
  }

  //////////////////////////////////////////////////
  // GET BY TRANSACTION
  //////////////////////////////////////////////////

  Future<
          List<
              StockMovementModel>>
      getMovementsByTransaction(
    String transactionId,
  ) async {
    try {
      final movements =
          await getAllMovements();

      return movements.where((
        movement,
      ) {
        return movement
                .transactionId ==
            transactionId;
      }).toList();
    } catch (e) {
      debugPrint(
        'Get transaction movements error: $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // GET PRODUCT MOVEMENTS
  //////////////////////////////////////////////////

  Future<
          List<
              StockMovementModel>>
      getProductMovements(
    String productId,
  ) async {
    try {
      final movements =
          await getAllMovements();

      return movements.where((
        movement,
      ) {
        return movement
                .productId ==
            productId;
      }).toList();
    } catch (e) {
      debugPrint(
        'Get product movements error: $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // UNRECONCILED MOVEMENTS
  //////////////////////////////////////////////////

  Future<
          List<
              StockMovementModel>>
      getUnreconciledMovements() async {
    try {
      final movements =
          await getAllMovements();

      return movements.where((
        movement,
      ) {
        return movement
            .needsRecovery;
      }).toList();
    } catch (e) {
      debugPrint(
        'Get unreconciled movements error: $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // CORRUPTED MOVEMENTS
  //////////////////////////////////////////////////

  Future<
          List<
              StockMovementModel>>
      getCorruptedMovements() async {
    try {
      final movements =
          await getAllMovements();

      return movements.where((
        movement,
      ) {
        return movement
            .isCorrupted;
      }).toList();
    } catch (e) {
      debugPrint(
        'Get corrupted movements error: $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // DELETE MOVEMENT
  //////////////////////////////////////////////////

  Future<void>
      deleteMovement(
    String id,
  ) async {
    try {
      if (id.trim().isEmpty) {
        return;
      }

      final box =
          await openBox();

      await box.delete(id);

      await box.flush();
    } catch (e) {
      debugPrint(
        'Delete movement error: $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // CLEAR ALL
  //////////////////////////////////////////////////

  Future<void>
      clearAllMovements() async {
    try {
      final box =
          await openBox();

      await box.clear();

      await box.flush();
    } catch (e) {
      debugPrint(
        'Clear movements error: $e',
      );
    }
  }
}