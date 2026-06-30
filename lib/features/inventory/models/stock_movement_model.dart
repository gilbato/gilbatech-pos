
import '../enums/stock_movement_type.dart';

class StockMovementModel {
  //////////////////////////////////////////////////
  // IDENTIFICATION
  //////////////////////////////////////////////////

  final String id;

  //////////////////////////////////////////////////
  // PRODUCT
  //////////////////////////////////////////////////

  final String productId;

  final String productName;

  //////////////////////////////////////////////////
  // MOVEMENT
  //////////////////////////////////////////////////

  final int quantity;

  final int previousStock;

  final int newStock;

  final StockMovementType type;

  //////////////////////////////////////////////////
  // REFERENCES
  //////////////////////////////////////////////////

  final String referenceId;

  final String transactionId;

  final String recoveryId;

  //////////////////////////////////////////////////
  // CASHIER
  //////////////////////////////////////////////////

  final String cashierId;

  //////////////////////////////////////////////////
  // RECOVERY
  //////////////////////////////////////////////////

  final bool recoveryRequired;

  final bool isReconciled;

  final int movementVersion;

  //////////////////////////////////////////////////
  // METADATA
  //////////////////////////////////////////////////

  final Map<String, dynamic>
      metadata;

  //////////////////////////////////////////////////
  // DATES
  //////////////////////////////////////////////////

