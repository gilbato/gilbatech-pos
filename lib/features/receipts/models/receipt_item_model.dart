class ReceiptItemModel {

  //////////////////////////////////////////////////
  // PRODUCT INFO
  //////////////////////////////////////////////////

  final String productName;
  final String? productCode;
  final String? barcode;

  //////////////////////////////////////////////////
  // SALES INFO
  //////////////////////////////////////////////////

  final double quantity;

  //////////////////////////////////////////////////
  // PRICING
  //////////////////////////////////////////////////

  final double price;

  final double costPrice;
  final double sellingPrice;

  //////////////////////////////////////////////////
  // DISCOUNT / TAX
  //////////////////////////////////////////////////

  final double discount;
  final double tax;

  //////////////////////////////////////////////////
  // PROFIT
  //////////////////////////////////////////////////

  final double profit;

  //////////////////////////////////////////////////
  // TOTAL
  //////////////////////////////////////////////////

  final double total;

  const ReceiptItemModel({
    required this.productName,

    this.productCode,
    this.barcode,

    required this.quantity,

    required this.price,

    this.costPrice = 0,
    this.sellingPrice = 0,

    this.discount = 0,
    this.tax = 0,

    this.profit = 0,

    required this.total,
  });

  //////////////////////////////////////////////////
  // SAFE DOUBLE
  //////////////////////////////////////////////////

  static double safeDouble(
    dynamic value,
  ) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value.toString(),
        ) ??
        0;
  }

  //////////////////////////////////////////////////
  // FROM MAP
  //////////////////////////////////////////////////

  factory ReceiptItemModel.fromMap(
    Map<String, dynamic> map,
  ) {
    final qty =
        safeDouble(
      map['quantity'],
    );

    final price =
        safeDouble(
      map['price'],
    );

    final costPrice =
        safeDouble(
      map['costPrice'],
    );

    final sellingPrice =
        safeDouble(
      map['sellingPrice'],
    );

    final discount =
        safeDouble(
      map['discount'],
    );

    final tax =
        safeDouble(
      map['tax'],
    );

    final profit =
        safeDouble(
      map['profit'],
    );

    final calculatedTotal =
        (qty * price) -
        discount +
        tax;

    return ReceiptItemModel(
      productName:
          map['productName']
                  ?.toString()
                  .trim() ??
              'Unknown Product',

      productCode:
          map['productCode']
              ?.toString(),

      barcode:
          map['barcode']
              ?.toString(),

      quantity: qty,

      price: price,

      costPrice: costPrice,

      sellingPrice:
          sellingPrice > 0
              ? sellingPrice
              : price,

      discount: discount,

      tax: tax,

      profit: profit,

      total:
          safeDouble(
                map['total'],
              ) >
              0
          ? safeDouble(
              map['total'],
            )
          : calculatedTotal,
    );
  }

  //////////////////////////////////////////////////
  // TO MAP
  //////////////////////////////////////////////////

  Map<String, dynamic> toMap() {
    return {
      'productName':
          productName,

      'productCode':
          productCode,

      'barcode':
          barcode,

      'quantity':
          quantity,

      'price':
          price,

      'costPrice':
          costPrice,

      'sellingPrice':
          sellingPrice,

      'discount':
          discount,

      'tax':
          tax,

      'profit':
          profit,

      'total':
          total,
    };
  }

  //////////////////////////////////////////////////
  // COPY WITH
  //////////////////////////////////////////////////

  ReceiptItemModel copyWith({
    String? productName,
    String? productCode,
    String? barcode,

    double? quantity,

    double? price,

    double? costPrice,
    double? sellingPrice,

    double? discount,
    double? tax,

    double? profit,

    double? total,
  }) {
    return ReceiptItemModel(
      productName:
          productName ??
              this.productName,

      productCode:
          productCode ??
              this.productCode,

      barcode:
          barcode ??
              this.barcode,

      quantity:
          quantity ??
              this.quantity,

      price:
          price ??
              this.price,

      costPrice:
          costPrice ??
              this.costPrice,

      sellingPrice:
          sellingPrice ??
              this.sellingPrice,

      discount:
          discount ??
              this.discount,

      tax:
          tax ??
              this.tax,

      profit:
          profit ??
              this.profit,

      total:
          total ??
              this.total,
    );
  }

  //////////////////////////////////////////////////
  // COMPUTED
  //////////////////////////////////////////////////

  double get subtotal =>
      quantity * price;

  double get netTotal =>
      subtotal -
      discount +
      tax;

  bool get hasDiscount =>
      discount > 0;

  bool get hasTax =>
      tax > 0;

  //////////////////////////////////////////////////
  // PROFIT HELPERS
  //////////////////////////////////////////////////

  double get profitPerItem {
    if (quantity <= 0) {
      return 0;
    }

    return profit / quantity;
  }

  double get profitMargin {
    if (total <= 0) {
      return 0;
    }

    return (profit / total) *
        100;
  }

  bool get isProfitable =>
      profit > 0;
}