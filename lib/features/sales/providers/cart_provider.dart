import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/cart_item_model.dart';
import '../../products/models/product_model.dart';

class CartProvider
    extends ChangeNotifier {

//////////////////////////////////////////////////
// CART
//////////////////////////////////////////////////

  final List<CartItemModel>
      _cart = [];

//////////////////////////////////////////////////
// GETTERS
//////////////////////////////////////////////////

  List<CartItemModel>
      get cart =>

      List.unmodifiable(
        _cart,
      );

  bool get isEmpty =>
      _cart.isEmpty;

  bool get isNotEmpty =>
      _cart.isNotEmpty;

//////////////////////////////////////////////////
// TOTALS
//////////////////////////////////////////////////

  double get total {

    return _cart.fold(

      0.0,

      (
        sum,
        item,
      ) {

        return sum +
            item.subtotal;

      },

    );

  }

  int get totalItems {

    return _cart.fold(

      0,

      (
        sum,
        item,
      ) {

        return sum +
            item.quantity;

      },

    );

  }

//////////////////////////////////////////////////
// REFRESH
//////////////////////////////////////////////////

  void refresh() {

    notifyListeners();

  }

//////////////////////////////////////////////////
// GET ITEM
//////////////////////////////////////////////////

  CartItemModel?
      getItem(
    String productId,
  ) {

    try {

      return _cart.firstWhere(

        (item) =>

            item.productId ==
            productId,

      );

    } catch (_) {

      return null;

    }

  }

//////////////////////////////////////////////////
// CHECK PRODUCT
//////////////////////////////////////////////////

  bool containsProduct(
    String productId,
  ) {

    return _cart.any(

      (item) =>

          item.productId ==
          productId,

    );

  }

//////////////////////////////////////////////////
// ADD PRODUCT
//////////////////////////////////////////////////

  void addProduct(
    ProductModel product,
  ) {

    if (!product.canSell) {
      return;
    }

    final index =

        _cart.indexWhere(

      (item) =>

          item.productId ==
          product.id,

    );

//////////////////////////////////////////////////
// EXISTS
//////////////////////////////////////////////////

    if (index >= 0) {

      final item =
          _cart[index];

      if (item.quantity >=
          product.stock) {
        return;
      }

      _cart[index] =

          item.copyWith(

        quantity:

            item.quantity +
                1,

      );

    }

//////////////////////////////////////////////////
// NEW ITEM
//////////////////////////////////////////////////

    else {

      _cart.add(

        CartItemModel(

          productId:
              product.id,

          product:
              product,

          quantity: 1,

        ),

      );

    }

    notifyListeners();

  }

//////////////////////////////////////////////////
// ADD EXISTING
//////////////////////////////////////////////////

  void addExistingItem(
    CartItemModel item,
  ) {

    final index =

        _cart.indexWhere(

      (e) =>

          e.productId ==
          item.productId,

    );

    if (index >= 0) {

      final existing =
          _cart[index];

      _cart[index] =

          existing.copyWith(

        quantity:

            existing.quantity +
                item.quantity,

      );

    } else {

      _cart.add(item);

    }

    notifyListeners();

  }

//////////////////////////////////////////////////
// INCREASE
//////////////////////////////////////////////////

  void increaseQuantity(
    String productId,
  ) {

    final item =
        getItem(
      productId,
    );

    if (item == null) {
      return;
    }

    updateQuantity(

      productId:
          productId,

      quantity:

          item.quantity +
              1,

    );

  }

//////////////////////////////////////////////////
// DECREASE
//////////////////////////////////////////////////

  void decreaseQuantity(
    String productId,
  ) {

    final item =
        getItem(
      productId,
    );

    if (item == null) {
      return;
    }

    updateQuantity(

      productId:
          productId,

      quantity:

          item.quantity -
              1,

    );

  }

//////////////////////////////////////////////////
// UPDATE QUANTITY
//////////////////////////////////////////////////

  void updateQuantity({

    required String
        productId,

    required int
        quantity,

  }) {

    final index =

        _cart.indexWhere(

      (item) =>

          item.productId ==
          productId,

    );

    if (index < 0) {
      return;
    }

    if (quantity <= 0) {

      _cart.removeAt(
        index,
      );

      notifyListeners();

      return;

    }

    final item =
        _cart[index];

    if (quantity >
        item.product.stock) {

      quantity =
          item.product.stock;

    }

    _cart[index] =

        item.copyWith(

      quantity:
          quantity,

    );

    notifyListeners();

  }

//////////////////////////////////////////////////
// REMOVE ITEM
//////////////////////////////////////////////////

  void removeItem(
    String productId,
  ) {

    _cart.removeWhere(

      (item) =>

          item.productId ==
          productId,

    );

    notifyListeners();

  }

//////////////////////////////////////////////////
// COMPATIBILITY
//////////////////////////////////////////////////

  void removeById(
    String productId,
  ) {

    removeItem(
      productId,
    );

  }

  void removeProduct(
    CartItemModel item,
  ) {

    removeItem(
      item.productId,
    );

  }

//////////////////////////////////////////////////
// EXPORT
//////////////////////////////////////////////////

  List<Map<String,dynamic>>
      exportCart() {

    return _cart.map(

      (item){

        return {

          'productId':
              item.productId,

          'quantity':
              item.quantity,

          'price':
              item.product
                  .sellingPrice,

          'total':
              item.subtotal,

          'product':
              item.product
                  .toMap(),

        };

      },

    ).toList();

  }

//////////////////////////////////////////////////
// CLEAR
//////////////////////////////////////////////////

  void clear() {

    _cart.clear();

    notifyListeners();

  }

}