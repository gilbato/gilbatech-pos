import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

import '../../sales/models/sale_model.dart';
import '../../sales/services/sales_service.dart';

//////////////////////////////////////////////////
// TRANSACTIONS
//////////////////////////////////////////////////

import '../../transactions/enums/transaction_state.dart';
import '../../transactions/models/pending_transaction_model.dart';
import '../../transactions/services/transaction_lock_service.dart';
import '../../transactions/services/transaction_recovery_service.dart';

//////////////////////////////////////////////////
// INVENTORY
//////////////////////////////////////////////////

import '../../inventory/services/inventory_transaction_service.dart';

//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////

import '../../audit_logs/services/audit_log_service.dart';

class SalesTransactionService {

  SalesTransactionService._();

//////////////////////////////////////////////////
// UUID
//////////////////////////////////////////////////

  static const Uuid _uuid=
      Uuid();

//////////////////////////////////////////////////
// TIMEOUT
//////////////////////////////////////////////////

  static const Duration
  transactionTimeout=

  Duration(
    seconds:45,
  );

//////////////////////////////////////////////////
// SAFE HELPERS
//////////////////////////////////////////////////

static double safeDouble(
dynamic value,
){

if(
value==null
){
return 0;
}

if(
value is double
){
return value;
}

if(
value is int
){
return value.toDouble();
}

return double.tryParse(
value.toString(),
) ?? 0;

}

//////////////////////////////////////////////////

static int safeInt(
dynamic value,
){

if(
value==null
){
return 0;
}

if(
value is int
){
return value;
}

return int.tryParse(
value.toString(),
) ?? 0;

}

//////////////////////////////////////////////////

static String safeString(
dynamic value,
){

return value
?.toString()
.trim()

?? '';

}

//////////////////////////////////////////////////
// SANITIZE
//////////////////////////////////////////////////

static List<
Map<String,dynamic>>
sanitizeCartItems(

List<
Map<String,dynamic>>
items,

){

final List<
Map<String,dynamic>>
clean=[];

final seen=
<String>{};

for(
final item
in items
){

try{

final current=

Map<String,dynamic>
.from(
item,
);

String productId=

current[
'productId'
]

?.toString()

??

'';

if(
productId.isEmpty
){

final product=

current[
'product'
];

if(
product
is Map
){

productId=

product[
'id'
]

?.toString()

??

'';

}

}

if(
productId.isEmpty
){
continue;
}

if(
seen.contains(
productId,
)
){
continue;
}

seen.add(
productId,
);

current[
'productId'
]=
productId;

current[
'quantity'
]=

safeInt(
current[
'quantity'
],
);

clean.add(
current,
);

}catch(e){

debugPrint(
'SANITIZE: $e',
);

}

}

return clean;

}

//////////////////////////////////////////////////
// PROCESS
//////////////////////////////////////////////////

static Future<SaleModel>
processSale({

required String
cashierId,

required String
cashierName,

required String
cashierRole,

required double
total,

required double
profit,

required int
totalItems,

required
List<Map<String,dynamic>>
cartItems,

String paymentMethod=
'Cash',

String paymentStatus=
'paid',

double cashAmount=0,
double mobileAmount=0,
double bankAmount=0,
double cardAmount=0,
double creditAmount=0,

double amountPaid=0,
double balance=0,

String customerId='',
String customerName='',
String customerPhone='',

bool isCreditSale=false,

DateTime? dueDate,

String transactionReference='',
String transactionStatus='completed',

bool isHeld=false,

String holdReference='',

String notes='',

}) async {

final safeCart=

sanitizeCartItems(
cartItems,
);

if(
safeCart.isEmpty
){

throw Exception(
'Cart empty',
);

}

final transactionId=
_uuid.v4();

await TransactionLockService
.acquireLock(
transactionId,
);

try{

final pending=

PendingTransactionModel(

id:
transactionId,

transactionType:
'sale',

referenceId:'',

state:
TransactionState.pending,

saleSaved:false,

inventoryApplied:false,

refundSaved:false,

saleUpdated:false,

auditLogged:false,

rollbackCompleted:false,

recoveryRequired:false,

retryCount:0,

lastError:'',

transactionData:{},

createdAt:
DateTime.now(),

updatedAt:
DateTime.now(),

completedAt:
null,

);

await TransactionRecoveryService
.saveTransaction(
pending,
);

final sale=

await Future.any([

_executeSale(

cashierId:
cashierId,

cashierName:
cashierName,

cashierRole:
cashierRole,

total:
total,

profit:
profit,

totalItems:
totalItems,

paymentMethod:
paymentMethod,

paymentStatus:
paymentStatus,

cashAmount:
cashAmount,

mobileAmount:
mobileAmount,

bankAmount:
bankAmount,

cardAmount:
cardAmount,

creditAmount:
creditAmount,

amountPaid:
amountPaid,

balance:
balance,

customerId:
customerId,

customerName:
customerName,

customerPhone:
customerPhone,

isCreditSale:
isCreditSale,

dueDate:
dueDate,

transactionReference:
transactionReference,

transactionStatus:
transactionStatus,

isHeld:
isHeld,

holdReference:
holdReference,

cartItems:
safeCart,

notes:
notes,

pendingTransaction:
pending,

),

Future.delayed(

transactionTimeout,

(){

throw TimeoutException(
'Sale timeout',
);

},

),

]);

await TransactionRecoveryService
.markCompleted(
transactionId,
);

return sale;

}finally{

await TransactionLockService
.releaseLock(
transactionId,
);

}

}

//////////////////////////////////////////////////
// EXECUTE
//////////////////////////////////////////////////

static Future<SaleModel>
_executeSale({

required String cashierId,
required String cashierName,
required String cashierRole,

required double total,
required double profit,
required int totalItems,

required String paymentMethod,
required String paymentStatus,

required double cashAmount,
required double mobileAmount,
required double bankAmount,
required double cardAmount,
required double creditAmount,

required double amountPaid,
required double balance,

required String customerId,
required String customerName,
required String customerPhone,

required bool isCreditSale,

required DateTime? dueDate,

required String transactionReference,
required String transactionStatus,

required bool isHeld,

required String holdReference,

required List<
Map<String,dynamic>>
cartItems,

required String notes,

required PendingTransactionModel
pendingTransaction,

}) async {

for(
final item
in cartItems
){

await InventoryTransactionService
.deductStockFromMap(

item:item,

cashierId:
cashierId,

referenceId:
transactionReference,

transactionId:
pendingTransaction.id,

);

}

final sale=

await SalesService
.createSale(

cashierId:cashierId,
cashierName:cashierName,
cashierRole:cashierRole,

total:total,
subtotal:total,

profit:profit,

totalItems:totalItems,

paymentMethod:paymentMethod,
paymentStatus:paymentStatus,

cashAmount:cashAmount,
mobileAmount:mobileAmount,
bankAmount:bankAmount,
cardAmount:cardAmount,
creditAmount:creditAmount,

amountPaid:amountPaid,
balance:balance,

customerId:customerId,
customerName:customerName,
customerPhone:customerPhone,

isCreditSale:isCreditSale,
dueDate:dueDate,

transactionReference:
transactionReference,

transactionStatus:
transactionStatus,

isHeld:isHeld,
holdReference:
holdReference,

cartItems:
cartItems,

notes:
notes,

);

await AuditLogService
.logAction(

userId:
cashierId,

userName:
cashierName,

userRole:
cashierRole,

action:
'SALE_COMPLETED',

module:
'Sales',

description:
'Sale completed',

referenceId:
sale.id,

);

return sale;

}

}