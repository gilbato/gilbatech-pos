import '../../products/models/product_model.dart';

class CartItemModel {
  //////////////////////////////////////////////////
  // PRODUCT ID
  //////////////////////////////////////////////////

  final String productId;

  //////////////////////////////////////////////////
  // PRODUCT
  //////////////////////////////////////////////////

  final ProductModel product;

  //////////////////////////////////////////////////
  // QUANTITY
  //////////////////////////////////////////////////

  int quantity;

  //////////////////////////////////////////////////
  // DISCOUNT
  //////////////////////////////////////////////////

  double discount;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  CartItemModel({
    required this.productId,
    required this.product,
    this.quantity = 1,
    this.discount = 0,
  });

  //////////////////////////////////////////////////
  // SUBTOTAL
  //////////////////////////////////////////////////

  double get subtotal {
    final total =
        product.sellingPrice *
            quantity;

    return total - discount;
  }

  //////////////////////////////////////////////////
  // PROFIT
  //////////////////////////////////////////////////

  double get profit {
    final itemProfit =
        product.sellingPrice -
            product.costPrice;

    return itemProfit *
        quantity;
  }

  //////////////////////////////////////////////////
  // VALID
  //////////////////////////////////////////////////

  bool get isValid {
    //////////////////////////////////////////////////
    // PRODUCT ID
    //////////////////////////////////////////////////

    if (productId
        .trim()
        .isEmpty) {
      return false;
    }

    //////////////////////////////////////////////////
    // CORRUPTED PRODUCT
    //////////////////////////////////////////////////

    if (productId.startsWith(
      'CORRUPTED_PRODUCT_',
    )) {
      return false;
    }

    //////////////////////////////////////////////////
    // PRODUCT
    //////////////////////////////////////////////////

    if (!product.isValid) {
      return false;
    }

    //////////////////////////////////////////////////
    // QUANTITY
    //////////////////////////////////////////////////

    if (quantity <= 0) {
      return false;
    }

    return true;
  }

  //////////////////////////////////////////////////
  // COPY WITH
  //////////////////////////////////////////////////

  CartItemModel copyWith({
    String? productId,
    ProductModel? product,
    int? quantity,
    double? discount,
  }) {
    return CartItemModel(
      productId:
          productId ??
              this.productId,
      product:
          product ??
              this.product,
      quantity:
          quantity ??
              this.quantity,
      discount:
          discount ??
              this.discount,
    );
  }

  //////////////////////////////////////////////////
  // TO MAP
  //////////////////////////////////////////////////

  Map<String, dynamic>
      toMap() {
    return {
      //////////////////////////////////////////////////
      // PRODUCT ID
      //////////////////////////////////////////////////

      'productId':
          productId,

      //////////////////////////////////////////////////
      // PRODUCT
      //////////////////////////////////////////////////

      'product':
          product.toMap(),

      //////////////////////////////////////////////////
      // QUANTITY
      //////////////////////////////////////////////////

      'quantity':
          quantity <= 0
              ? 1
              : quantity,

      //////////////////////////////////////////////////
      // DISCOUNT
      //////////////////////////////////////////////////

      'discount':
          discount < 0
              ? 0.0
              : discount,
    };
  }

  //////////////////////////////////////////////////
  // FROM MAP
  //////////////////////////////////////////////////

  factory CartItemModel.fromMap(
    Map<String, dynamic> map,
  ) {
    //////////////////////////////////////////////////
    // PRODUCT MAP
    //////////////////////////////////////////////////

    final productMap =
        map['product'];

    //////////////////////////////////////////////////
    // RAW PRODUCT ID
    //////////////////////////////////////////////////

    String productId =
        map['productId']
                ?.toString()
                .trim() ??
            '';

    //////////////////////////////////////////////////
    // FALLBACK TO PRODUCT MAP
    //////////////////////////////////////////////////

    if (productId.isEmpty &&
        productMap is Map) {
      productId =
          productMap['id']
                  ?.toString()
                  .trim() ??
              '';
    }

    //////////////////////////////////////////////////
    // INVALID PRODUCT ID
    //////////////////////////////////////////////////

    if (productId.isEmpty) {
      throw Exception(
        'CartItemModel corruption detected: empty productId.',
      );
    }

    //////////////////////////////////////////////////
    // PRODUCT
    //////////////////////////////////////////////////

    ProductModel product;

    try {
      if (productMap is Map) {
        product =
            ProductModel.fromMap(
          Map<String,
              dynamic>.from(
            productMap,
          ),
        );
      } else {
        product =
            ProductModel.empty()
                .copyWith(
          id: productId,
          recoveryRequired:
              true,
          inventoryCorrupted:
              true,
        );
      }
    } catch (_) {
      product =
          ProductModel.empty()
              .copyWith(
        id: productId,
        recoveryRequired:
            true,
        inventoryCorrupted:
            true,
      );
    }

    //////////////////////////////////////////////////
    // QUANTITY
    //////////////////////////////////////////////////

    int quantity = 1;

    try {
      quantity =
          (map['quantity'] ?? 1)
              as int;

      if (quantity <= 0) {
        quantity = 1;
      }
    } catch (_) {
      quantity = 1;
    }

    //////////////////////////////////////////////////
    // DISCOUNT
    //////////////////////////////////////////////////

    double discount = 0;

    try {
      discount =
          (map['discount'] ?? 0)
              .toDouble();

      if (discount < 0) {
        discount = 0;
      }
    } catch (_) {
      discount = 0;
    }

    //////////////////////////////////////////////////
    // RETURN
    //////////////////////////////////////////////////

    return CartItemModel(
      productId: productId,
      product: product,
      quantity: quantity,
      discount: discount,
    );
  }

  //////////////////////////////////////////////////
  // TO STRING
  //////////////////////////////////////////////////

  @override
  String toString() {
    return '''
CartItemModel(
  productId: $productId,
  product: ${product.name},
  quantity: $quantity,
  discount: $discount
)
''';
  }
}