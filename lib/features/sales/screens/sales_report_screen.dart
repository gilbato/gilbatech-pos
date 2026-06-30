import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import '../services/sales_service.dart';
import '../../settings/services/settings_service.dart';

class SalesReportScreen
extends StatefulWidget{

const SalesReportScreen({
super.key,
});

@override
State<SalesReportScreen>
createState()=>

_SalesReportScreenState();

}

class _SalesReportScreenState
extends State<SalesReportScreen>{

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

String currency='';

String shopName=
'Gilbatech POS';

//////////////////////////////////////////////////
// REPORT DATA
//////////////////////////////////////////////////

double totalSales=0;

double totalCash=0;

double totalMobile=0;

double totalBank=0;

double totalCard=0;

double totalCredit=0;

double totalProfit=0;

int transactionCount=0;

bool loading=true;

//////////////////////////////////////////////////
// INIT
//////////////////////////////////////////////////

@override
void initState(){

super.initState();

initialize();

}

//////////////////////////////////////////////////
// INITIALIZE
//////////////////////////////////////////////////

Future<void>
initialize()
async{

await loadSettings();

await loadReport();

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

business[
'shopName'
]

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
// REPORT
//////////////////////////////////////////////////

Future<void>
loadReport()
async{

try{

final sales=

await SalesService
.getSales();

double salesTotal=0;

double cash=0;

double mobile=0;

double bank=0;

double card=0;

double credit=0;

double profit=0;

int validTransactions=0;

for(
final sale
in sales
){

//////////////////////////////////////////////////
// SKIP INVALID SALES
//////////////////////////////////////////////////

if(
sale.isVoided
||
sale.isHeld
){
continue;
}

//////////////////////////////////////////////////
// HANDLE REFUNDS
//////////////////////////////////////////////////

double netSale=
sale.total;

if(
sale.isRefunded
){

netSale-=

sale.refundedAmount;

}

if(
netSale<0
){

netSale=0;

}

//////////////////////////////////////////////////
// TOTALS
//////////////////////////////////////////////////

salesTotal+=
netSale;

profit+=
sale.profit;

//////////////////////////////////////////////////
// PAYMENT BREAKDOWN
//////////////////////////////////////////////////

cash+=
sale.cashAmount;

mobile+=
sale.mobileAmount;

bank+=
sale.bankAmount;

card+=
sale.cardAmount;

credit+=
sale.creditAmount;

validTransactions++;

}

if(
!mounted
){
return;
}

setState((){

totalSales=
salesTotal;

totalCash=
cash;

totalMobile=
mobile;

totalBank=
bank;

totalCard=
card;

totalCredit=
credit;

totalProfit=
profit;

transactionCount=
validTransactions;

loading=false;

});

}catch(e){

debugPrint(
'REPORT ERROR: $e',
);

if(
!mounted
){
return;
}

setState((){

loading=false;

});

}

}

//////////////////////////////////////////////////
// FORMAT
//////////////////////////////////////////////////

String money(
double value,
){

return

'$currency '

'${NumberFormat(

"#,##0.00",

)

.format(
value,
)}';

}

//////////////////////////////////////////////////
// CARD
//////////////////////////////////////////////////

Widget reportCard({

required String title,

required String value,

required IconData icon,

}){

return Card(

elevation:2,

shape:

RoundedRectangleBorder(

borderRadius:

BorderRadius.circular(
18,
),

),

child:

Padding(

padding:

const EdgeInsets.all(
18,
),

child:

Row(

children:[

CircleAvatar(

radius:28,

child:

Icon(
icon,
),

),

const SizedBox(
width:15,
),

Expanded(

child:

Column(

crossAxisAlignment:
CrossAxisAlignment.start,

children:[

Text(

title,

style:

TextStyle(

fontSize:14,

color:
Colors.grey.shade700,

),

),

const SizedBox(
height:5,
),

Text(

value,

style:

const TextStyle(

fontSize:20,

fontWeight:
FontWeight.bold,

),

),

],

),

),

],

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

return Scaffold(

backgroundColor:
Colors.grey.shade100,

appBar:

AppBar(

title:

Text(
'$shopName Reports',
),

centerTitle:true,

),

body:

loading

?

const Center(

child:

CircularProgressIndicator(),

)

:

RefreshIndicator(

onRefresh:
loadReport,

child:

ListView(

padding:

const EdgeInsets.all(
16,
),

children:[

reportCard(

title:
'Total Sales',

value:
money(
totalSales,
),

icon:
Icons.payments,

),

const SizedBox(
height:12,
),

reportCard(

title:
'Cash',

value:
money(
totalCash,
),

icon:
Icons.money,

),

const SizedBox(
height:12,
),

reportCard(

title:
'Mobile Money',

value:
money(
totalMobile,
),

icon:
Icons.phone_android,

),

const SizedBox(
height:12,
),

reportCard(

title:
'Bank',

value:
money(
totalBank,
),

icon:
Icons.account_balance,

),

const SizedBox(
height:12,
),

reportCard(

title:
'Card',

value:
money(
totalCard,
),

icon:
Icons.credit_card,

),

const SizedBox(
height:12,
),

reportCard(

title:
'Credit',

value:
money(
totalCredit,
),

icon:
Icons.credit_score,

),

const SizedBox(
height:12,
),

reportCard(

title:
'Profit',

value:
money(
totalProfit,
),

icon:
Icons.trending_up,

),

const SizedBox(
height:12,
),

reportCard(

title:
'Transactions',

value:
transactionCount
.toString(),

icon:
Icons.receipt_long,

),

],

),

),

);

}

}