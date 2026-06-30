
import '../enums/refund_status.dart';

class RefundModel {
  //////////////////////////////////////////////////
  // IDENTIFICATION
  //////////////////////////////////////////////////

  final String id;

  final String refundNumber;

  //////////////////////////////////////////////////
  // SALE
  //////////////////////////////////////////////////

  final String saleId;

  final String receiptNumber;

  //////////////////////////////////////////////////
  // CASHIER
  //////////////////////////////////////////////////

  final String cashierId;

  final String cashierName;

  //////////////////////////////////////////////////
  // CUSTOMER
  //////////////////////////////////////////////////

  final String customerName;

  //////////////////////////////////////////////////
  // REFUND
  //////////////////////////////////////////////////

  final double refundAmount;

  final RefundStatus status;

  final String reason;

  //////////////////////////////////////////////////
  // ITEMS
  //////////////////////////////////////////////////

  final List<Map<String, dynamic>>
      refundedItems;

  //////////////////////////////////////////////////
  // SECURITY
  //////////////////////////////////////////////////

  final bool approved;

  final String approvedBy;

  //////////////////////////////////////////////////
  // TRANSACTION
  //////////////////////////////////////////////////

  final String transactionId;

  final String recoveryId;

  final bool recoveryRequired;

  final bool inventoryRestored;

  final bool auditLogged;

  final int retryCount;

  final String lastError;

  //////////////////////////////////////////////////
  // METADATA
  //////////////////////////////////////////////////

  final Map<String, dynamic>
      metadata;

  //////////////////////////////////////////////////
  // DATES
  //////////////////////////////////////////////////

  final DateTime createdAt;

  final DateTime updatedAt;

  final DateTime? completedAt;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const RefundModel({
    //////////////////////////////////////////////////
    // IDS
    //////////////////////////////////////////////////

    required this.id,

    required this.refundNumber,

    //////////////////////////////////////////////////
    // SALE
    //////////////////////////////////////////////////

    required this.saleId,

    required this.receiptNumber,

    //////////////////////////////////////////////////
    // CASHIER
    //////////////////////////////////////////////////

    required this.cashierId,

    required this.cashierName,

    //////////////////////////////////////////////////
    // CUSTOMER
    //////////////////////////////////////////////////

    required this.customerName,

    //////////////////////////////////////////////////
    // REFUND
    //////////////////////////////////////////////////

    required this.refundAmount,

    required this.status,

    required this.reason,

    //////////////////////////////////////////////////
    // ITEMS
    //////////////////////////////////////////////////

    required this.refundedItems,

    //////////////////////////////////////////////////
    // SECURITY
    //////////////////////////////////////////////////

    required this.approved,

    required this.approvedBy,

    //////////////////////////////////////////////////
    // TRANSACTION
    //////////////////////////////////////////////////

    required this.transactionId,

    required this.recoveryId,

    required this.recoveryRequired,

    required this.inventoryRestored,

    required this.auditLogged,

    required this.retryCount,

    required this.lastError,

    //////////////////////////////////////////////////
    // METADATA
    //////////////////////////////////////////////////

    required this.metadata,

    //////////////////////////////////////////////////
    // DATES
    //////////////////////////////////////////////////

    required this.createdAt,

    required this.updatedAt,

    this.completedAt,
  });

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
  // SAFE BOOL
  //////////////////////////////////////////////////

