class SaleModel {

//////////////////////////////////////////////////
// IDENTIFICATION
//////////////////////////////////////////////////

final String id;
final String receiptNumber;

//////////////////////////////////////////////////
// CASHIER
//////////////////////////////////////////////////

final String cashierId;
final String cashierName;
final String cashierRole;

//////////////////////////////////////////////////
// DEVICE
//////////////////////////////////////////////////

final String deviceId;

//////////////////////////////////////////////////
// CUSTOMER
//////////////////////////////////////////////////

final String customerId;
final String customerName;
final String customerPhone;

//////////////////////////////////////////////////
// TOTALS
//////////////////////////////////////////////////

final double total;
final double subtotal;
final double taxAmount;
final double discountAmount;
final double profit;
final int totalItems;


//////////////////////////////////////////////////
// PAYMENT
//////////////////////////////////////////////////

final String paymentMethod;
final String paymentStatus;

final double cashAmount;
final double mobileAmount;
final double bankAmount;
final double cardAmount;
final double creditAmount;

final double amountPaid;
final double balance;

//////////////////////////////////////////////////
// CREDIT
//////////////////////////////////////////////////

final bool isCreditSale;
final String creditStatus;
final DateTime? dueDate;

//////////////////////////////////////////////////
// TRANSACTION
//////////////////////////////////////////////////

final String transactionReference;
final String transactionStatus;

//////////////////////////////////////////////////
// HOLD
//////////////////////////////////////////////////

final bool isHeld;
final String holdReference;

//////////////////////////////////////////////////
// REFUND
//////////////////////////////////////////////////

final bool isRefunded;
final double refundedAmount;
final String refundReference;

//////////////////////////////////////////////////
// CART
//////////////////////////////////////////////////

final List<Map<String,dynamic>>
cartItems;

//////////////////////////////////////////////////
// STATUS
//////////////////////////////////////////////////

final bool isCompleted;
final bool isVoided;

//////////////////////////////////////////////////
// SECURITY
//////////////////////////////////////////////////

final bool managerApproved;
final String approvedBy;

//////////////////////////////////////////////////
// NOTES
//////////////////////////////////////////////////

final String notes;

//////////////////////////////////////////////////
// DATES
//////////////////////////////////////////////////

final DateTime createdAt;
final DateTime? updatedAt;
final DateTime? completedAt;
final DateTime? voidedAt;
final DateTime? refundedAt;

//////////////////////////////////////////////////
// CONSTRUCTOR
//////////////////////////////////////////////////

const SaleModel({

required this.id,
required this.receiptNumber,

required this.cashierId,
required this.cashierName,
required this.cashierRole,

required this.deviceId,

required this.customerId,
required this.customerName,
required this.customerPhone,

required this.total,
required this.subtotal,
required this.taxAmount,
required this.discountAmount,
required this.profit,
required this.totalItems,

required this.paymentMethod,
required this.paymentStatus,

required this.cashAmount,
required this.mobileAmount,
required this.bankAmount,
required this.cardAmount,
required this.creditAmount,

required this.amountPaid,
required this.balance,

required this.isCreditSale,
required this.creditStatus,
required this.dueDate,

required this.transactionReference,
required this.transactionStatus,

required this.isHeld,
required this.holdReference,

required this.isRefunded,
required this.refundedAmount,
required this.refundReference,

required this.cartItems,

required this.isCompleted,
required this.isVoided,

required this.managerApproved,
required this.approvedBy,

required this.notes,

required this.createdAt,

this.updatedAt,
this.completedAt,
this.voidedAt,
this.refundedAt,

});

//////////////////////////////////////////////////
// HELPERS
//////////////////////////////////////////////////

bool get isPaid =>
balance<=0;

bool get hasDebt =>
balance>0;

bool get isOverdue{

if(
dueDate==null
){
return false;
}

return

DateTime.now()
.isAfter(
dueDate!,
)

&&

balance>0;

}



//////////////////////////////////////////////////
// SAFE PARSERS
//////////////////////////////////////////////////

static double safeDouble(
dynamic value,
){

if(value==null){
return 0;
}

if(value is num){
return value.toDouble();
}

return

double.tryParse(
value.toString(),
)

??

0;

}

static int safeInt(
dynamic value,
){

if(value==null){
return 0;
}

if(value is int){
return value;
}

return

int.tryParse(
value.toString(),
)

??

0;

}

static bool safeBool(
dynamic value,
){

if(value==null){
return false;
}

if(value is bool){
return value;
}

final text=

value
.toString()
.toLowerCase();

return

text=='true'

||

text=='1';

}

static DateTime?
safeDate(
dynamic value,
){

try{

if(value==null){
return null;
}

if(value is DateTime){
return value;
}

if(value is int){

return DateTime
.fromMillisecondsSinceEpoch(
value,
);

}

return null;

}catch(_){

return null;

}

}

//////////////////////////////////////////////////
// TO MAP
//////////////////////////////////////////////////

Map<String,dynamic>
toMap(){

return{

'id':id,
'receiptNumber':receiptNumber,

'cashierId':cashierId,
'cashierName':cashierName,
'cashierRole':cashierRole,

'deviceId':deviceId,

'customerId':customerId,
'customerName':customerName,
'customerPhone':customerPhone,

'total':total,
'subtotal':subtotal,
'taxAmount':taxAmount,
'discountAmount':discountAmount,
'profit':profit,
'totalItems':totalItems,

'paymentMethod':paymentMethod,
'paymentStatus':paymentStatus,

'cashAmount':cashAmount,
'mobileAmount':mobileAmount,
'bankAmount':bankAmount,
'cardAmount':cardAmount,
'creditAmount':creditAmount,

'amountPaid':amountPaid,
'balance':balance,

'isCreditSale':isCreditSale,
'creditStatus':creditStatus,
'dueDate':
dueDate
?.millisecondsSinceEpoch,

'transactionReference':
transactionReference,

'transactionStatus':
transactionStatus,

'isHeld':isHeld,
'holdReference':
holdReference,

'isRefunded':
isRefunded,

'refundedAmount':
refundedAmount,

'refundReference':
refundReference,

'cartItems':
cartItems,

'isCompleted':
isCompleted,

'isVoided':
isVoided,

'managerApproved':
managerApproved,

'approvedBy':
approvedBy,

'notes':
notes,

'createdAt':

createdAt
.millisecondsSinceEpoch,

'updatedAt':

updatedAt
?.millisecondsSinceEpoch,

'completedAt':

completedAt
?.millisecondsSinceEpoch,

'voidedAt':

voidedAt
?.millisecondsSinceEpoch,

'refundedAt':

refundedAt
?.millisecondsSinceEpoch,

};

}
SaleModel copyWith({

String? id,
String? receiptNumber,

String? cashierId,
String? cashierName,
String? cashierRole,

String? deviceId,

String? customerId,
String? customerName,
String? customerPhone,

double? total,
double? subtotal,
double? taxAmount,
double? discountAmount,
double? profit,

int? totalItems,

String? paymentMethod,
String? paymentStatus,

double? cashAmount,
double? mobileAmount,
double? bankAmount,
double? cardAmount,
double? creditAmount,

double? amountPaid,
double? balance,

bool? isCreditSale,
String? creditStatus,
DateTime? dueDate,

String? transactionReference,
String? transactionStatus,

bool? isHeld,
String? holdReference,

bool? isRefunded,
double? refundedAmount,
String? refundReference,

List<Map<String,dynamic>>? cartItems,

bool? isCompleted,
bool? isVoided,

bool? managerApproved,
String? approvedBy,

String? notes,

DateTime? createdAt,
DateTime? updatedAt,
DateTime? completedAt,
DateTime? voidedAt,
DateTime? refundedAt,

}){

return SaleModel(

id:id ?? this.id,
receiptNumber:receiptNumber ?? this.receiptNumber,

cashierId:cashierId ?? this.cashierId,
cashierName:cashierName ?? this.cashierName,
cashierRole:cashierRole ?? this.cashierRole,

deviceId:deviceId ?? this.deviceId,

customerId:customerId ?? this.customerId,
customerName:customerName ?? this.customerName,
customerPhone:customerPhone ?? this.customerPhone,

total:total ?? this.total,
subtotal:subtotal ?? this.subtotal,
taxAmount:taxAmount ?? this.taxAmount,
discountAmount:discountAmount ?? this.discountAmount,
profit:profit ?? this.profit,

totalItems:totalItems ?? this.totalItems,

paymentMethod:paymentMethod ?? this.paymentMethod,
paymentStatus:paymentStatus ?? this.paymentStatus,

cashAmount:cashAmount ?? this.cashAmount,
mobileAmount:mobileAmount ?? this.mobileAmount,
bankAmount:bankAmount ?? this.bankAmount,
cardAmount:cardAmount ?? this.cardAmount,
creditAmount:creditAmount ?? this.creditAmount,

amountPaid:amountPaid ?? this.amountPaid,
balance:balance ?? this.balance,

isCreditSale:isCreditSale ?? this.isCreditSale,
creditStatus:creditStatus ?? this.creditStatus,
dueDate:dueDate ?? this.dueDate,

transactionReference:
transactionReference ??
this.transactionReference,

transactionStatus:
transactionStatus ??
this.transactionStatus,

isHeld:isHeld ?? this.isHeld,
holdReference:
holdReference ??
this.holdReference,

isRefunded:
isRefunded ??
this.isRefunded,

refundedAmount:
refundedAmount ??
this.refundedAmount,

refundReference:
refundReference ??
this.refundReference,

cartItems:
cartItems ??
this.cartItems,

isCompleted:
isCompleted ??
this.isCompleted,

isVoided:
isVoided ??
this.isVoided,

managerApproved:
managerApproved ??
this.managerApproved,

approvedBy:
approvedBy ??
this.approvedBy,

notes:
notes ??
this.notes,

createdAt:
createdAt ??
this.createdAt,

updatedAt:
updatedAt ??
this.updatedAt,

completedAt:
completedAt ??
this.completedAt,

voidedAt:
voidedAt ??
this.voidedAt,

refundedAt:
refundedAt ??
this.refundedAt,

);

}

//////////////////////////////////////////////////
// FROM MAP
//////////////////////////////////////////////////

factory SaleModel.fromMap(
Map<dynamic,dynamic> map,
){

return SaleModel(

id:
map['id']
?.toString()
?? '',

receiptNumber:
map['receiptNumber']
?.toString()
?? '',

cashierId:
map['cashierId']
?.toString()
?? '',

cashierName:
map['cashierName']
?.toString()
?? '',

cashierRole:
map['cashierRole']
?.toString()
?? 'cashier',

deviceId:
map['deviceId']
?.toString()
?? '',

customerId:
map['customerId']
?.toString()
?? '',

customerName:
map['customerName']
?.toString()
?? '',

customerPhone:
map['customerPhone']
?.toString()
?? '',

total:
safeDouble(
map['total'],
),

subtotal:
safeDouble(
map['subtotal'],
),

taxAmount:
safeDouble(
map['taxAmount'],
),

discountAmount:
safeDouble(
map['discountAmount'],
),

profit:
safeDouble(
map['profit'],
),

totalItems:
safeInt(
map['totalItems'],
),

paymentMethod:
map['paymentMethod']
?.toString()
?? 'Cash',

paymentStatus:
map['paymentStatus']
?.toString()
?? 'paid',

cashAmount:
safeDouble(
map['cashAmount'],
),

mobileAmount:
safeDouble(
map['mobileAmount'],
),

bankAmount:
safeDouble(
map['bankAmount'],
),

cardAmount:
safeDouble(
map['cardAmount'],
),

creditAmount:
safeDouble(
map['creditAmount'],
),

amountPaid:
safeDouble(
map['amountPaid'],
),

balance:
safeDouble(
map['balance'],
),

isCreditSale:
safeBool(
map['isCreditSale'],
),

creditStatus:
map['creditStatus']
?.toString()
?? 'paid',

dueDate:
safeDate(
map['dueDate'],
),

transactionReference:
map['transactionReference']
?.toString()
?? '',

transactionStatus:
map['transactionStatus']
?.toString()
?? 'completed',

isHeld:
safeBool(
map['isHeld'],
),

holdReference:
map['holdReference']
?.toString()
?? '',

isRefunded:
safeBool(
map['isRefunded'],
),

refundedAmount:
safeDouble(
map['refundedAmount'],
),

refundReference:
map['refundReference']
?.toString()
?? '',

cartItems:

(map['cartItems']
as List?)

?.map(
(e)=>

Map<String,dynamic>
.from(e),
)

.toList()

??

[],

isCompleted:
safeBool(
map['isCompleted'],
),

isVoided:
safeBool(
map['isVoided'],
),

managerApproved:
safeBool(
map['managerApproved'],
),

approvedBy:
map['approvedBy']
?.toString()
?? '',

notes:
map['notes']
?.toString()
?? '',

createdAt:

safeDate(
map['createdAt'],
)

??

DateTime.now(),

updatedAt:
safeDate(
map['updatedAt'],
),

completedAt:
safeDate(
map['completedAt'],
),

voidedAt:
safeDate(
map['voidedAt'],
),

refundedAt:
safeDate(
map['refundedAt'],
),

);

}

}