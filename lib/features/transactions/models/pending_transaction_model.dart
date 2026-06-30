
import '../enums/transaction_state.dart';

class PendingTransactionModel {
  //////////////////////////////////////////////////
  // IDENTIFICATION
  //////////////////////////////////////////////////

  final String id;

  final String transactionType;

  final String referenceId;

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  final TransactionState state;

  //////////////////////////////////////////////////
  // CHECKPOINTS
  //////////////////////////////////////////////////

  final bool saleSaved;

  final bool inventoryApplied;

  final bool refundSaved;

  final bool saleUpdated;

  final bool auditLogged;

  final bool rollbackCompleted;

  //////////////////////////////////////////////////
  // RECOVERY
  //////////////////////////////////////////////////

  final bool recoveryRequired;

  final int retryCount;

  final String lastError;

  //////////////////////////////////////////////////
  // PAYLOAD
  //////////////////////////////////////////////////

  final Map<String, dynamic>
      transactionData;

  //////////////////////////////////////////////////
  // DATES
  //////////////////////////////////////////////////

  final DateTime createdAt;

  final DateTime? updatedAt;

  final DateTime? completedAt;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const PendingTransactionModel({
    required this.id,
    required this.transactionType,
    required this.referenceId,
    required this.state,
    required this.saleSaved,
    required this.inventoryApplied,
    required this.refundSaved,
    required this.saleUpdated,
    required this.auditLogged,
    required this.rollbackCompleted,
    required this.recoveryRequired,
    required this.retryCount,
    required this.lastError,
    required this.transactionData,
    required this.createdAt,
    this.updatedAt,
    this.completedAt,
  });

  //////////////////////////////////////////////////
  // TYPE HELPERS
  //////////////////////////////////////////////////

  bool get isSale =>
      transactionType ==
      'sale';

  bool get isRefund =>
      transactionType ==
      'refund';

  bool get
      isInventoryAdjustment =>
          transactionType ==
          'inventory_adjustment';

  //////////////////////////////////////////////////
  // STATE HELPERS
  //////////////////////////////////////////////////

  bool get isCompleted =>
      state ==
      TransactionState
          .completed;

  bool get isFailed =>
      state ==
      TransactionState
          .failed;

  bool get isPending =>
      state ==
      TransactionState
          .pending;

  bool get isProcessing =>
      state ==
      TransactionState
          .processing;

  //////////////////////////////////////////////////
  // RECOVERY HELPERS
  //////////////////////////////////////////////////

  bool get needsRecovery {
    if (recoveryRequired) {
      return true;
    }

    if (isCompleted) {
      return false;
    }

    if (rollbackCompleted) {
      return false;
    }

    return true;
  }

  //////////////////////////////////////////////////
  // VALIDATION
  //////////////////////////////////////////////////

  bool get isValid {
    if (id.trim().isEmpty) {
      return false;
    }

    if (transactionType
        .trim()
        .isEmpty) {
      return false;
    }

    if (referenceId
        .trim()
        .isEmpty) {
      return false;
    }

    return true;
  }

  //////////////////////////////////////////////////
  // CORRUPTION CHECK
  //////////////////////////////////////////////////

  bool get isCorrupted {
    if (!isValid) {
      return true;
    }

    if (retryCount < 0) {
      return true;
    }

    return false;
  }

  //////////////////////////////////////////////////
  // COPY WITH
  //////////////////////////////////////////////////

