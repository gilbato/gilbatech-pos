import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/sale_model.dart';
import '../../receipts/screens/receipt_dialog.dart';
import '../../receipts/services/receipt_builder_service.dart';

class SaleDetailsScreen
extends StatelessWidget {

//////////////////////////////////////////////////
// DATA
//////////////////////////////////////////////////

final SaleModel sale;

final String currentUserId;
final String currentUserName;
final String currentUserRole;

//////////////////////////////////////////////////
// CONSTRUCTOR
//////////////////////////////////////////////////

const SaleDetailsScreen({

  super.key,

  required this.sale,

  required this.currentUserId,

  required this.currentUserName,

  required this.currentUserRole,

});

//////////////////////////////////////////////////
// MONEY
//////////////////////////////////////////////////

String money(
dynamic value,
){

final amount =

(value ?? 0)
.toDouble();

return
'TSh ${NumberFormat("#,##0.00").format(amount)}';

}

//////////////////////////////////////////////////
// BUILD
//////////////////////////////////////////////////

@override
Widget build(
BuildContext context,
){

return Scaffold(

appBar:

AppBar(

title:
const Text(
'Sale Details',
),

actions:[

//////////////////////////////////////////////////
// RECEIPT
//////////////////////////////////////////////////

IconButton(

  icon:
  const Icon(
    Icons.receipt_long,
  ),

  onPressed:() {

//////////////////////////////////////////////////
// BUILD RECEIPT
//////////////////////////////////////////////////

    final receipt =

    ReceiptBuilderService.build(
      sale,
    );

//////////////////////////////////////////////////
// SHOW RECEIPT
//////////////////////////////////////////////////

    showDialog(

      context: context,

      builder: (_) {

        return ReceiptDialog(

          receipt:
          receipt,

        );

      },

    );

  },

),

],

),

body:

SingleChildScrollView(

padding:
const EdgeInsets.all(
16,
),

child:

Column(

crossAxisAlignment:
CrossAxisAlignment.start,

children:[

//////////////////////////////////////////////////
// HEADER CARD
//////////////////////////////////////////////////

Card(

child:

Padding(

padding:
const EdgeInsets.all(
16,
),

child:

Column(

crossAxisAlignment:
CrossAxisAlignment.start,

children:[

Text(

'Receipt #${sale.receiptNumber}',

style:
const TextStyle(

fontSize:22,
fontWeight:
FontWeight.bold,

),

),

const SizedBox(
height:10,
),

Text(
'Cashier: ${sale.cashierName}',
),

Text(
'Customer: ${sale.customerName}',
),

Text(
'Payment: ${sale.paymentMethod}',
),

],

),

),

),

const SizedBox(
height:20,
),

//////////////////////////////////////////////////
// AMOUNTS
//////////////////////////////////////////////////

Card(

child:

Padding(

padding:
const EdgeInsets.all(
16,
),

child:

Column(

children:[

buildRow(
'Total',
money(
sale.total,
),
),

buildRow(
'Balance',
money(
sale.balance,
),
),

],

),

),

),

const SizedBox(
height:20,
),

//////////////////////////////////////////////////
// USER INFO
//////////////////////////////////////////////////

Card(

child:

Padding(

padding:
const EdgeInsets.all(
16,
),

child:

Column(

crossAxisAlignment:
CrossAxisAlignment.start,

children:[

const Text(

'Session Information',

style:
TextStyle(

fontWeight:
FontWeight.bold,

),

),

const SizedBox(
height:10,
),

Text(
'Opened by: $currentUserName',
),

Text(
'Role: $currentUserRole',
),

Text(
'User ID: $currentUserId',
),

],

),

),

),

],

),

),

);

}

//////////////////////////////////////////////////
// HELPER
//////////////////////////////////////////////////

Widget buildRow(

String title,
String value,

){

return Padding(

padding:
const EdgeInsets.symmetric(
vertical:6,
),

child:

Row(

mainAxisAlignment:
MainAxisAlignment.spaceBetween,

children:[

Text(title),

Text(

value,

style:
const TextStyle(

fontWeight:
FontWeight.bold,

),

),

],

),

);

}

}