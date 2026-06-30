import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// MODEL
//////////////////////////////////////////////////

import '../models/sale_model.dart';

//////////////////////////////////////////////////
// THEME
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

class HoldSalesDialog
extends StatefulWidget {

//////////////////////////////////////////////////
// DATA
//////////////////////////////////////////////////

final List<SaleModel>
heldSales;

final Future<void> Function(
SaleModel sale,
)
onRecall;

const HoldSalesDialog({

super.key,

required this.heldSales,
required this.onRecall,

});

@override
State<HoldSalesDialog>
createState()=>

_HoldSalesDialogState();

}

class _HoldSalesDialogState
extends State<
HoldSalesDialog>{

//////////////////////////////////////////////////
// STATE
//////////////////////////////////////////////////

bool isRecalling=false;

String activeSaleId='';

String search='';

//////////////////////////////////////////////////
// FILTERED
//////////////////////////////////////////////////

List<SaleModel>
get filtered{

if(
search.trim().isEmpty
){

return widget.heldSales;

}

final value=

search
.toLowerCase();

return widget.heldSales.where(

(sale){

return

sale
.holdReference
.toLowerCase()
.contains(
value,
)

||

sale
.cashierName
.toLowerCase()
.contains(
value,
);

}

).toList();

}

//////////////////////////////////////////////////
// MONEY
//////////////////////////////////////////////////

String money(
double value,
){

return NumberFormat(
"#,##0.00",
)
.format(
value,
);

}

//////////////////////////////////////////////////
// RECALL
//////////////////////////////////////////////////

Future<void>
recallSale(
SaleModel sale,
)
async{

if(
isRecalling
){
return;
}

if(
sale.cartItems.isEmpty
){

message(
'Held sale is empty',
);

return;

}

setState((){

isRecalling=true;

activeSaleId=
sale.id;

});

try{

await widget
.onRecall(
sale,
);

if(
mounted
){

Navigator.pop(
context,
);

}

}catch(e){

message(
'Failed: $e',
);

}finally{

if(
mounted
){

setState((){

isRecalling=false;

activeSaleId='';

});

}

}

}

//////////////////////////////////////////////////
// MESSAGE
//////////////////////////////////////////////////

void message(
String value,
){

ScaffoldMessenger
.of(context)

.showSnackBar(

SnackBar(

content:
Text(
value,
),

),

);

}

//////////////////////////////////////////////////
// CARD
//////////////////////////////////////////////////

Widget saleCard(
SaleModel sale,
){

final active=

activeSaleId
==
sale.id;

return Container(

margin:

const EdgeInsets.only(
bottom:12,
),

padding:

const EdgeInsets.all(
14,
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

children:[

//////////////////////////////////////////////////
// HEADER
//////////////////////////////////////////////////

Row(

children:[

Container(

padding:

const EdgeInsets.all(
10,
),

decoration:

BoxDecoration(

color:

Colors.orange
.withValues(
alpha:
0.1,
),

shape:
BoxShape.circle,

),

child:

const Icon(

Icons.pause_circle,

color:
Colors.orange,

),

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

Text(

sale.holdReference,

style:

const TextStyle(

fontSize:15,

fontWeight:
FontWeight.w700,

),

),

Text(

sale.cashierName,

style:

TextStyle(

color:
Colors.grey.shade600,

),

)

],

),

),

Container(

padding:

const EdgeInsets.symmetric(

horizontal:10,
vertical:5,

),

decoration:

BoxDecoration(

color:

Colors.orange
.withValues(
alpha:
0.1,
),

borderRadius:

BorderRadius.circular(
20,
),

),

child:

const Text(

'HELD',

style:

TextStyle(

fontWeight:
FontWeight.bold,

fontSize:11,

),

),

)

],

),

const SizedBox(
height:16,
),

//////////////////////////////////////////////////
// INFO
//////////////////////////////////////////////////

Row(

children:[

Expanded(

child:

Column(

children:[

const Text(
'Items',
),

Text(

sale.totalItems
.toString(),

style:

const TextStyle(

fontWeight:
FontWeight.bold,

),

)

],

),

),

Expanded(

child:

Column(

children:[

const Text(
'Total',
),

Text(

money(
sale.total,
),

style:

const TextStyle(

fontWeight:
FontWeight.bold,

),

)

],

),

)

],

),

const SizedBox(
height:16,
),

//////////////////////////////////////////////////
// BUTTON
//////////////////////////////////////////////////

SizedBox(

width:
double.infinity,

height:46,

child:

ElevatedButton.icon(

onPressed:

isRecalling
?null
:(){

recallSale(
sale,
);

},

style:

ElevatedButton
.styleFrom(

backgroundColor:
AppColors.primary,

elevation:0,

shape:

RoundedRectangleBorder(

borderRadius:

BorderRadius.circular(
10,
),

),

),

icon:

active

?

const SizedBox(

height:16,
width:16,

child:

CircularProgressIndicator(

strokeWidth:2,
color:
Colors.white,

),

)

:

const Icon(
Icons.restore,
),

label:

Text(

active

?

'Recalling...'

:

'Recall Sale',

),

),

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

return PopScope(

canPop:
!isRecalling,

child:

Dialog(

shape:

RoundedRectangleBorder(

borderRadius:

BorderRadius.circular(
16,
),

),

child:

Container(

padding:

const EdgeInsets.all(
20,
),

constraints:

const BoxConstraints(

maxWidth:550,
maxHeight:650,

),

child:

Column(

children:[

const Text(

'Held Sales',

style:

TextStyle(

fontSize:22,

fontWeight:
FontWeight.bold,

),

),

const SizedBox(
height:12,
),

TextField(

onChanged:(v){

setState((){

search=v;

});

},

decoration:

InputDecoration(

hintText:
'Search held sales',

prefixIcon:

const Icon(
Icons.search,
),

border:

OutlineInputBorder(

borderRadius:

BorderRadius.circular(
12,
),

),

),

),

const SizedBox(
height:16,
),

Expanded(

child:

filtered
.isEmpty

?

Center(

child:

Column(

mainAxisAlignment:
MainAxisAlignment.center,

children:[

Icon(

Icons.pause_circle_outline,

size:60,

color:
Colors.grey.shade400,

),

const SizedBox(
height:12,
),

const Text(
'No held sales',
)

],

),

)

:

ListView.builder(

itemCount:
filtered.length,

itemBuilder:
(
context,
index,
){

return saleCard(

filtered[
index
],

);

},

),

),

const SizedBox(
height:10,
),

SizedBox(

width:
double.infinity,

height:50,

child:

OutlinedButton(

onPressed:

isRecalling
?null
:(){

Navigator.pop(
context,
);

},

child:

const Text(
'Close',
),

),

)

],

),

),

),

);

}

}