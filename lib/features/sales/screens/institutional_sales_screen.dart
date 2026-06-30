import 'package:flutter/material.dart';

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

import '../widgets/barcode_search_widget.dart';
import '../widgets/cart_panel.dart';
import '../widgets/category_filter.dart';
import '../widgets/product_grid.dart';

class InstitutionalSalesScreen
    extends StatefulWidget {

  const InstitutionalSalesScreen({
    super.key,
  });

  @override
  State<InstitutionalSalesScreen>
      createState() =>
          _InstitutionalSalesScreenState();
}

class _InstitutionalSalesScreenState
    extends State<
        InstitutionalSalesScreen> {

//////////////////////////////////////////////////
// STATE
//////////////////////////////////////////////////

String selectedCategory='All';

String currency='';

String shopName=
'Gilbatech POS';

Color primaryColor=
const Color(
0xff0F4C81,
);

final List<CartItemModel>
cart=[];

final TextEditingController
institutionController=
TextEditingController();

//////////////////////////////////////////////////
// INIT
//////////////////////////////////////////////////

@override
void initState(){

super.initState();

loadSettings();

}

//////////////////////////////////////////////////
// DISPOSE
//////////////////////////////////////////////////

@override
void dispose(){

institutionController.dispose();

super.dispose();

}

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

Future<void>
loadSettings()
async{

try{

final business=
await SettingsService
.getBusinessSettings();

final currencyData=
await SettingsService
.getCurrencySettings();

if(!mounted){
return;
}

setState((){

shopName=
business['shopName']
??
'Gilbatech POS';

currency=
currencyData[
'currencySymbol'
]
??
'TSh';

});

}catch(e){

debugPrint(
e.toString(),
);

}

}

//////////////////////////////////////////////////
// TOTALS
//////////////////////////////////////////////////

double get total{

return cart.fold(

0,

(sum,item)=>

sum+
item.subtotal,

);

}

int get totalItems{

return cart.fold(

0,

(sum,item)=>

sum+
item.quantity,

);

}

//////////////////////////////////////////////////
// CART ACTIONS
//////////////////////////////////////////////////

void increaseQty(
CartItemModel item,
){

setState(() {

final index=
cart.indexOf(
item,
);

if(index>=0){

cart[index]=
item.copyWith(

quantity:
item.quantity+1,

);

}

});

}

//////////////////////////////////////////////////

void decreaseQty(
CartItemModel item,
){

setState(() {

final index=
cart.indexOf(
item,
);

if(index<0){
return;
}

if(
item.quantity>1
){

cart[index]=
item.copyWith(

quantity:
item.quantity-1,

);

}else{

cart.removeAt(
index,
);

}

});

}

//////////////////////////////////////////////////

void removeItem(
CartItemModel item,
){

setState(() {

cart.remove(
item,
);

});

}

//////////////////////////////////////////////////

void holdSale(){

ScaffoldMessenger
.of(context)
.showSnackBar(

const SnackBar(

content:
Text(
'Sale Held',
),

),

);

}

//////////////////////////////////////////////////

void recallSale(){

ScaffoldMessenger
.of(context)
.showSnackBar(

const SnackBar(

content:
Text(
'Recall feature coming soon',
),

),

);

}

//////////////////////////////////////////////////

void checkout(){

debugPrint(
'CHECKOUT',
);

}

//////////////////////////////////////////////////
// BUILD
//////////////////////////////////////////////////

@override
Widget build(
BuildContext context,
){

return Scaffold(

backgroundColor:
const Color(
0xffF8F9FB,
),

//////////////////////////////////////////////////
// APPBAR
//////////////////////////////////////////////////

appBar: AppBar(

backgroundColor:
primaryColor,

elevation:0,

titleSpacing:0,

title:

Column(

crossAxisAlignment:
CrossAxisAlignment.start,

children:[

Text(

shopName,

style:

const TextStyle(

fontSize:18,
fontWeight:
FontWeight.w600,

),

),

Text(

"$totalItems Items",

style:

TextStyle(

fontSize:12,

color:
Colors.white
.withValues(
alpha:
0.8,
),

),

),

],

),

actions:[

Padding(

padding:
const EdgeInsets.only(
right:12,
),

child:

Container(

padding:

const EdgeInsets.symmetric(

horizontal:16,
vertical:10,

),

decoration:

BoxDecoration(

color:
Colors.white,

borderRadius:

BorderRadius.circular(
12,
),

),

child:

Text(

"$currency ${total.toStringAsFixed(0)}",

style:

const TextStyle(

fontWeight:
FontWeight.bold,

fontSize:18,

color:
Colors.black,

),

),

),

)

],

),

//////////////////////////////////////////////////
// BODY
//////////////////////////////////////////////////

body:

Padding(

padding:
const EdgeInsets.all(
16,
),

child:

Row(

children:[

//////////////////////////////////////////////////
// LEFT
//////////////////////////////////////////////////

Expanded(

flex:6,

child:

Column(

children:[

//////////////////////////////////////////////////
// INSTITUTION
//////////////////////////////////////////////////

Card(

elevation:0,

shape:

RoundedRectangleBorder(

borderRadius:

BorderRadius.circular(
12,
),

side:

BorderSide(

color:
Colors.grey
.shade200,

),

),

child:

Padding(

padding:

const EdgeInsets.symmetric(
horizontal:12,
),

child:

TextField(

controller:
institutionController,

decoration:

const InputDecoration(

hintText:
'Institution',

prefixIcon:

Icon(
Icons.business_outlined,
),

border:
InputBorder.none,

),

),

),

),

const SizedBox(
height:12,
),

//////////////////////////////////////////////////
// BARCODE
//////////////////////////////////////////////////

const BarcodeSearchWidget(),

const SizedBox(
height:12,
),

//////////////////////////////////////////////////
// CATEGORY
//////////////////////////////////////////////////

CategoryFilter(

selected:
selectedCategory,

onChanged:
(value){

setState(() {

selectedCategory=
value;

});

},

),

const SizedBox(
height:12,
),

//////////////////////////////////////////////////
// PRODUCTS
//////////////////////////////////////////////////

Expanded(

child:

ProductGrid(

category:
selectedCategory,

),

)

],

),

),

const SizedBox(
width:16,
),

//////////////////////////////////////////////////
// RIGHT CART
//////////////////////////////////////////////////

Expanded(

flex:4,

child:

CartPanel(

cart:
cart,

currency:
currency,

onHold:
holdSale,

onRecall:
recallSale,

onCheckout:
checkout,

onIncrease:
increaseQty,

onDecrease:
decreaseQty,

onRemove:
removeItem,

),

),

],

),

),

);

}

}