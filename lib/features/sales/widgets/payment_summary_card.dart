import 'package:flutter/material.dart';
import '../../settings/services/settings_service.dart';

class PaymentSummaryCard extends StatefulWidget {

  final double cashAmount;
  final double mobileAmount;
  final double bankAmount;
  final double cardAmount;
  final double creditAmount;
  final double totalPaid;

  const PaymentSummaryCard({

    super.key,

    required this.cashAmount,
    required this.mobileAmount,
    required this.bankAmount,
    required this.cardAmount,
    required this.creditAmount,
    required this.totalPaid,

  });

  @override
  State<PaymentSummaryCard> createState() =>
      _PaymentSummaryCardState();

}

class _PaymentSummaryCardState
extends State<PaymentSummaryCard>{

String currency='';

@override
void initState(){

super.initState();

loadSettings();

}

Future<void> loadSettings() async{

try{

final settings=

await SettingsService
.getCurrencySettings();

if(!mounted){
return;
}

setState((){

currency=

settings['currencySymbol']

??

'TSh';

});

}catch(_){}

}

String money(
double value,
){

return
'$currency ${value.toStringAsFixed(2)}';

}

Widget paymentRow({

required IconData icon,
required String title,
required double amount,

}){

return Padding(

padding:

const EdgeInsets.symmetric(
vertical:8,
),

child:

Row(

children:[

Container(

height:38,
width:38,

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

Icon(
icon,
size:20,
color:
Colors.grey.shade700,
),

),

const SizedBox(
width:12,
),

Expanded(

child:

Text(

title,

style:

const TextStyle(

fontSize:14,
fontWeight:
FontWeight.w500,

),

),

),

Text(

money(amount),

style:

const TextStyle(

fontSize:14,
fontWeight:
FontWeight.bold,

),

),

],

),

);

}

@override
Widget build(
BuildContext context,
){

final primary=
Theme.of(context)
.primaryColor;

return Container(

margin:
const EdgeInsets.all(12),

padding:
const EdgeInsets.all(18),

decoration:

BoxDecoration(

color:
Colors.white,

borderRadius:
BorderRadius.circular(16),

border:

Border.all(
color:
Colors.grey.shade300,
),

boxShadow:[

BoxShadow(

blurRadius:8,

offset:
const Offset(0,2),

color:

Colors.black
.withValues(
alpha:0.04,
),

),

],

),

child:

Column(

crossAxisAlignment:
CrossAxisAlignment.start,

children:[

const Row(

children:[

Icon(
Icons.analytics_outlined,
size:22,
),

SizedBox(
width:8,
),

Text(

'Payment Summary',

style:

TextStyle(

fontSize:18,
fontWeight:
FontWeight.bold,

),

),

],

),

const SizedBox(
height:15,
),

Divider(
color:
Colors.grey.shade300,
),

paymentRow(
icon:Icons.payments,
title:'Cash',
amount:widget.cashAmount,
),

paymentRow(
icon:Icons.phone_android,
title:'Mobile',
amount:widget.mobileAmount,
),

paymentRow(
icon:Icons.account_balance,
title:'Bank',
amount:widget.bankAmount,
),

paymentRow(
icon:Icons.credit_card,
title:'Card',
amount:widget.cardAmount,
),

paymentRow(
icon:Icons.receipt_long,
title:'Credit',
amount:widget.creditAmount,
),

const SizedBox(
height:10,
),

Divider(
color:
Colors.grey.shade300,
),

Container(

padding:
const EdgeInsets.all(14),

decoration:

BoxDecoration(

color:

primary
.withValues(
alpha:0.08,
),

borderRadius:
BorderRadius.circular(12),

),

child:

Row(

children:[

const Icon(
Icons.account_balance_wallet,
),

const SizedBox(
width:10,
),

const Expanded(

child:

Text(

'Total Paid',

style:

TextStyle(

fontWeight:
FontWeight.bold,

fontSize:15,

),

),

),

Text(

money(
widget.totalPaid,
),

style:

TextStyle(

fontSize:16,
fontWeight:
FontWeight.bold,
color:
primary,

),

),

],

),

),

],

),

);

}

}