  PendingTransactionModel
      copyWith({
    String? id,
    String? transactionType,
    String? referenceId,
    TransactionState? state,
    bool? saleSaved,
    bool? inventoryApplied,
    bool? refundSaved,
    bool? saleUpdated,
    bool? auditLogged,
    bool? rollbackCompleted,
    bool? recoveryRequired,
    int? retryCount,
    String? lastError,
    Map<String, dynamic>?
        transactionData,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
  }) {
    return PendingTransactionModel(
      //////////////////////////////////////////////////
      // IDS
      //////////////////////////////////////////////////

      id: id ?? this.id,

      transactionType:
          transactionType ??
              this.transactionType,

      referenceId:
          referenceId ??
              this.referenceId,

      //////////////////////////////////////////////////
      // STATE
      //////////////////////////////////////////////////

      state:
          state ?? this.state,

      //////////////////////////////////////////////////
      // CHECKPOINTS
      //////////////////////////////////////////////////

      saleSaved:
          saleSaved ??
              this.saleSaved,

      inventoryApplied:
          inventoryApplied ??
              this.inventoryApplied,

      refundSaved:
          refundSaved ??
              this.refundSaved,

      saleUpdated:
          saleUpdated ??
              this.saleUpdated,

      auditLogged:
          auditLogged ??
              this.auditLogged,

      rollbackCompleted:
          rollbackCompleted ??
              this.rollbackCompleted,

      //////////////////////////////////////////////////
      // RECOVERY
      //////////////////////////////////////////////////

      recoveryRequired:
          recoveryRequired ??
              this.recoveryRequired,

      retryCount:
          retryCount ??
              this.retryCount,

      lastError:
          lastError ??
              this.lastError,

      //////////////////////////////////////////////////
      // PAYLOAD
      //////////////////////////////////////////////////

      transactionData:
          transactionData ??
              this.transactionData,

      //////////////////////////////////////////////////
      // DATES
      //////////////////////////////////////////////////

      createdAt:
          createdAt ??
              this.createdAt,

      updatedAt:
          updatedAt ??
              this.updatedAt,

      completedAt:
          completedAt ??
              this.completedAt,
    );
  }

  //////////////////////////////////////////////////
  // TO MAP
  //////////////////////////////////////////////////

  Map<String, dynamic>
      toMap() {
    return {
      //////////////////////////////////////////////////
      // IDS
      //////////////////////////////////////////////////

      'id': id,

      'transactionType':
          transactionType,

      'referenceId':
          referenceId,

      //////////////////////////////////////////////////
      // STATE
      //////////////////////////////////////////////////

      'state': state.name,

      //////////////////////////////////////////////////
      // CHECKPOINTS
      //////////////////////////////////////////////////

      'saleSaved':
          saleSaved,

      'inventoryApplied':
          inventoryApplied,

      'refundSaved':
          refundSaved,

      'saleUpdated':
          saleUpdated,

      'auditLogged':
          auditLogged,

      'rollbackCompleted':
          rollbackCompleted,

      //////////////////////////////////////////////////
      // RECOVERY
      //////////////////////////////////////////////////

      'recoveryRequired':
          recoveryRequired,

      'retryCount':
          retryCount,

      'lastError':
          lastError,

      //////////////////////////////////////////////////
      // PAYLOAD
      //////////////////////////////////////////////////

      'transactionData':
          transactionData,

      //////////////////////////////////////////////////
      // DATES
      //////////////////////////////////////////////////

      'createdAt':
          createdAt
              .millisecondsSinceEpoch,

      'updatedAt':
          updatedAt
              ?.millisecondsSinceEpoch,

      'completedAt':
          completedAt
              ?.millisecondsSinceEpoch,
    };
  }

  //////////////////////////////////////////////////
  // FROM MAP
  //////////////////////////////////////////////////

