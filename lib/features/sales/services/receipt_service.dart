import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

import '../../settings/services/settings_service.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/cart_item_model.dart';

class ReceiptService {

ReceiptService._();

//////////////////////////////////////////////////
// MONEY
//////////////////////////////////////////////////

static String money({
required double value,
required String currency,
}){

return

'$currency '

'${NumberFormat(
"#,##0.00",
).format(value)}';

}

//////////////////////////////////////////////////
// LINE
//////////////////////////////////////////////////

static String line([

int length=32,

]){

return List.generate(
length,
(_)=>'=',
).join();

}

//////////////////////////////////////////////////
// RECEIPT
//////////////////////////////////////////////////

static Future<String>
generateReceipt({

required String cashierName,
required String receiptNumber,
required String customerName,
required String paymentMethod,
required double total,
required double paid,
required double balance,
required List<CartItemModel> cart,

double cashAmount=0,
double mobileAmount=0,
double bankAmount=0,
double cardAmount=0,

double discount=0,
double tax=0,

DateTime? dueDate,

}) async {

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

final business=

await SettingsService
.getBusinessSettings();

final currencySettings=

await SettingsService
.getCurrencySettings();

final receiptSettings=

await SettingsService
.getReceiptSettings();

final shopName=

business[
'shopName'
]
??
'Shop';

final address=

business[
'address'
]
??
'';

final phone=

business[
'phone'
]
??
'';

final footer=

receiptSettings[
'receiptFooter'
]
??
'Thank you';

final currency=

currencySettings[
'currencySymbol'
]
??
'TSh';

//////////////////////////////////////////////////
// CALCULATIONS
//////////////////////////////////////////////////

final buffer=
StringBuffer();

final subtotal=

cart.fold(

0.0,

(sum,item){

return
sum+
item.subtotal;

},

);

final totalItems=

cart.fold(

0,

(sum,item){

return
sum+
item.quantity;

},

);

final change=

paid-total;

//////////////////////////////////////////////////
// HEADER
//////////////////////////////////////////////////

buffer.writeln(
line(),
);

buffer.writeln(
shopName,
);

if(
address
.isNotEmpty
){

buffer.writeln(
address,
);

}

if(
phone
.isNotEmpty
){

buffer.writeln(
phone,
);

}

buffer.writeln(
'SALES RECEIPT',
);

buffer.writeln(
line(),
);

buffer.writeln(
'Receipt : $receiptNumber',
);

buffer.writeln(
'Cashier : $cashierName',
);

buffer.writeln(
'Customer: '

'${customerName.trim().isEmpty ? "Walk-in Customer" : customerName}',
);

buffer.writeln(

'Date: '

'${DateFormat("yyyy-MM-dd HH:mm").format(DateTime.now())}',

);

buffer.writeln(
'Payment : $paymentMethod',
);

buffer.writeln(
line(30),
);

//////////////////////////////////////////////////
// ITEMS
//////////////////////////////////////////////////

for(
final item
in cart
){

buffer.writeln(
item.product.name,
);

buffer.writeln(

'${item.quantity} x '

'${money(

value:
item.product.sellingPrice,

currency:
currency,

)}',

);

buffer.writeln(

'Subtotal: '

'${money(

value:
item.subtotal,

currency:
currency,

)}',

);

buffer.writeln('');

}

//////////////////////////////////////////////////
// TOTALS
//////////////////////////////////////////////////

buffer.writeln(
line(30),
);

buffer.writeln(
'Items     : $totalItems',
);

buffer.writeln(

'Subtotal  : '

'${money(

value:
subtotal,

currency:
currency,

)}',

);

if(
discount>0
){

buffer.writeln(

'Discount  : '

'${money(

value:
discount,

currency:
currency,

)}',

);

}

if(
tax>0
){

buffer.writeln(

'Tax       : '

'${money(

value:
tax,

currency:
currency,

)}',

);

}

buffer.writeln(

'TOTAL     : '

'${money(

value:
total,

currency:
currency,

)}',

);

buffer.writeln(

'PAID      : '

'${money(

value:
paid,

currency:
currency,

)}',

);

if(
change>0
){

buffer.writeln(

'CHANGE    : '

'${money(

value:
change,

currency:
currency,

)}',

);

}

if(
balance>0
){

buffer.writeln(

'BALANCE   : '

'${money(

value:
balance,

currency:
currency,

)}',

);

}

//////////////////////////////////////////////////
// PAYMENT BREAKDOWN
//////////////////////////////////////////////////

buffer.writeln(
line(30),
);

buffer.writeln(
'PAYMENT DETAILS',
);

if(
cashAmount>0
){

buffer.writeln(

'Cash   : '

'${money(

value:
cashAmount,

currency:
currency,

)}',

);

}

if(
mobileAmount>0
){

buffer.writeln(

'Mobile : '

'${money(

value:
mobileAmount,

currency:
currency,

)}',

);

}

if(
bankAmount>0
){

buffer.writeln(

'Bank   : '

'${money(

value:
bankAmount,

currency:
currency,

)}',

);

}

if(
cardAmount>0
){

buffer.writeln(

'Card   : '

'${money(

value:
cardAmount,

currency:
currency,

)}',

);

}

if(
dueDate!=null
){

buffer.writeln(

'Due Date: '

'${DateFormat("dd/MM/yyyy").format(dueDate)}',

);

}

//////////////////////////////////////////////////
// FOOTER
//////////////////////////////////////////////////

buffer.writeln(
line(),
);

buffer.writeln(
footer,
);

buffer.writeln(
line(),
);

return buffer.toString();

}

}