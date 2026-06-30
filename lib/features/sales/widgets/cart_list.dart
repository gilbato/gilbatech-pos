import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

import '../../settings/services/settings_service.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/cart_item_model.dart';

//////////////////////////////////////////////////
// WIDGETS
//////////////////////////////////////////////////

import 'cart_item_card.dart';
import 'manager_pin_dialog.dart';

class CartList extends StatefulWidget {

  final List<CartItemModel> cart;

  final Function(int)
  onIncrease;

  final Function(int)
  onDecrease;

  final Function(int)
  onDelete;

  const CartList({

    super.key,

    required this.cart,

    required this.onIncrease,

    required this.onDecrease,

    required this.onDelete,

  });

  @override
  State<CartList> createState() =>
      _CartListState();

}

class _CartListState
extends State<CartList>{

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

String currency='';

//////////////////////////////////////////////////
// INIT
//////////////////////////////////////////////////

@override
void initState(){

super.initState();

loadSettings();

}

//////////////////////////////////////////////////
// LOAD SETTINGS
//////////////////////////////////////////////////

Future<void> loadSettings() async{

try{

final data=

await SettingsService
.getCurrencySettings();

if(!mounted){
return;
}

setState((){

currency=

data[
'currencySymbol'
]
??
'TSh';

});

}catch(_){}

}

//////////////////////////////////////////////////
// TOTAL QTY
//////////////////////////////////////////////////

int get totalQuantity{

int total=0;

for(
final item
in widget.cart
){

total+=
item.quantity;

}

return total;

}

//////////////////////////////////////////////////
// TOTAL AMOUNT
//////////////////////////////////////////////////

double get totalAmount{

double total=0;

for(
final item
in widget.cart
){

total+=
item.subtotal;

}

return total;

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
// EMPTY STATE
//////////////////////////////////////////////////

Widget buildEmpty(){

return Center(

child:

Column(

mainAxisAlignment:
MainAxisAlignment.center,

children:[

Icon(

Icons.shopping_cart_outlined,

size:80,

color:
Colors.grey.shade400,

),

const SizedBox(
height:16,
),

const Text(

'Cart is Empty',

style:

TextStyle(

fontSize:22,

fontWeight:
FontWeight.bold,

),

),

const SizedBox(
height:8,
),

Text(

'Scan products to begin',

style:

TextStyle(

color:
Colors.grey.shade600,

),

)

],

),

);

}

//////////////////////////////////////////////////
// HEADER
//////////////////////////////////////////////////

Widget buildHeader(){

return Container(

margin:

const EdgeInsets.only(
bottom:12,
),

padding:

const EdgeInsets.all(
16,
),

decoration:

BoxDecoration(

gradient:

LinearGradient(

colors:[

AppColors.primary,

AppColors.primary
.withValues(
alpha:0.8,
),

],

),

borderRadius:

BorderRadius.circular(
20,
),

),

child:

Row(

children:[

const Icon(

Icons.shopping_cart,

color:
Colors.white,

size:28,

),

const SizedBox(
width:12,
),

Expanded(

child:

Column(

crossAxisAlignment:
CrossAxisAlignment.start,

children:[

const Text(

'Transaction Cart',

style:

TextStyle(

fontSize:18,

fontWeight:
FontWeight.bold,

color:
Colors.white,

),

),

Text(

'$totalQuantity items',

style:

TextStyle(

color:

Colors.white
.withValues(
alpha:0.8,
),

),

)

],

),

),

Column(

crossAxisAlignment:
CrossAxisAlignment.end,

children:[

Text(

money(
totalAmount,
),

style:

const TextStyle(

fontSize:20,

fontWeight:
FontWeight.bold,

color:
Colors.white,

),

),

const Text(

'TOTAL',

style:

TextStyle(

fontSize:11,

color:
Colors.white70,

),

)

],

)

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

if(
widget.cart.isEmpty
){

return buildEmpty();

}

return Column(

children:[

buildHeader(),

Expanded(

child:

ListView.separated(

padding:

const EdgeInsets.only(

top:4,
bottom:120,

),

physics:

const BouncingScrollPhysics(),

itemCount:
widget.cart.length,

separatorBuilder:

(
_,
__,
)=>

const SizedBox(
height:10,
),

itemBuilder:

(
context,
index,
){

final item=
widget.cart[index];

return CartItemCard(

key:

ValueKey(
item.productId,
),

item:
item,

onIncrease:(){

widget
.onIncrease(
index,
);

},

onDecrease:(){

widget
.onDecrease(
index,
);

},

onDelete:() async{

final approved=

await ManagerPinDialog.show(

context,

permission:
'Delete Product',

);

if(
!approved
){
return;
}

widget
.onDelete(
index,
);

},

);

},

),

)

],

);

}

}