  static bool safeBool(
    dynamic value,
  ) {
    try {
      if (value == null) {
        return false;
      }

      if (value is bool) {
        return value;
      }

      return value
              .toString()
              .toLowerCase() ==
          'true';
    } catch (_) {
      return false;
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
  // SAFE DATE
  //////////////////////////////////////////////////

  static DateTime? parseDate(
    dynamic value,
  ) {
    try {
      if (value == null) {
        return null;
      }

      if (value is int) {
        return DateTime
            .fromMillisecondsSinceEpoch(
          value,
        );
      }

      return DateTime.tryParse(
        value.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  //////////////////////////////////////////////////
  // VALID
  //////////////////////////////////////////////////

  bool get isValid {
    if (id.trim().isEmpty) {
      return false;
    }

    if (saleId
        .trim()
        .isEmpty) {
      return false;
    }

    if (refundAmount < 0) {
      return false;
    }

    return true;
  }

  //////////////////////////////////////////////////
  // STATUS
  //////////////////////////////////////////////////

  bool get isCompleted {
    return status ==
        RefundStatus.completed;
  }

  bool get isFailed {
    return status ==
        RefundStatus.failed;
  }

  bool get isCancelled {
    return status ==
        RefundStatus.cancelled;
  }

  bool get isProcessing {
    return status ==
        RefundStatus.processing;
  }

  //////////////////////////////////////////////////
  // RECOVERY
  //////////////////////////////////////////////////

  bool get needsRecovery {
    if (recoveryRequired) {
      return true;
    }

    if (!inventoryRestored) {
      return true;
    }

    if (!auditLogged) {
      return true;
    }

    if (isFailed) {
      return true;
    }

    return false;
  }

  bool get canRetry {
    return isFailed &&
        retryCount < 5;
  }

  bool get isRecoverable {
    return needsRecovery &&
        canRetry;
  }

  //////////////////////////////////////////////////
  // CORRUPTION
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

  RefundModel copyWith({
    String? id,
    String? refundNumber,
    String? saleId,
    String? receiptNumber,
    String? cashierId,
    String? cashierName,
    String? customerName,
    double? refundAmount,
    RefundStatus? status,
    String? reason,
    List<Map<String, dynamic>>?
        refundedItems,
    bool? approved,
    String? approvedBy,
    String? transactionId,
    String? recoveryId,
    bool? recoveryRequired,
    bool? inventoryRestored,
    bool? auditLogged,
    int? retryCount,
    String? lastError,
    Map<String, dynamic>?
        metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
  }) {
    return RefundModel(
      //////////////////////////////////////////////////
      // IDS
      //////////////////////////////////////////////////

      id: id ?? this.id,

      refundNumber:
          refundNumber ??
              this.refundNumber,

      //////////////////////////////////////////////////
      // SALE
      //////////////////////////////////////////////////

      saleId:
          saleId ?? this.saleId,

      receiptNumber:
          receiptNumber ??
              this.receiptNumber,

      //////////////////////////////////////////////////
      // CASHIER
      //////////////////////////////////////////////////

      cashierId:
          cashierId ??
              this.cashierId,

      cashierName:
          cashierName ??
              this.cashierName,

      //////////////////////////////////////////////////
      // CUSTOMER
      //////////////////////////////////////////////////

      customerName:
          customerName ??
              this.customerName,

      //////////////////////////////////////////////////
      // REFUND
      //////////////////////////////////////////////////

      refundAmount:
          refundAmount ??
              this.refundAmount,

      status:
          status ?? this.status,

      reason:
          reason ?? this.reason,

      //////////////////////////////////////////////////
      // ITEMS
      //////////////////////////////////////////////////

      refundedItems:
          refundedItems !=
                  null
              ? refundedItems
                  .map(
                    (
                      item,
                    ) =>
                        Map<String,
                            dynamic>.from(
                      item,
                    ),
                  )
                  .toList()
              : this
                  .refundedItems
                  .map(
                    (
                      item,
                    ) =>
                        Map<String,
                            dynamic>.from(
                      item,
                    ),
                  )
                  .toList(),

      //////////////////////////////////////////////////
      // SECURITY
      //////////////////////////////////////////////////

      approved:
          approved ??
              this.approved,

      approvedBy:
          approvedBy ??
              this.approvedBy,

      //////////////////////////////////////////////////
      // TRANSACTION
      //////////////////////////////////////////////////

      transactionId:
          transactionId ??
              this.transactionId,

      recoveryId:
          recoveryId ??
              this.recoveryId,

      recoveryRequired:
          recoveryRequired ??
              this
                  .recoveryRequired,

      inventoryRestored:
          inventoryRestored ??
              this
                  .inventoryRestored,

      auditLogged:
          auditLogged ??
              this.auditLogged,

      retryCount:
          (retryCount ??
                  this.retryCount) <
              0
          ? 0
          : (retryCount ??
              this.retryCount),

      lastError:
          lastError ??
              this.lastError,

      //////////////////////////////////////////////////
      // METADATA
      //////////////////////////////////////////////////

      metadata:
          Map<String,
              dynamic>.from(
        metadata ??
            this.metadata,
      ),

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
    final corrupted =
        isCorrupted;

    return {
      //////////////////////////////////////////////////
      // IDS
      //////////////////////////////////////////////////

      'id': id.trim(),

      'refundNumber':
          refundNumber.trim(),

      //////////////////////////////////////////////////
      // SALE
      //////////////////////////////////////////////////

      'saleId':
          saleId.trim(),

      'receiptNumber':
          receiptNumber.trim(),

      //////////////////////////////////////////////////
      // CASHIER
      //////////////////////////////////////////////////

      'cashierId':
          cashierId.trim(),

      'cashierName':
          cashierName.trim(),

      //////////////////////////////////////////////////
      // CUSTOMER
      //////////////////////////////////////////////////

      'customerName':
          customerName.trim(),

      //////////////////////////////////////////////////
      // REFUND
      //////////////////////////////////////////////////

      'refundAmount':
          refundAmount < 0
              ? 0
              : refundAmount,

      'status':
          status.name,

      'reason':
          reason.trim(),

      //////////////////////////////////////////////////
      // ITEMS
      //////////////////////////////////////////////////

      'refundedItems':
          refundedItems
              .map(
                (
                  item,
                ) =>
                    Map<String,
                        dynamic>.from(
                  item,
                ),
              )
              .toList(),

      //////////////////////////////////////////////////
      // SECURITY
      //////////////////////////////////////////////////

      'approved':
          approved,

      'approvedBy':
          approvedBy.trim(),

      //////////////////////////////////////////////////
      // TRANSACTION
      //////////////////////////////////////////////////

      'transactionId':
          transactionId.trim(),

      'recoveryId':
          recoveryId.trim(),

      'recoveryRequired':
          recoveryRequired ||
              corrupted,

      'inventoryRestored':
          inventoryRestored,

      'auditLogged':
          auditLogged,

      'retryCount':
          retryCount < 0
              ? 0
              : retryCount,

      'lastError':
          lastError.trim(),

      //////////////////////////////////////////////////
      // METADATA
      //////////////////////////////////////////////////

      'metadata':
          Map<String,
              dynamic>.from(
        metadata,
      ),

      //////////////////////////////////////////////////
      // DATES
      //////////////////////////////////////////////////

      'createdAt':
          createdAt
              .millisecondsSinceEpoch,

      'updatedAt':
          updatedAt
              .millisecondsSinceEpoch,

      'completedAt':
          completedAt
              ?.millisecondsSinceEpoch,
    };
  }

  //////////////////////////////////////////////////
  // FROM MAP
  //////////////////////////////////////////////////

  factory RefundModel.fromMap(
    Map<dynamic, dynamic> map,
  ) {
    //////////////////////////////////////////////////
    // ITEMS
    //////////////////////////////////////////////////

    final List<
            Map<String, dynamic>>
        items = [];

    try {
      final raw =
          map['refundedItems'];

      if (raw is List) {
        for (final item
            in raw) {
          if (item is Map) {
            items.add(
              Map<String,
                  dynamic>.from(
                item,
              ),
            );
          }
        }
      }
    } catch (_) {}

    //////////////////////////////////////////////////
    // METADATA
    //////////////////////////////////////////////////

    Map<String, dynamic>
        metadata = {};

    try {
      final raw =
          map['metadata'];

      if (raw is Map) {
        metadata =
            Map<String,
                dynamic>.from(
          raw,
        );
      }
    } catch (_) {}

    //////////////////////////////////////////////////
    // STATUS
    //////////////////////////////////////////////////

    RefundStatus status =
        RefundStatus.pending;

    try {
      status = RefundStatus
          .values
          .firstWhere(
        (e) =>
            e.name ==
            map['status'],
        orElse:
            () =>
                RefundStatus
                    .pending,
      );
    } catch (_) {}

    //////////////////////////////////////////////////
    // RETRIES
    //////////////////////////////////////////////////

    int retries =
        safeInt(
      map['retryCount'],
    );

    if (retries < 0) {
      retries = 0;
    }

    //////////////////////////////////////////////////
    // RETURN
    //////////////////////////////////////////////////

    return RefundModel(
      //////////////////////////////////////////////////
      // IDS
      //////////////////////////////////////////////////

      id: safeString(
        map['id'],
      ),

      refundNumber:
          safeString(
        map['refundNumber'],
      ),

      //////////////////////////////////////////////////
      // SALE
      //////////////////////////////////////////////////

      saleId: safeString(
        map['saleId'],
      ),

      receiptNumber:
          safeString(
        map['receiptNumber'],
      ),

      //////////////////////////////////////////////////
      // CASHIER
      //////////////////////////////////////////////////

      cashierId:
          safeString(
        map['cashierId'],
      ),

      cashierName:
          safeString(
        map['cashierName'],
      ),

      //////////////////////////////////////////////////
      // CUSTOMER
      //////////////////////////////////////////////////

      customerName:
          safeString(
        map['customerName'],
      ),

      //////////////////////////////////////////////////
      // REFUND
      //////////////////////////////////////////////////

      refundAmount:
          safeDouble(
        map['refundAmount'],
      ),

      status: status,

      reason: safeString(
        map['reason'],
      ),

      //////////////////////////////////////////////////
      // ITEMS
      //////////////////////////////////////////////////

      refundedItems: items,

      //////////////////////////////////////////////////
      // SECURITY
      //////////////////////////////////////////////////

      approved:
          safeBool(
        map['approved'],
      ),

      approvedBy:
          safeString(
        map['approvedBy'],
      ),

      //////////////////////////////////////////////////
      // TRANSACTION
      //////////////////////////////////////////////////

      transactionId:
          safeString(
        map['transactionId'],
      ),

      recoveryId:
          safeString(
        map['recoveryId'],
      ),

      recoveryRequired:
          safeBool(
        map[
            'recoveryRequired'],
      ),

      inventoryRestored:
          safeBool(
        map[
            'inventoryRestored'],
      ),

      auditLogged:
          safeBool(
        map['auditLogged'],
      ),

      retryCount:
          retries,

      lastError:
          safeString(
        map['lastError'],
      ),

      //////////////////////////////////////////////////
      // METADATA
      //////////////////////////////////////////////////

      metadata:
          Map<String,
              dynamic>.from(
        metadata,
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
          ) ??
          DateTime.now(),

      completedAt:
          parseDate(
        map['completedAt'],
      ),
    );
  }

  //////////////////////////////////////////////////
  // EMPTY
  //////////////////////////////////////////////////

  factory RefundModel.empty() {
    return RefundModel(
      //////////////////////////////////////////////////
      // IDS
      //////////////////////////////////////////////////

      id: '',

      refundNumber: '',

      //////////////////////////////////////////////////
      // SALE
      //////////////////////////////////////////////////

      saleId: '',

      receiptNumber: '',

      //////////////////////////////////////////////////
      // CASHIER
      //////////////////////////////////////////////////

      cashierId: '',

      cashierName: '',

      //////////////////////////////////////////////////
      // CUSTOMER
      //////////////////////////////////////////////////

      customerName: '',

      //////////////////////////////////////////////////
      // REFUND
      //////////////////////////////////////////////////

      refundAmount: 0,

      status:
          RefundStatus.pending,

      reason: '',

      //////////////////////////////////////////////////
      // ITEMS
      //////////////////////////////////////////////////

      refundedItems:
          const [],

      //////////////////////////////////////////////////
      // SECURITY
      //////////////////////////////////////////////////

      approved: false,

      approvedBy: '',

      //////////////////////////////////////////////////
      // TRANSACTION
      //////////////////////////////////////////////////

      transactionId: '',

      recoveryId: '',

      recoveryRequired:
          false,

      inventoryRestored:
          false,

      auditLogged: false,

      retryCount: 0,

      lastError: '',

      //////////////////////////////////////////////////
      // METADATA
      //////////////////////////////////////////////////

      metadata: const {},

      //////////////////////////////////////////////////
      // DATES
      //////////////////////////////////////////////////

      createdAt:
          DateTime.now(),

      updatedAt:
          DateTime.now(),

      completedAt: null,
    );
  }
}
