import 'dart:io';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../settings/services/settings_service.dart';
import '../models/cart_item_model.dart';
import 'manager_pin_dialog.dart';

class CartItemCard extends StatefulWidget {

  final CartItemModel item;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onDelete;

  const CartItemCard({

    super.key,

    required this.item,
    required this.onIncrease,
    required this.onDecrease,
    required this.onDelete,

  });

  @override
  State<CartItemCard> createState() =>
      _CartItemCardState();

}

class _CartItemCardState
extends State<CartItemCard>{

//////////////////////////////////////////////////
// STATE
//////////////////////////////////////////////////

String currency='';

//////////////////////////////////////////////////
// INIT
//////////////////////////////////////////////////

@override
void initState(){

  super.initState();

  loadCurrency();

}

//////////////////////////////////////////////////
// LOAD SETTINGS
//////////////////////////////////////////////////

Future<void> loadCurrency() async{

  try{

    final settings=

    await SettingsService
    .getCurrencySettings();

    if(!mounted){
      return;
    }

    setState((){

      currency=

      settings[
      'currencySymbol'
      ]??

      'TSh';

    });

  }catch(_){}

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
// DELETE
//////////////////////////////////////////////////

Future<void> deleteItem()
async{

  final approved=

  await ManagerPinDialog.show(

    context,

    permission:
    'Delete Product',

  );

  if(!approved){
    return;
  }

  widget.onDelete();

}

//////////////////////////////////////////////////
// IMAGE
//////////////////////////////////////////////////

Widget productImage(){

  try{

    final path=

    widget.item
    .product
    .imagePath;

    if(

    path.isNotEmpty &&
    File(path).existsSync()

    ){

      return ClipRRect(

        borderRadius:
        BorderRadius.circular(
          12,
        ),

        child:

        Image.file(

          File(path),

          width:70,
          height:70,

          fit:
          BoxFit.cover,

        ),

      );

    }

  }catch(_){}

  return Container(

    width:70,
    height:70,

    decoration:

    BoxDecoration(

      color:
      Colors.grey.shade100,

      borderRadius:
      BorderRadius.circular(
        12,
      ),

    ),

    child:

    Icon(

      Icons.inventory_2_outlined,

      color:
      Colors.grey.shade500,

      size:28,

    ),

  );

}

//////////////////////////////////////////////////
// QUANTITY
//////////////////////////////////////////////////

Widget quantityControl(){

  return Container(

    width:85,
    height:38,

    decoration:

    BoxDecoration(

      border:

      Border.all(

        color:
        Colors.grey.shade300,

      ),

      borderRadius:
      BorderRadius.circular(
        12,
      ),

    ),

    child:

    Row(

      children:[

        Expanded(

          child:

          InkWell(

            onTap:
            widget.onDecrease,

            child:

            const Center(

              child:

              Icon(

                Icons.remove,
                size:18,

              ),

            ),

          ),

        ),

        Container(
          width:1,
          color:
          Colors.grey.shade300,
        ),

        SizedBox(

          width:28,

          child:

          Center(

            child:

            Text(

              widget.item.quantity
                  .toString(),

              style:

              const TextStyle(

                fontWeight:
                FontWeight.bold,

                fontSize:16,

              ),

            ),

          ),

        ),

        Container(
          width:1,
          color:
          Colors.grey.shade300,
        ),

        Expanded(

          child:

          InkWell(

            onTap:
            widget.onIncrease,

            child:

            const Center(

              child:

              Icon(

                Icons.add,

                size:18,

                color:
                Colors.green,

              ),

            ),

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
BuildContext context,
){

return Container(

padding:

const EdgeInsets.symmetric(

horizontal:10,
vertical:14,

),

margin:

const EdgeInsets.only(
bottom:10,
),

decoration:

BoxDecoration(

color:
Colors.white,

borderRadius:
BorderRadius.circular(
18,
),

border:

Border.all(

color:
Colors.grey.shade200,

),

boxShadow:[

BoxShadow(

blurRadius:6,

offset:
const Offset(
0,
2,
),

color:
Colors.black.withValues(
alpha:0.04,
),

)

]

),

child:

Row(

crossAxisAlignment:
CrossAxisAlignment.center,

children:[

productImage(),

const SizedBox(
width:12,
),

//////////////////////////////////////////////////
// DETAILS
//////////////////////////////////////////////////

Expanded(

child:

Column(

mainAxisAlignment:
MainAxisAlignment.center,

crossAxisAlignment:
CrossAxisAlignment.start,

children:[

Text(

widget.item.product.name,

maxLines:2,

overflow:
TextOverflow.ellipsis,

style:

const TextStyle(

fontSize:16,

fontWeight:
FontWeight.bold,

),

),

const SizedBox(
height:6,
),

Text(

money(
widget.item.product
.sellingPrice,
),

style:

TextStyle(

fontSize:14,

color:
Colors.grey.shade600,

),

),

const SizedBox(
height:6,
),

Text(

money(
widget.item.subtotal,
),

maxLines:1,

softWrap:false,

overflow:
TextOverflow.ellipsis,

style:

const TextStyle(

fontSize:18,

fontWeight:
FontWeight.bold,

color:
AppColors.primary,

),

)

],

),

),

const SizedBox(
width:10,
),

//////////////////////////////////////////////////
// ACTIONS
//////////////////////////////////////////////////

Column(

mainAxisAlignment:
MainAxisAlignment.spaceEvenly,

children:[

quantityControl(),

const SizedBox(
height:8,
),

InkWell(

onTap:
deleteItem,

borderRadius:
BorderRadius.circular(
50,
),

child:

const Padding(

padding:
EdgeInsets.all(
4,
),

child:

Icon(

Icons.delete_outline,

color:
Colors.red,

size:24,

),

),

)

],

)

],

),

);

}

}