  factory PendingTransactionModel
      .fromMap(
    Map<dynamic, dynamic> map,
  ) {
    //////////////////////////////////////////////////
    // SAFE STRING
    //////////////////////////////////////////////////

    String parseString(
      dynamic value,
    ) {
      try {
        if (value == null) {
          return '';
        }

        return value
            .toString();
      } catch (_) {
        return '';
      }
    }

    //////////////////////////////////////////////////
    // SAFE BOOL
    //////////////////////////////////////////////////

    bool parseBool(
      dynamic value,
    ) {
      try {
        return value == true;
      } catch (_) {
        return false;
      }
    }

    //////////////////////////////////////////////////
    // SAFE INT
    //////////////////////////////////////////////////

    int parseInt(
      dynamic value,
    ) {
      try {
        if (value == null) {
          return 0;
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
    // SAFE DATE
    //////////////////////////////////////////////////

    DateTime? parseDate(
      dynamic value,
    ) {
      try {
        if (value == null) {
          return null;
        }

        return DateTime
            .fromMillisecondsSinceEpoch(
          value,
        );
      } catch (_) {
        return null;
      }
    }

    //////////////////////////////////////////////////
    // SAFE MAP
    //////////////////////////////////////////////////

    Map<String, dynamic>
        parseMap(
      dynamic value,
    ) {
      try {
        if (value is Map) {
          return Map<String,
              dynamic>.from(
            value,
          );
        }

        return {};
      } catch (_) {
        return {};
      }
    }

    //////////////////////////////////////////////////
    // SAFE STATE
    //////////////////////////////////////////////////

    TransactionState
        parseState(
      dynamic value,
    ) {
      try {
        return TransactionState
            .values
            .firstWhere(
          (e) =>
              e.name ==
              value,
        );
      } catch (_) {
        return TransactionState
            .pending;
      }
    }

    //////////////////////////////////////////////////
    // RETURN MODEL
    //////////////////////////////////////////////////

    return PendingTransactionModel(
      //////////////////////////////////////////////////
      // IDS
      //////////////////////////////////////////////////

      id: parseString(
        map['id'],
      ),

      transactionType:
          parseString(
        map['transactionType'],
      ),

      referenceId:
          parseString(
        map['referenceId'],
      ),

      //////////////////////////////////////////////////
      // STATE
      //////////////////////////////////////////////////

      state: parseState(
        map['state'],
      ),

      //////////////////////////////////////////////////
      // CHECKPOINTS
      //////////////////////////////////////////////////

      saleSaved:
          parseBool(
        map['saleSaved'],
      ),

      inventoryApplied:
          parseBool(
        map[
            'inventoryApplied'],
      ),

      refundSaved:
          parseBool(
        map['refundSaved'],
      ),

      saleUpdated:
          parseBool(
        map['saleUpdated'],
      ),

      auditLogged:
          parseBool(
        map['auditLogged'],
      ),

      rollbackCompleted:
          parseBool(
        map[
            'rollbackCompleted'],
      ),

      //////////////////////////////////////////////////
      // RECOVERY
      //////////////////////////////////////////////////

      recoveryRequired:
          parseBool(
        map[
            'recoveryRequired'],
      ),

      retryCount:
          parseInt(
        map['retryCount'],
      ),

      lastError:
          parseString(
        map['lastError'],
      ),

      //////////////////////////////////////////////////
      // PAYLOAD
      //////////////////////////////////////////////////

      transactionData:
          parseMap(
        map['transactionData'],
      ),

      //////////////////////////////////////////////////
      // DATES
      //////////////////////////////////////////////////

      createdAt:
          parseDate(
            map['createdAt'],
          ) ??
          DateTime.now(),

      updatedAt:
          parseDate(
        map['updatedAt'],
      ),

      completedAt:
          parseDate(
        map['completedAt'],
      ),
    );
  }

  //////////////////////////////////////////////////
  // EMPTY
  //////////////////////////////////////////////////

  factory PendingTransactionModel
      .empty() {
    return PendingTransactionModel(
      //////////////////////////////////////////////////
      // IDS
      //////////////////////////////////////////////////

      id: '',

      transactionType: '',

      referenceId: '',

      //////////////////////////////////////////////////
      // STATE
      //////////////////////////////////////////////////

      state:
          TransactionState
              .pending,

      //////////////////////////////////////////////////
      // CHECKPOINTS
      //////////////////////////////////////////////////

      saleSaved: false,

      inventoryApplied:
          false,

      refundSaved: false,

      saleUpdated: false,

      auditLogged: false,

      rollbackCompleted:
          false,

      //////////////////////////////////////////////////
      // RECOVERY
      //////////////////////////////////////////////////

      recoveryRequired:
          false,

      retryCount: 0,

      lastError: '',

      //////////////////////////////////////////////////
      // PAYLOAD
      //////////////////////////////////////////////////

      transactionData: const {},

      //////////////////////////////////////////////////
      // DATES
      //////////////////////////////////////////////////

      createdAt:
          DateTime.now(),

      updatedAt: null,

      completedAt: null,
    );
  }
}