  final DateTime createdAt;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const StockMovementModel({
    //////////////////////////////////////////////////
    // IDS
    //////////////////////////////////////////////////

    required this.id,

    //////////////////////////////////////////////////
    // PRODUCT
    //////////////////////////////////////////////////

    required this.productId,

    required this.productName,

    //////////////////////////////////////////////////
    // MOVEMENT
    //////////////////////////////////////////////////

    required this.quantity,

    required this.previousStock,

    required this.newStock,

    required this.type,

    //////////////////////////////////////////////////
    // REFERENCES
    //////////////////////////////////////////////////

    required this.referenceId,

    required this.transactionId,

    required this.recoveryId,

    //////////////////////////////////////////////////
    // CASHIER
    //////////////////////////////////////////////////

    required this.cashierId,

    //////////////////////////////////////////////////
    // RECOVERY
    //////////////////////////////////////////////////

    required this.recoveryRequired,

    required this.isReconciled,

    required this.movementVersion,

    //////////////////////////////////////////////////
    // METADATA
    //////////////////////////////////////////////////

    required this.metadata,

    //////////////////////////////////////////////////
    // DATES
    //////////////////////////////////////////////////

    required this.createdAt,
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

      if (value is double) {
        return value.toInt();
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
  // SAFE DATE
  //////////////////////////////////////////////////

  static DateTime parseDate(
    dynamic value,
  ) {
    try {
      if (value == null) {
        return DateTime.now();
      }

      if (value is int) {
        return DateTime
            .fromMillisecondsSinceEpoch(
          value,
        );
      }

      return DateTime.tryParse(
            value.toString(),
          ) ??
          DateTime.now();
    } catch (_) {
      return DateTime.now();
    }
  }

  //////////////////////////////////////////////////
  // VALID
  //////////////////////////////////////////////////

  bool get isValid {
    if (id.trim().isEmpty) {
      return false;
    }

    if (productId
        .trim()
        .isEmpty) {
      return false;
    }

    if (quantity <= 0) {
      return false;
    }

    return true;
  }

  //////////////////////////////////////////////////
  // CORRUPTION
  //////////////////////////////////////////////////

  bool get isCorrupted {
    if (!isValid) {
      return true;
    }

    if (movementVersion < 1) {
      return true;
    }

    if (newStock < 0) {
      return true;
    }

    return false;
  }

  //////////////////////////////////////////////////
  // RECOVERY
  //////////////////////////////////////////////////

  bool get needsRecovery {
    return recoveryRequired ||
        !isReconciled ||
        isCorrupted;
  }

  //////////////////////////////////////////////////
  // COPY WITH
  //////////////////////////////////////////////////

  StockMovementModel copyWith({
    String? id,
    String? productId,
    String? productName,
    int? quantity,
    int? previousStock,
    int? newStock,
    StockMovementType? type,
    String? referenceId,
    String? transactionId,
    String? recoveryId,
    String? cashierId,
    bool? recoveryRequired,
    bool? isReconciled,
    int? movementVersion,
    Map<String, dynamic>?
        metadata,
    DateTime? createdAt,
  }) {
    return StockMovementModel(
      //////////////////////////////////////////////////
      // IDS
      //////////////////////////////////////////////////

      id: id ?? this.id,

      //////////////////////////////////////////////////
      // PRODUCT
      //////////////////////////////////////////////////

      productId:
          productId ??
              this.productId,

      productName:
          productName ??
              this.productName,

      //////////////////////////////////////////////////
      // MOVEMENT
      //////////////////////////////////////////////////

      quantity:
          quantity ??
              this.quantity,

      previousStock:
          previousStock ??
              this.previousStock,

      newStock:
          newStock ??
              this.newStock,

      type: type ?? this.type,

      //////////////////////////////////////////////////
      // REFERENCES
      //////////////////////////////////////////////////

      referenceId:
          referenceId ??
              this.referenceId,

      transactionId:
          transactionId ??
              this.transactionId,

      recoveryId:
          recoveryId ??
              this.recoveryId,

      //////////////////////////////////////////////////
      // CASHIER
      //////////////////////////////////////////////////

      cashierId:
          cashierId ??
              this.cashierId,

      //////////////////////////////////////////////////
      // RECOVERY
      //////////////////////////////////////////////////

      recoveryRequired:
          recoveryRequired ??
              this
                  .recoveryRequired,

      isReconciled:
          isReconciled ??
              this
                  .isReconciled,

      movementVersion:
          (movementVersion ??
                  this
                      .movementVersion) <
              1
          ? 1
          : (movementVersion ??
              this
                  .movementVersion),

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

      //////////////////////////////////////////////////
      // PRODUCT
      //////////////////////////////////////////////////

      'productId':
          productId.trim(),

      'productName':
          productName.trim(),

      //////////////////////////////////////////////////
      // MOVEMENT
      //////////////////////////////////////////////////

      'quantity':
          quantity <= 0
              ? 0
              : quantity,

      'previousStock':
          previousStock < 0
              ? 0
              : previousStock,

      'newStock':
          newStock < 0
              ? 0
              : newStock,

      'type': type.name,

      //////////////////////////////////////////////////
      // REFERENCES
      //////////////////////////////////////////////////

      'referenceId':
          referenceId.trim(),

      'transactionId':
          transactionId.trim(),

      'recoveryId':
          recoveryId.trim(),

      //////////////////////////////////////////////////
      // CASHIER
      //////////////////////////////////////////////////

      'cashierId':
          cashierId.trim(),

      //////////////////////////////////////////////////
      // RECOVERY
      //////////////////////////////////////////////////

      'recoveryRequired':
          recoveryRequired ||
              corrupted,

      'isReconciled':
          isReconciled,

      'movementVersion':
          movementVersion <
                  1
              ? 1
              : movementVersion,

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
    };
  }

  //////////////////////////////////////////////////
  // FROM MAP
  //////////////////////////////////////////////////

  factory StockMovementModel
      .fromMap(
    Map<dynamic, dynamic> map,
  ) {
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
    // TYPE
    //////////////////////////////////////////////////

    StockMovementType type =
        StockMovementType
            .adjustment;

    try {
      type =
          StockMovementType
              .values
              .firstWhere(
        (e) =>
            e.name ==
            map['type'],
        orElse:
            () =>
                StockMovementType
                    .adjustment,
      );
    } catch (_) {}

    //////////////////////////////////////////////////
    // VERSION
    //////////////////////////////////////////////////

    int version =
        safeInt(
      map['movementVersion'],
    );

    if (version < 1) {
      version = 1;
    }

    //////////////////////////////////////////////////
    // RETURN
    //////////////////////////////////////////////////

    return StockMovementModel(
      //////////////////////////////////////////////////
      // IDS
      //////////////////////////////////////////////////

      id: safeString(
        map['id'],
      ),

      //////////////////////////////////////////////////
      // PRODUCT
      //////////////////////////////////////////////////

      productId:
          safeString(
        map['productId'],
      ),

      productName:
          safeString(
        map['productName'],
      ),

      //////////////////////////////////////////////////
      // MOVEMENT
      //////////////////////////////////////////////////

      quantity:
          safeInt(
        map['quantity'],
      ),

      previousStock:
          safeInt(
        map[
            'previousStock'],
      ),

      newStock:
          safeInt(
        map['newStock'],
      ),

      type: type,

      //////////////////////////////////////////////////
      // REFERENCES
      //////////////////////////////////////////////////

      referenceId:
          safeString(
        map['referenceId'],
      ),

      transactionId:
          safeString(
        map['transactionId'],
      ),

      recoveryId:
          safeString(
        map['recoveryId'],
      ),

      //////////////////////////////////////////////////
      // CASHIER
      //////////////////////////////////////////////////

      cashierId:
          safeString(
        map['cashierId'],
      ),

      //////////////////////////////////////////////////
      // RECOVERY
      //////////////////////////////////////////////////

      recoveryRequired:
          safeBool(
        map[
            'recoveryRequired'],
      ),

      isReconciled:
          safeBool(
        map[
            'isReconciled'],
      ),

      movementVersion:
          version,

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
      ),
    );
  }

  //////////////////////////////////////////////////
  // EMPTY
  //////////////////////////////////////////////////

  factory StockMovementModel
      .empty() {
    return StockMovementModel(
      //////////////////////////////////////////////////
      // IDS
      //////////////////////////////////////////////////

      id: '',

      //////////////////////////////////////////////////
      // PRODUCT
      //////////////////////////////////////////////////

      productId: '',

      productName: '',

      //////////////////////////////////////////////////
      // MOVEMENT
      //////////////////////////////////////////////////

      quantity: 0,

      previousStock: 0,

      newStock: 0,

      type:
          StockMovementType
              .adjustment,

      //////////////////////////////////////////////////
      // REFERENCES
      //////////////////////////////////////////////////

      referenceId: '',

      transactionId: '',

      recoveryId: '',

      //////////////////////////////////////////////////
      // CASHIER
      //////////////////////////////////////////////////

      cashierId: '',

      //////////////////////////////////////////////////
      // RECOVERY
      //////////////////////////////////////////////////

      recoveryRequired:
          false,

      isReconciled: false,

      movementVersion: 1,

      //////////////////////////////////////////////////
      // METADATA
      //////////////////////////////////////////////////

      metadata: const {},

      //////////////////////////////////////////////////
      // DATES
      //////////////////////////////////////////////////

      createdAt:
          DateTime.now(),
    );
  }
}
