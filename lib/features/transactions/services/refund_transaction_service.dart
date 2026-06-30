import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

//////////////////////////////////////////////////
// TRANSACTIONS
//////////////////////////////////////////////////

import '../enums/transaction_state.dart';
import '../models/pending_transaction_model.dart';

import 'transaction_lock_service.dart';
import 'transaction_recovery_service.dart';

//////////////////////////////////////////////////
// REFUNDS
//////////////////////////////////////////////////

import '../../refunds/models/refund_model.dart';
import '../../refunds/services/refund_service.dart';

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

import '../../sales/models/sale_model.dart';

class RefundTransactionService {
  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  RefundTransactionService();

  //////////////////////////////////////////////////
  // UUID
  //////////////////////////////////////////////////

  static const Uuid _uuid =
      Uuid();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  static bool isProcessing =
      false;

  //////////////////////////////////////////////////
  // TIMEOUT
  //////////////////////////////////////////////////

  static const Duration
      transactionTimeout =
      Duration(
    seconds: 45,
  );

  //////////////////////////////////////////////////
  // PROCESS REFUND
  //////////////////////////////////////////////////

  static Future<RefundModel>
      processRefund({
    required SaleModel sale,

    required String cashierId,

    required String cashierName,

    required String cashierRole,

    required double refundAmount,

    required String reason,

    required List<
            Map<String, dynamic>>
        refundedItems,

    bool approved = false,

    String approvedBy = '',
  }) async {
    //////////////////////////////////////////////////
    // DUPLICATE PROTECTION
    //////////////////////////////////////////////////

    if (isProcessing) {
      throw Exception(
        'Another refund is processing.',
      );
    }

    //////////////////////////////////////////////////
    // VALIDATION
    //////////////////////////////////////////////////

    if (sale.id
        .trim()
        .isEmpty) {
      throw Exception(
        'Invalid sale.',
      );
    }

    if (sale.isRefunded) {
      throw Exception(
        'Sale already refunded.',
      );
    }

    if (refundAmount <= 0) {
      throw Exception(
        'Invalid refund amount.',
      );
    }

    if (refundAmount >
        sale.total) {
      throw Exception(
        'Refund exceeds sale total.',
      );
    }

    if (reason
        .trim()
        .isEmpty) {
      throw Exception(
        'Refund reason required.',
      );
    }

    if (refundedItems
        .isEmpty) {
      throw Exception(
        'Refund items required.',
      );
    }

    //////////////////////////////////////////////////
    // TRANSACTION
    //////////////////////////////////////////////////

    final transactionId =
        _uuid.v4();

    isProcessing = true;

    //////////////////////////////////////////////////
    // LOCK
    //////////////////////////////////////////////////

    await TransactionLockService
        .acquireLock(
      transactionId,
    );

    //////////////////////////////////////////////////
    // PENDING TRANSACTION
    //////////////////////////////////////////////////

    PendingTransactionModel
        pendingTransaction =
        PendingTransactionModel(
      id: transactionId,

      transactionType:
          'refund',

      referenceId:
          sale.id,

      state:
          TransactionState
              .pending,

      saleSaved: false,

      inventoryApplied:
          false,

      refundSaved: false,

      saleUpdated: false,

      auditLogged: false,

      rollbackCompleted:
          false,

      recoveryRequired:
          false,

      retryCount: 0,

      lastError: '',

      transactionData: {
        'saleId': sale.id,

        'receiptNumber':
            sale.receiptNumber,

        'cashierId':
            cashierId,

        'cashierName':
            cashierName,

        'cashierRole':
            cashierRole,

        'refundAmount':
            refundAmount,

        'reason': reason,

        'approved':
            approved,

        'approvedBy':
            approvedBy,

        'refundedItems':
            refundedItems,
      },

      createdAt:
          DateTime.now(),

      updatedAt:
          DateTime.now(),

      completedAt: null,
    );

    try {
      //////////////////////////////////////////////////
      // SAVE
      //////////////////////////////////////////////////

      await TransactionRecoveryService
          .saveTransaction(
        pendingTransaction,
      );

      //////////////////////////////////////////////////
      // PROCESSING
      //////////////////////////////////////////////////

      pendingTransaction =
          pendingTransaction.copyWith(
        state:
            TransactionState
                .processing,

        updatedAt:
            DateTime.now(),
      );

      await TransactionRecoveryService
          .updateTransaction(
        pendingTransaction,
      );

      //////////////////////////////////////////////////
      // EXECUTION
      //////////////////////////////////////////////////

      final refund =
          await Future.any([
        _executeRefund(
          sale: sale,

          cashierId:
              cashierId,

          cashierName:
              cashierName,

          cashierRole:
              cashierRole,

          refundAmount:
              refundAmount,

          reason: reason,

          refundedItems:
              refundedItems,

          approved:
              approved,

          approvedBy:
              approvedBy,

          pendingTransaction:
              pendingTransaction,
        ),

        Future.delayed(
          transactionTimeout,
          () {
            throw TimeoutException(
              'Refund timeout',
            );
          },
        ),
      ]);

      //////////////////////////////////////////////////
      // COMPLETE
      //////////////////////////////////////////////////

      await TransactionRecoveryService
          .markCompleted(
        transactionId,
      );

      debugPrint(
        'REFUND COMPLETED -> ${refund.refundNumber}',
      );

      return refund;
    } catch (e) {
      //////////////////////////////////////////////////
      // FAILED
      //////////////////////////////////////////////////

      await TransactionRecoveryService
          .markFailed(
        transactionId:
            transactionId,
        error:
            e.toString(),
      );

      debugPrint(
        'Refund transaction error: $e',
      );

      rethrow;
    } finally {
      //////////////////////////////////////////////////
      // RELEASE
      //////////////////////////////////////////////////

      await TransactionLockService
          .releaseLock(
        transactionId,
      );

      isProcessing = false;
    }
  }

