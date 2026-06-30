import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/cart_item_model.dart';
import 'cart_item_card.dart';

class CartPanel extends StatelessWidget {

  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  final List<CartItemModel> cart;
  final String currency;

  //////////////////////////////////////////////////
  // ACTIONS
  //////////////////////////////////////////////////

  final VoidCallback? onHold;
  final VoidCallback? onRecall;
  final VoidCallback? onCheckout;

  final Function(CartItemModel item)
      onIncrease;

  final Function(CartItemModel item)
      onDecrease;

  final Function(CartItemModel item)
      onRemove;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const CartPanel({

    super.key,

    required this.cart,

    required this.currency,

    this.onHold,
    this.onRecall,
    this.onCheckout,

    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,

  });

  //////////////////////////////////////////////////
  // SUBTOTAL
  //////////////////////////////////////////////////

  double get subtotal {

    return cart.fold<double>(

      0,

      (
      total,
      item,
      ){

        return total +
            item.subtotal;

      },

    );

  }

  //////////////////////////////////////////////////
  // MONEY
  //////////////////////////////////////////////////

  String money(
      double value,
      ){

    return
        '$currency ${value.toStringAsFixed(0)}';

  }

  //////////////////////////////////////////////////
  // SUMMARY ROW
  //////////////////////////////////////////////////

  Widget summaryRow({

    required String title,

    required String value,

    bool bold=false,

  }){

    return Padding(

      padding:

      const EdgeInsets.symmetric(
        vertical:8,
      ),

      child:

      Row(

        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,

        children:[

          Text(

            title,

            style:

            TextStyle(

              fontSize:
              bold ? 18 : 14,

              fontWeight:

              bold
                  ? FontWeight.bold
                  : FontWeight.w500,

            ),

          ),

          Text(

            value,

            style:

            TextStyle(

              fontSize:
              bold ?18 :14,

              fontWeight:

              bold
                  ? FontWeight.bold
                  : FontWeight.w600,

              color:

              bold
                  ? AppColors.primary
                  : Colors.black,

            ),

          ),

        ],

      ),

    );

  }

  //////////////////////////////////////////////////
  // EMPTY
  //////////////////////////////////////////////////

  Widget emptyState(){

    return Center(

      child:

      Column(

        mainAxisAlignment:
        MainAxisAlignment.center,

        children:[

          Icon(

            Icons.shopping_cart_outlined,

            size:60,

            color:
            Colors.grey.shade400,

          ),

          const SizedBox(
            height:12,
          ),

          Text(

            'No products added',

            style:

            TextStyle(

              fontSize:16,

              fontWeight:
              FontWeight.w600,

              color:
              Colors.grey.shade700,

            ),

          ),

        ],

      ),

    );

  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
      BuildContext context
      ){

    return Container(

      padding:
      const EdgeInsets.all(
        16,
      ),

      decoration:

      BoxDecoration(

        color:
        Colors.white,

        borderRadius:
        BorderRadius.circular(
          16,
        ),

        border:

        Border.all(

          color:
          Colors.grey.shade200,

        ),

      ),

      child:

      Column(

        crossAxisAlignment:
        CrossAxisAlignment.start,

        children:[

          //////////////////////////////////////////
          // HEADER
          //////////////////////////////////////////

          Row(

            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,

            children:[

              const Text(

                'Current Cart',

                style:

                TextStyle(

                  fontSize:18,

                  fontWeight:
                  FontWeight.bold,

                ),

              ),

              CircleAvatar(

                radius:18,

                backgroundColor:

                AppColors.primary
                    .withValues(
                  alpha:0.08,
                ),

                child:

                Text(
                  '${cart.length}',
                ),

              ),

            ],

          ),

          const SizedBox(
            height:16,
          ),

          //////////////////////////////////////////
          // CONTENT
          //////////////////////////////////////////

          Expanded(

            child:

            cart.isEmpty

                ? emptyState()

                : ListView(

              children:[

                ...cart.map(

                      (item){

                    return Padding(

                      padding:

                      const EdgeInsets.only(
                        bottom:10,
                      ),

                      child:

                      CartItemCard(

                        item:item,

                        onIncrease:(){
                          onIncrease(item);
                        },

                        onDecrease:(){
                          onDecrease(item);
                        },

                        onDelete:(){
                          onRemove(item);
                        },

                      ),

                    );

                  },

                ),

                const Divider(),

                summaryRow(

                  title:'Items',

                  value:
                  '${cart.length}',

                ),

                summaryRow(

                  title:'Subtotal',

                  value:
                  money(
                    subtotal,
                  ),

                ),

                const Divider(),

                summaryRow(

                  title:'TOTAL',

                  value:
                  money(
                    subtotal,
                  ),

                  bold:true,

                ),

                const SizedBox(
                  height:100,
                ),

              ],

            ),

          ),

        ],

      ),

    );

  }

}