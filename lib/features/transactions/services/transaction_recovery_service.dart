import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

//////////////////////////////////////////////////
// ENUMS
//////////////////////////////////////////////////

import '../enums/transaction_state.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/pending_transaction_model.dart';

//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import '../../inventory/services/inventory_transaction_service.dart';
import 'refund_transaction_service.dart';
import 'sales_transaction_service.dart';
import 'transaction_lock_service.dart';

class TransactionRecoveryService {
  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  TransactionRecoveryService._();

  //////////////////////////////////////////////////
  // BOX
  //////////////////////////////////////////////////

  static const String boxName =
      'pendingTransactionsBox';

  //////////////////////////////////////////////////
  // CONFIGURATION
  //////////////////////////////////////////////////

  static const int maxRetryCount =
      5;

  static const Duration
      recoveryTimeout =
      Duration(
    seconds: 45,
  );

  static const Duration
      staleTransactionAge =
      Duration(
    days: 7,
  );

  //////////////////////////////////////////////////
  // INITIALIZATION
  //////////////////////////////////////////////////

  static bool _initialized =
      false;

  //////////////////////////////////////////////////
  // OPEN BOX
  //////////////////////////////////////////////////

  static Future<Box> openBox() async {
    try {
      if (!Hive.isBoxOpen(
        boxName,
      )) {
        return await Hive.openBox(
          boxName,
        );
      }

      return Hive.box(
        boxName,
      );
    } catch (e) {
      throw Exception(
        'Failed to open recovery box: $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // INITIALIZE
  //////////////////////////////////////////////////

  static Future<void>
      initialize() async {
    try {
      if (_initialized) {
        return;
      }

      //////////////////////////////////////////////////
      // OPEN BOX
      //////////////////////////////////////////////////

      await openBox();

      //////////////////////////////////////////////////
      // CLEAN STALE LOCKS
      //////////////////////////////////////////////////

      await TransactionLockService
          .cleanupStaleLocks();

      //////////////////////////////////////////////////
      // AUTO RECOVER
      //////////////////////////////////////////////////

      await recoverPendingTransactions();

      //////////////////////////////////////////////////
      // MARK INITIALIZED
      //////////////////////////////////////////////////

      _initialized = true;

      debugPrint(
        'TRANSACTION RECOVERY INITIALIZED',
      );
    } catch (e) {
      debugPrint(
        'RECOVERY INITIALIZATION ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // LEGACY INITIALIZER
  //////////////////////////////////////////////////

  static Future<void>
      initializeRecovery() async {
    await initialize();
  }

  //////////////////////////////////////////////////
  // SAVE TRANSACTION
  //////////////////////////////////////////////////

  static Future<void>
      saveTransaction(
    PendingTransactionModel
        transaction,
  ) async {
    try {
      final box =
          await openBox();

      await box.put(
        transaction.id,
        transaction.toMap(),
      );

      await box.flush();
    } catch (e) {
      debugPrint(
        'SAVE TRANSACTION ERROR -> $e',
      );

      rethrow;
    }
  }

  //////////////////////////////////////////////////
  // UPDATE TRANSACTION
  //////////////////////////////////////////////////

  static Future<void>
      updateTransaction(
    PendingTransactionModel
        transaction,
  ) async {
    try {
      final updated =
          transaction.copyWith(
        updatedAt:
            DateTime.now(),
      );

      await saveTransaction(
        updated,
      );
    } catch (e) {
      debugPrint(
        'UPDATE TRANSACTION ERROR -> $e',
      );

      rethrow;
    }
  }

  //////////////////////////////////////////////////
  // GET TRANSACTION
  //////////////////////////////////////////////////

  static Future<
          PendingTransactionModel?>
      getTransaction(
    String transactionId,
  ) async {
    try {
      final box =
          await openBox();

      final data =
          box.get(
        transactionId,
      );

      if (data == null) {
        return null;
      }

      return PendingTransactionModel
          .fromMap(
        Map<String, dynamic>.from(
          data,
        ),
      );
    } catch (e) {
      debugPrint(
        'GET TRANSACTION ERROR -> $e',
      );

      return null;
    }
  }

  //////////////////////////////////////////////////
  // GET TRANSACTIONS
  //////////////////////////////////////////////////

  static Future<
          List<
              PendingTransactionModel>>
      getTransactions() async {
    try {
      final box =
          await openBox();

      final List<
              PendingTransactionModel>
          transactions = [];

      for (final item
          in box.values) {
        try {
          final transaction =
              PendingTransactionModel
                  .fromMap(
            Map<String,
                dynamic>.from(
              item,
            ),
          );

          transactions.add(
            transaction,
          );
        } catch (e) {
          debugPrint(
            'TRANSACTION PARSE ERROR -> $e',
          );
        }
      }

      //////////////////////////////////////////////////
      // SORT
      //////////////////////////////////////////////////

      transactions.sort(
        (a, b) => b.createdAt
            .compareTo(
          a.createdAt,
        ),
      );

      return transactions;
    } catch (e) {
      debugPrint(
        'GET TRANSACTIONS ERROR -> $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // GET PENDING TRANSACTIONS
  //////////////////////////////////////////////////

  static Future<
          List<
              PendingTransactionModel>>
      getPendingTransactions() async {
    try {
      final transactions =
          await getTransactions();

      return transactions.where((
        transaction,
      ) {
        return transaction.state !=
            TransactionState
                .completed;
      }).toList();
    } catch (e) {
      debugPrint(
        'GET PENDING ERROR -> $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // GET FAILED TRANSACTIONS
  //////////////////////////////////////////////////

  static Future<
          List<
              PendingTransactionModel>>
      getFailedTransactions() async {
    try {
      final transactions =
          await getTransactions();

      return transactions.where((
        transaction,
      ) {
        return transaction.state ==
            TransactionState
                .failed;
      }).toList();
    } catch (e) {
      debugPrint(
        'GET FAILED ERROR -> $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // DELETE TRANSACTION
  //////////////////////////////////////////////////

  static Future<void>
      deleteTransaction(
    String transactionId,
  ) async {
    try {
      final box =
          await openBox();

      await box.delete(
        transactionId,
      );

      await box.flush();
    } catch (e) {
      debugPrint(
        'DELETE TRANSACTION ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // MARK COMPLETED
  //////////////////////////////////////////////////

  static Future<void>
      markCompleted(
    String transactionId,
  ) async {
    try {
      final transaction =
          await getTransaction(
        transactionId,
      );

      if (transaction == null) {
        return;
      }

      final updated =
          transaction.copyWith(
        state:
            TransactionState
                .completed,
        completedAt:
            DateTime.now(),
        updatedAt:
            DateTime.now(),
        recoveryRequired:
            false,
        lastError: '',
      );

      await updateTransaction(
        updated,
      );

      //////////////////////////////////////////////////
      // RELEASE LOCK
      //////////////////////////////////////////////////

      await TransactionLockService
          .releaseLock(
        transactionId,
      );

      debugPrint(
        'TRANSACTION COMPLETED -> $transactionId',
      );
    } catch (e) {
      debugPrint(
        'MARK COMPLETED ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // MARK FAILED
  //////////////////////////////////////////////////

  static Future<void>
      markFailed({
    required String
        transactionId,
    required String error,
  }) async {
    try {
      final transaction =
          await getTransaction(
        transactionId,
      );

      if (transaction == null) {
        return;
      }

      final updated =
          transaction.copyWith(
        state:
            TransactionState
                .failed,
        retryCount:
            transaction.retryCount +
                1,
        recoveryRequired:
            true,
        lastError: error,
        updatedAt:
            DateTime.now(),
      );

      await updateTransaction(
        updated,
      );

      //////////////////////////////////////////////////
      // RELEASE LOCK
      //////////////////////////////////////////////////

      await TransactionLockService
          .releaseLock(
        transactionId,
      );

      debugPrint(
        'TRANSACTION FAILED -> $transactionId',
      );
    } catch (e) {
      debugPrint(
        'MARK FAILED ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // RECOVER PENDING
  //////////////////////////////////////////////////

  static Future<void>
      recoverPendingTransactions() async {
    try {
      final transactions =
          await getTransactions();

      for (final transaction
          in transactions) {
        //////////////////////////////////////////////////
        // SKIP COMPLETED
        //////////////////////////////////////////////////

        if (transaction.state ==
            TransactionState
                .completed) {
          continue;
        }

        //////////////////////////////////////////////////
        // RETRY LIMIT
        //////////////////////////////////////////////////

        if (transaction.retryCount >=
            maxRetryCount) {
          continue;
        }

        //////////////////////////////////////////////////
        // RECOVER
        //////////////////////////////////////////////////

        await recoverTransaction(
          transaction,
        );
      }
    } catch (e) {
      debugPrint(
        'RECOVER PENDING ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // RECOVER TRANSACTION
  //////////////////////////////////////////////////

  static Future<void>
      recoverTransaction(
    PendingTransactionModel
        transaction,
  ) async {
    try {
      //////////////////////////////////////////////////
      // INVALID
      //////////////////////////////////////////////////

      if (transaction.id
          .trim()
          .isEmpty) {
        return;
      }

      //////////////////////////////////////////////////
      // RETRY LIMIT
      //////////////////////////////////////////////////

      if (transaction.retryCount >=
          maxRetryCount) {
        return;
      }

      //////////////////////////////////////////////////
      // ACQUIRE LOCK
      //////////////////////////////////////////////////

      await TransactionLockService
          .acquireLock(
        transaction.id,
      );

      //////////////////////////////////////////////////
      // PROCESSING
      //////////////////////////////////////////////////

      final processing =
          transaction.copyWith(
        state:
            TransactionState
                .processing,
        updatedAt:
            DateTime.now(),
      );

      await updateTransaction(
        processing,
      );

      //////////////////////////////////////////////////
      // EXECUTE
      //////////////////////////////////////////////////

      await Future.any([
        _executeRecovery(
          processing,
        ),
        Future.delayed(
          recoveryTimeout,
          () {
            throw TimeoutException(
              'Recovery timeout',
            );
          },
        ),
      ]);

      //////////////////////////////////////////////////
      // COMPLETE
      //////////////////////////////////////////////////

      await markCompleted(
        transaction.id,
      );
    } catch (e) {
      await markFailed(
        transactionId:
            transaction.id,
        error:
            e.toString(),
      );
    }
  }

  //////////////////////////////////////////////////
  // EXECUTE RECOVERY
  //////////////////////////////////////////////////

  static Future<void>
      _executeRecovery(
    PendingTransactionModel
        transaction,
  ) async {
    try {
      final type =
          transaction
              .transactionType
              .toString()
              .toLowerCase();

      //////////////////////////////////////////////////
      // SALE
      //////////////////////////////////////////////////

      if (type.contains(
        'sale',
      )) {
        final data =
            transaction
                .transactionData;

        await SalesTransactionService
            .processSale(
          cashierId:
              data['cashierId'] ??
                  '',
          cashierName:
              data['cashierName'] ??
                  '',
          cashierRole:
              data['cashierRole'] ??
                  'cashier',
          total:
              (data['total'] ?? 0)
                  .toDouble(),
          profit:
              (data['profit'] ?? 0)
                  .toDouble(),
          totalItems:
              data['totalItems'] ??
                  0,
          paymentMethod:
              data['paymentMethod'] ??
                  'Cash',
          paymentStatus:
              data['paymentStatus'] ??
                  'paid',
          cashAmount:
              (data['cashAmount'] ??
                      0)
                  .toDouble(),
          mobileAmount:
              (data['mobileAmount'] ??
                      0)
                  .toDouble(),
          bankAmount:
              (data['bankAmount'] ??
                      0)
                  .toDouble(),
          creditAmount:
              (data['creditAmount'] ??
                      0)
                  .toDouble(),
          amountPaid:
              (data['amountPaid'] ??
                      0)
                  .toDouble(),
          balance:
              (data['balance'] ??
                      0)
                  .toDouble(),
          customerName:
              data['customerName'] ??
                  '',
          customerPhone:
              data['customerPhone'] ??
                  '',
          transactionReference:
              data[
                      'transactionReference'] ??
                  '',
          transactionStatus:
              data[
                      'transactionStatus'] ??
                  'completed',
          isHeld:
              data['isHeld'] ??
                  false,
          holdReference:
              data['holdReference'] ??
                  '',
          cartItems:
              List<
                  Map<String,
                      dynamic>>.from(
            data['cartItems'] ??
                [],
          ),
          notes:
              data['notes'] ??
                  '',
        );

        return;
      }

      //////////////////////////////////////////////////
      // REFUND
      //////////////////////////////////////////////////

      if (type.contains(
        'refund',
      )) {
        await RefundTransactionService
            .recoverRefund(
          transactionId:
              transaction.id,
        );

        return;
      }

      //////////////////////////////////////////////////
      // INVENTORY
      //////////////////////////////////////////////////

      if (type.contains(
        'inventory',
      )) {
        await InventoryTransactionService
            .repairInventoryTransaction(
          transaction,
        );

        return;
      }

      //////////////////////////////////////////////////
      // UNSUPPORTED
      //////////////////////////////////////////////////

      throw Exception(
        'Unsupported transaction type',
      );
    } catch (e) {
      debugPrint(
        'EXECUTE RECOVERY ERROR -> $e',
      );

      rethrow;
    }
  }

  //////////////////////////////////////////////////
  // CLEAR COMPLETED
  //////////////////////////////////////////////////

  static Future<void>
      clearCompletedTransactions() async {
    try {
      final transactions =
          await getTransactions();

      for (final transaction
          in transactions) {
        if (transaction.state ==
            TransactionState
                .completed) {
          await deleteTransaction(
            transaction.id,
          );
        }
      }
    } catch (e) {
      debugPrint(
        'CLEAR COMPLETED ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // CLEAR STALE
  //////////////////////////////////////////////////

  static Future<void>
      clearStaleTransactions() async {
    try {
      final transactions =
          await getTransactions();

      for (final transaction
          in transactions) {
        final age =
            DateTime.now()
                .difference(
          transaction.createdAt,
        );

        if (age >
            staleTransactionAge) {
          await deleteTransaction(
            transaction.id,
          );
        }
      }
    } catch (e) {
      debugPrint(
        'CLEAR STALE ERROR -> $e',
      );
    }
  }
}