  //////////////////////////////////////////////////
  // EXECUTE REFUND
  //////////////////////////////////////////////////

  static Future<RefundModel>
      _executeRefund({
    required SaleModel sale,

    required String cashierId,

    required String cashierName,

    required String cashierRole,

    required double refundAmount,

    required String reason,

    required List<
            Map<String, dynamic>>
        refundedItems,

    required bool approved,

    required String approvedBy,

    required PendingTransactionModel
        pendingTransaction,
  }) async {
    //////////////////////////////////////////////////
    // PROCESS REFUND
    //////////////////////////////////////////////////

    final refund =
        await RefundService
            .processRefund(
      sale: sale,

      cashierId:
          cashierId,

      cashierName:
          cashierName,

      cashierRole:
          cashierRole,

      refundAmount:
          refundAmount,

      reason: reason,

      refundedItems:
          refundedItems,

      approved:
          approved,

      approvedBy:
          approvedBy,
    );

    //////////////////////////////////////////////////
    // UPDATE CHECKPOINTS
    //////////////////////////////////////////////////

    final updated =
        pendingTransaction.copyWith(
      inventoryApplied:
          true,

      refundSaved: true,

      saleUpdated: true,

      auditLogged: true,

      updatedAt:
          DateTime.now(),
    );

    await TransactionRecoveryService
        .updateTransaction(
      updated,
    );

    return refund;
  }

  //////////////////////////////////////////////////
  // RECOVER REFUND
  //////////////////////////////////////////////////

  static Future<void>
      recoverRefund({
    required String transactionId,
  }) async {
    debugPrint(
      'Recover refund -> $transactionId',
    );
  }

  //////////////////////////////////////////////////
  // LEGACY SUPPORT
  //////////////////////////////////////////////////

  static Future<void>
      recoverTransaction(
    PendingTransactionModel
        transaction,
  ) async {
    await recoverRefund(
      transactionId:
          transaction.id,
    );
  }
}