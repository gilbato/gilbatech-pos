class RefundItemModel {
  //////////////////////////////////////////////////
  // PRODUCT
  //////////////////////////////////////////////////

  final String productId;
  final String productName;
  final String sku;
  final String barcode;

  //////////////////////////////////////////////////
  // QUANTITIES
  //////////////////////////////////////////////////

  /// Quantity originally sold
  final int soldQuantity;

  /// Quantity already refunded in previous refunds
  final int alreadyRefundedQuantity;

  /// Quantity selected in the current refund
  final int refundQuantity;

  //////////////////////////////////////////////////
  // PRICING
  //////////////////////////////////////////////////

  final double unitPrice;
  final double unitCost;

  //////////////////////////////////////////////////
  // INVENTORY
  //////////////////////////////////////////////////

  final bool restoreInventory;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const RefundItemModel({
    required this.productId,
    required this.productName,
    this.sku = '',
    this.barcode = '',
    required this.soldQuantity,
    this.alreadyRefundedQuantity = 0,
    this.refundQuantity = 0,
    required this.unitPrice,
    required this.unitCost,
    this.restoreInventory = true,
  });

  //////////////////////////////////////////////////
  // ORIGINAL SALE
  //////////////////////////////////////////////////

  double get subtotal =>
      soldQuantity * unitPrice;

  double get cost =>
      soldQuantity * unitCost;

  double get profit =>
      subtotal - cost;

  //////////////////////////////////////////////////
  // REMAINING
  //////////////////////////////////////////////////

  int get remainingQuantity =>
      soldQuantity - alreadyRefundedQuantity;

  double get remainingValue =>
      remainingQuantity * unitPrice;

  double get remainingCost =>
      remainingQuantity * unitCost;

  double get remainingProfit =>
      remainingValue - remainingCost;

  //////////////////////////////////////////////////
  // CURRENT REFUND
  //////////////////////////////////////////////////

  bool get selectedForRefund =>
      refundQuantity > 0;

  bool get isSelected => selectedForRefund; 

  double get refundValue =>
      refundQuantity * unitPrice;

  double get refundCost =>
      refundQuantity * unitCost;

  double get refundProfit =>
      refundValue - refundCost;

  //////////////////////////////////////////////////
  // VALIDATION
  //////////////////////////////////////////////////

  bool get canRefund =>
      remainingQuantity > 0;

  bool get isValidRefund =>
      refundQuantity >= 0 &&
      refundQuantity <= remainingQuantity;

  bool get fullyRefunded =>
      alreadyRefundedQuantity + refundQuantity ==
      soldQuantity;

  bool get partiallyRefunded =>
      alreadyRefundedQuantity > 0 &&
      alreadyRefundedQuantity < soldQuantity;

  double get refundPercentage {
    if (soldQuantity == 0) return 0;

    return (alreadyRefundedQuantity + refundQuantity) /
        soldQuantity;
  }

  //////////////////////////////////////////////////
  // COPY
  //////////////////////////////////////////////////

  RefundItemModel copyWith({
    String? productId,
    String? productName,
    String? sku,
    String? barcode,
    int? soldQuantity,
    int? alreadyRefundedQuantity,
    int? refundQuantity,
    double? unitPrice,
    double? unitCost,
    bool? restoreInventory,
  }) {
    return RefundItemModel(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      soldQuantity: soldQuantity ?? this.soldQuantity,
      alreadyRefundedQuantity:
          alreadyRefundedQuantity ??
              this.alreadyRefundedQuantity,
      refundQuantity:
          refundQuantity ?? this.refundQuantity,
      unitPrice: unitPrice ?? this.unitPrice,
      unitCost: unitCost ?? this.unitCost,
      restoreInventory:
          restoreInventory ??
              this.restoreInventory,
    );
  }

  //////////////////////////////////////////////////
  // MAP
  //////////////////////////////////////////////////

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'sku': sku,
      'barcode': barcode,
      'soldQuantity': soldQuantity,
      'alreadyRefundedQuantity':
          alreadyRefundedQuantity,
      'refundQuantity': refundQuantity,
      'unitPrice': unitPrice,
      'unitCost': unitCost,
      'restoreInventory':
          restoreInventory,
    };
  }

  //////////////////////////////////////////////////
  // FROM MAP
  //////////////////////////////////////////////////

  factory RefundItemModel.fromMap(
    Map<String, dynamic> map,
  ) {
    return RefundItemModel(
      productId:
          map['productId']?.toString() ?? '',
      productName:
          map['productName']?.toString() ?? '',
      sku:
          map['sku']?.toString() ?? '',
      barcode:
          map['barcode']?.toString() ?? '',
      soldQuantity:
          (map['soldQuantity'] as num? ?? 0)
              .toInt(),
      alreadyRefundedQuantity:
          (map['alreadyRefundedQuantity']
                      as num? ??
                  0)
              .toInt(),
      refundQuantity:
          (map['refundQuantity'] as num? ?? 0)
              .toInt(),
      unitPrice:
          (map['unitPrice'] as num? ?? 0)
              .toDouble(),
      unitCost:
          (map['unitCost'] as num? ?? 0)
              .toDouble(),
      restoreInventory:
          map['restoreInventory'] as bool? ??
              true,
    );
  }

  //////////////////////////////////////////////////
  // FROM SALE ITEM
  //////////////////////////////////////////////////

  factory RefundItemModel.fromSaleItem(
    Map<String, dynamic> item,
  ) {
    return RefundItemModel(
      productId:
          item['productId']?.toString() ?? '',
      productName:
          item['productName']?.toString() ??
              item['name']?.toString() ??
              '',
      sku:
          item['sku']?.toString() ?? '',
      barcode:
          item['barcode']?.toString() ?? '',
      soldQuantity:
          (item['quantity'] as num? ?? 0)
              .toInt(),
      alreadyRefundedQuantity:
          (item['alreadyRefundedQuantity']
                      as num? ??
                  0)
              .toInt(),
      refundQuantity: 0,
      unitPrice:
          (item['price'] as num? ?? 0)
              .toDouble(),
      unitCost:
          (item['costPrice'] as num? ?? 0)
              .toDouble(),
      restoreInventory: true,
    );
  }
}