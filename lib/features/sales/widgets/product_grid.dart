import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

//////////////////////////////////////////////////
// PRODUCTS
//////////////////////////////////////////////////

import '../../products/models/product_model.dart';
import '../../products/services/product_service.dart';

//////////////////////////////////////////////////
// CART
//////////////////////////////////////////////////

import '../providers/cart_provider.dart';

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

import '../../settings/services/settings_service.dart';

//////////////////////////////////////////////////
// THEME
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

class ProductGrid
extends StatefulWidget {

final String category;
final String search;

const ProductGrid({

super.key,

required this.category,
this.search='',

});

@override
State<ProductGrid>
createState()=>

_ProductGridState();

}

class _ProductGridState
extends State<ProductGrid>{

//////////////////////////////////////////////////
// STATE
//////////////////////////////////////////////////

List<ProductModel>
products=[];

bool loading=true;

String currency='';

//////////////////////////////////////////////////
// INIT
//////////////////////////////////////////////////

@override
void initState(){

super.initState();

loadData();

}

//////////////////////////////////////////////////
// UPDATE
//////////////////////////////////////////////////

@override
void didUpdateWidget(
covariant ProductGrid oldWidget,
){

super.didUpdateWidget(
oldWidget,
);

if(

oldWidget.category
!=widget.category

||

oldWidget.search
!=widget.search

){

loadData();

}

}

//////////////////////////////////////////////////
// LOAD
//////////////////////////////////////////////////

Future<void>
loadData()
async{

if(
mounted
){

setState((){

loading=true;

});

}

try{

final settings=

await SettingsService
.getCurrencySettings();

currency=

settings[
'currencySymbol'
]

??

'TSh';

//////////////////////////////////////////////////
// SEARCH + BARCODE
//////////////////////////////////////////////////

final query =

widget.search
.trim()
.toLowerCase();

products =

await ProductService
.searchForSale(
  widget.search,
);

//////////////////////////////////////////////////
// LOCAL FILTER
//////////////////////////////////////////////////

if(
query.isNotEmpty
){

  products =

  products.where(

    (product){

      return

      product.name
      .toLowerCase()
      .contains(query)

      ||

      product.barcode
      .toLowerCase()
      .contains(query)

      ||

      product.category
      .toLowerCase()
      .contains(query);

    },

  ).toList();

}
//////////////////////////////////////////////////
// CATEGORY
//////////////////////////////////////////////////

if(
widget.category
!='All'
){

products=

products.where(

(product)=>

product.category
==
widget.category,

).toList();

}

}catch(_){}

if(
!mounted
){
return;
}

setState((){

loading=false;

});

}

//////////////////////////////////////////////////
// QUANTITY
//////////////////////////////////////////////////

int getQuantity(

CartProvider cart,
String id,

){

try{

return cart.cart
.firstWhere(

(item)=>

item.productId
==
id,

)
.quantity;

}catch(_){

return 0;

}

}

//////////////////////////////////////////////////
// IMAGE
//////////////////////////////////////////////////

Widget productImage(
ProductModel product,
){

try{

if(

product.imagePath
.isNotEmpty

&&

File(
product.imagePath,
)
.existsSync()

){

return ClipRRect(

borderRadius:

BorderRadius.circular(
10,
),

child:

Image.file(

File(
product.imagePath,
),

fit:
BoxFit.cover,

),

);

}

}catch(_){}

return Container(

decoration:

BoxDecoration(

color:
Colors.grey.shade100,

borderRadius:

BorderRadius.circular(
10,
),

),

child:

Center(

child:

Icon(

Icons.inventory_2_outlined,

size:30,

color:
Colors.grey.shade500,

),

),

);

}

//////////////////////////////////////////////////
// STOCK BADGE
//////////////////////////////////////////////////

Widget stockBadge(
ProductModel product,
){

final low=

product.isLowStock;

return Container(

padding:

const EdgeInsets.symmetric(

horizontal:8,
vertical:4,

),

decoration:

BoxDecoration(

color:

low

?

Colors.orange.shade50

:

Colors.green.shade50,

borderRadius:

BorderRadius.circular(
8,
),

),

child:

Text(

'Qty ${product.stock}',

style:

TextStyle(

fontSize:11,

fontWeight:
FontWeight.w600,

color:

low

?

Colors.orange

:

Colors.green,

),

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

final cart=

context.watch<
CartProvider>();

if(
loading
){

return const Center(

child:
CircularProgressIndicator(),

);

}

if(
products.isEmpty
){

return Center(

child:

Column(

mainAxisAlignment:
MainAxisAlignment.center,

children:[

Icon(

Icons.inventory_outlined,

size:70,

color:
Colors.grey.shade400,

),

const SizedBox(
height:12,
),

const Text(

'No Products Found',

style:

TextStyle(

fontWeight:
FontWeight.w600,

fontSize:16,

),

)

],

),

);

}

final width=

MediaQuery.of(
context,
)
.size
.width;

final columns=

width>1500
?6
:width>1200
?5
:width>900
?4
:width>700
?3
:2;

return GridView.builder(

padding:

const EdgeInsets.all(
8,
),

itemCount:
products.length,

gridDelegate:

SliverGridDelegateWithFixedCrossAxisCount(

crossAxisCount:
columns,

crossAxisSpacing:
12,

mainAxisSpacing:
12,

childAspectRatio:
0.82,

),

itemBuilder:
(
context,
index,
){

final product=
products[index];

final quantity=

getQuantity(

cart,
product.id,

);

final outOfStock=

product.stock<=0;

return Container(

padding:

const EdgeInsets.all(
10,
),

decoration:

BoxDecoration(

color:
Colors.white,

borderRadius:

BorderRadius.circular(
12,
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

Expanded(

flex:4,

child:

SizedBox(

width:
double.infinity,

child:

productImage(
product,
),

),

),

const SizedBox(
height:8,
),

stockBadge(
product,
),

const SizedBox(
height:8,
),

Text(

product.name,

maxLines:2,

overflow:
TextOverflow.ellipsis,

style:

const TextStyle(

fontWeight:
FontWeight.w600,

fontSize:14,

),

),

Text(

product.barcode,

style:

TextStyle(

fontSize:11,

color:
Colors.grey.shade500,

),

),

const Spacer(),

Text(

'$currency ${product.sellingPrice.toStringAsFixed(0)}',

style:

const TextStyle(

fontWeight:
FontWeight.bold,

fontSize:16,

color:
AppColors.primary,

),

),

const SizedBox(
height:8,
),

if(
!outOfStock
)

quantity==0

?

SizedBox(

width:
double.infinity,

height:40,

child:

ElevatedButton(

onPressed:(){

cart.addProduct(
product,
);

},

style:

ElevatedButton
.styleFrom(

backgroundColor:
AppColors.primary,

elevation:0,

),

child:

const Text(
'Add',
),

),

)

:

Container(

height:40,

decoration:

BoxDecoration(

border:

Border.all(

color:
Colors.grey.shade300,

),

borderRadius:

BorderRadius.circular(
10,
),

),

child:

Row(

mainAxisAlignment:
MainAxisAlignment.spaceEvenly,

children:[

InkWell(

onTap:(){

if(
quantity>0
){

cart.updateQuantity(

productId:
product.id,

quantity:
quantity-1,

);

}

},

child:

const Icon(
Icons.remove,
),

),

Text(
'$quantity',
),

InkWell(

onTap:(){

cart.addProduct(
product,
);

},

child:

const Icon(
Icons.add,
),

),

],

),

)

else

SizedBox(

width:
double.infinity,

height:40,

child:

ElevatedButton(

onPressed:null,

child:

const Text(
'Out of Stock',
),

),

)

],

),

);

},

);

}

}