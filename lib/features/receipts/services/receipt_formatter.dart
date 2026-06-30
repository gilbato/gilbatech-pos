import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

import '../../settings/services/settings_service.dart';

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

import '../../sales/models/sale_model.dart';

class ReceiptFormatter {

ReceiptFormatter._();

//////////////////////////////////////////////////
// RECEIPT WIDTH
//////////////////////////////////////////////////

static const int receiptWidth=32;

//////////////////////////////////////////////////
// SAFE TEXT
//////////////////////////////////////////////////

static String safeText(
dynamic value,
){

if(value==null){
return '';
}

return value
.toString()
.trim();

}

//////////////////////////////////////////////////
// SAFE DOUBLE
//////////////////////////////////////////////////

static double safeDouble(
dynamic value,
){

try{

if(value==null){

return 0;

}

if(value is num){

return value.toDouble();

}

return

double.tryParse(

value.toString(),

) ??

0;

}catch(_){

return 0;

}

}

//////////////////////////////////////////////////
// SAFE INT
//////////////////////////////////////////////////

static int safeInt(
dynamic value,
){

try{

if(value==null){

return 0;

}

if(value is int){

return value;

}

return

int.tryParse(

value.toString(),

) ??

0;

}catch(_){

return 0;

}

}

//////////////////////////////////////////////////
// MONEY
//////////////////////////////////////////////////

static String money({

required double amount,

required String currency,

}){

return

'$currency '

'${NumberFormat(
"#,##0.00",
).format(
amount,
)}';

}

//////////////////////////////////////////////////
// DIVIDER
//////////////////////////////////////////////////

static String divider(){

return
'-' * receiptWidth;

}

//////////////////////////////////////////////////
// CENTER
//////////////////////////////////////////////////

static String center(
String text,
){

final value=
safeText(
text,
);

if(
value.isEmpty
){

return '';

}

final padding=

((receiptWidth
-
value.length) ~/2)

.clamp(
0,
receiptWidth,
);

return

(' '*padding)
+
value;

}

//////////////////////////////////////////////////
// TRUNCATE
//////////////////////////////////////////////////

static String truncate(

String text,{

int limit=
receiptWidth,

}){

final value=

safeText(
text,
);

if(

value.length
<=
limit

){

return value;

}

return value.substring(
0,
limit,
);

}

//////////////////////////////////////////////////
// LINE
//////////////////////////////////////////////////

static String line({

required String label,

required String value,

}){

final left=

truncate(
label,
);

final right=

truncate(
value,
);

return
'$left$right';

}

//////////////////////////////////////////////////
// DATE
//////////////////////////////////////////////////

static String date(
DateTime value,
){

try{

return DateFormat(

'dd MMM yyyy HH:mm',

).format(
value,
);

}catch(_){

return '';

}

}

//////////////////////////////////////////////////
// GENERATE
//////////////////////////////////////////////////

static Future<String>
generateFromSale(
SaleModel sale,
) async {

final buffer=
StringBuffer();

try{

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

final business=

await SettingsService
.getBusinessSettings();

final currencyData=

await SettingsService
.getCurrencySettings();

final shopName=

business[
'shopName'
] ??

'Gilbatech POS';

final footer=

business[
'receiptFooter'
] ??

'Thank You';

final taxNumber=

business[
'taxNumber'
] ??

'';

final currency=

currencyData[
'currencySymbol'
] ??

'TSh';

//////////////////////////////////////////////////
// HEADER
//////////////////////////////////////////////////

buffer.writeln(
center(
shopName,
),
);

buffer.writeln(

center(
'Sales Receipt',
),

);

if(
taxNumber
.isNotEmpty
){

buffer.writeln(

center(
'TIN: $taxNumber',
),

);

}

buffer.writeln(
divider(),
);

//////////////////////////////////////////////////
// STATUS
//////////////////////////////////////////////////

if(
sale.isRefunded
){

buffer.writeln(

center(
'REFUNDED',
),

);

}

if(
sale.isVoided
){

buffer.writeln(

center(
'VOIDED',
),

);

}

if(
sale.isHeld
){

buffer.writeln(

center(
'HELD',
),

);

}

//////////////////////////////////////////////////
// INFO
//////////////////////////////////////////////////

buffer.writeln(

line(

label:
'Receipt: ',

value:
sale.receiptNumber,

),

);

buffer.writeln(

line(

label:
'Date: ',

value:

date(
sale.createdAt,
),

),

);

buffer.writeln(

line(

label:
'Cashier: ',

value:
sale.cashierName,

),

);

buffer.writeln(

line(

label:
'Payment: ',

value:
sale.paymentMethod,

),

);

//////////////////////////////////////////////////
// CUSTOMER
//////////////////////////////////////////////////

if(

sale.customerName
.isNotEmpty

){

buffer.writeln(

line(

label:
'Customer: ',

value:
sale.customerName,

),

);

}

if(

sale.customerPhone
.isNotEmpty

){

buffer.writeln(

line(

label:
'Phone: ',

value:
sale.customerPhone,

),

);

}

buffer.writeln(
divider(),
);

//////////////////////////////////////////////////
// ITEMS
//////////////////////////////////////////////////

for(

final item
in sale.cartItems

){

try{

final map=

Map<String,dynamic>
.from(
item,
);

final product=

Map<String,dynamic>
.from(

map[
'product'
] ??

{},

);

final quantity=

safeInt(

map[
'quantity'
],

);

final name=

truncate(

safeText(

product[
'name'
],

),

);

final price=

safeDouble(

product[
'sellingPrice'
],

);

final subtotal=

quantity*
price;

buffer.writeln(
name,
);

buffer.writeln(

'$quantity x '

'${money(

amount:price,

currency:
currency,

)}',

);

buffer.writeln(

'Subtotal: '

'${money(

amount:
subtotal,

currency:
currency,

)}',

);

buffer.writeln('');

}catch(_){}

}

buffer.writeln(
divider(),
);

//////////////////////////////////////////////////
// TOTALS
//////////////////////////////////////////////////

buffer.writeln(

line(

label:
'TOTAL: ',

value:

money(

amount:
sale.total,

currency:
currency,

),

),

);

buffer.writeln(

line(

label:
'PAID: ',

value:

money(

amount:
sale.amountPaid,

currency:
currency,

),

),

);

if(
sale.balance>0
){

buffer.writeln(

line(

label:
'BALANCE: ',

value:

money(

amount:
sale.balance,

currency:
currency,

),

),

);

}

buffer.writeln(
divider(),
);

//////////////////////////////////////////////////
// PAYMENTS
//////////////////////////////////////////////////

if(
sale.cashAmount>0
){

buffer.writeln(

line(

label:
'Cash: ',

value:

money(

amount:
sale.cashAmount,

currency:
currency,

),

),

);

}

if(
sale.mobileAmount>0
){

buffer.writeln(

line(

label:
'Mobile: ',

value:

money(

amount:
sale.mobileAmount,

currency:
currency,

),

),

);

}

if(
sale.bankAmount>0
){

buffer.writeln(

line(

label:
'Bank: ',

value:

money(

amount:
sale.bankAmount,

currency:
currency,

),

),

);

}

if(
sale.creditAmount>0
){

buffer.writeln(

line(

label:
'Credit: ',

value:

money(

amount:
sale.creditAmount,

currency:
currency,

),

),

);

}

buffer.writeln(
divider(),
);

//////////////////////////////////////////////////
// FOOTER
//////////////////////////////////////////////////

buffer.writeln(
center(
footer,
),
);

buffer.writeln(
center(
shopName,
),
);

buffer.writeln('');
buffer.writeln('');
buffer.writeln('');

}catch(e){

buffer.clear();

buffer.writeln(
center(
'Receipt Error',
),
);

buffer.writeln(
divider(),
);

buffer.writeln(
safeText(
e.toString(),
),
);

}

return buffer.toString();

}

}