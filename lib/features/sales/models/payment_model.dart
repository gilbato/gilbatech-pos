enum PaymentMethod {

  cash,
  mobileMoney,
  bank,
  card,
  credit,
  smartBudget,

}

class PaymentModel {

//////////////////////////////////////////////////
// DATA
//////////////////////////////////////////////////

final PaymentMethod method;

final double amount;

final String reference;

final String customerId;

final String customerName;

final String customerPhone;

final DateTime? dueDate;

final bool isCreditPayment;

final String approvedBy;

final DateTime createdAt;

//////////////////////////////////////////////////
// CONSTRUCTOR
//////////////////////////////////////////////////

const PaymentModel({

required this.method,

required this.amount,

this.reference='',

this.customerId='',

this.customerName='',

this.customerPhone='',

this.dueDate,

this.isCreditPayment=false,

this.approvedBy='',

required this.createdAt,

});

//////////////////////////////////////////////////
// COPY WITH
//////////////////////////////////////////////////

PaymentModel copyWith({

PaymentMethod? method,

double? amount,

String? reference,

String? customerId,

String? customerName,

String? customerPhone,

DateTime? dueDate,

bool? isCreditPayment,

String? approvedBy,

DateTime? createdAt,

}){

return PaymentModel(

method:
method
??
this.method,

amount:
amount
??
this.amount,

reference:
reference
??
this.reference,

customerId:
customerId
??
this.customerId,

customerName:
customerName
??
this.customerName,

customerPhone:
customerPhone
??
this.customerPhone,

dueDate:
dueDate
??
this.dueDate,

isCreditPayment:
isCreditPayment
??
this.isCreditPayment,

approvedBy:
approvedBy
??
this.approvedBy,

createdAt:
createdAt
??
this.createdAt,

);

}

//////////////////////////////////////////////////
// MAP
//////////////////////////////////////////////////

Map<String,dynamic> toMap(){

return{

'method':
method.name,

'amount':
amount,

'reference':
reference,

'customerId':
customerId,

'customerName':
customerName,

'customerPhone':
customerPhone,

'dueDate':
dueDate
?.millisecondsSinceEpoch,

'isCreditPayment':
isCreditPayment,

'approvedBy':
approvedBy,

'createdAt':
createdAt
.millisecondsSinceEpoch,

};

}

//////////////////////////////////////////////////
// FROM MAP
//////////////////////////////////////////////////

factory PaymentModel.fromMap(
Map<String,dynamic> map){

return PaymentModel(

method:

PaymentMethod
.values
.firstWhere(

(e)=>

e.name==

map[
'method'
],

orElse:
()=>

PaymentMethod
.cash,

),

amount:

map[
'amount'
]

is num

?

map[
'amount'
]
.toDouble()

:

double.tryParse(

map[
'amount'
]
.toString(),

)

??

0,

reference:

map[
'reference'
]

??

'',

customerId:

map[
'customerId'
]

??

'',

customerName:

map[
'customerName'
]

??

'',

customerPhone:

map[
'customerPhone'
]

??

'',

dueDate:

map[
'dueDate'
]

==null

?

null

:

DateTime
.fromMillisecondsSinceEpoch(

map[
'dueDate'
],

),

isCreditPayment:

map[
'isCreditPayment'
]

??

false,

approvedBy:

map[
'approvedBy'
]

??

'',

createdAt:

map[
'createdAt'
]

==null

?

DateTime.now()

:

DateTime
.fromMillisecondsSinceEpoch(

map[
'createdAt'
],

),

);

}

//////////////////////////////////////////////////
// JSON
//////////////////////////////////////////////////

factory PaymentModel.empty(){

return PaymentModel(

method:
PaymentMethod.cash,

amount:0,

createdAt:
DateTime.now(),

);

}

//////////////////////////////////////////////////
// HELPERS
//////////////////////////////////////////////////

bool get isCash=>

method==
PaymentMethod.cash;

bool get isMobile=>

method==
PaymentMethod.mobileMoney;

bool get isBank=>

method==
PaymentMethod.bank;

bool get isCard=>

method==
PaymentMethod.card;

bool get isCredit=>

method==
PaymentMethod.credit;

bool get isSmartBudget=>

method==
PaymentMethod.smartBudget;

String get displayName {

  switch (method) {

    case PaymentMethod.cash:
      return 'Cash';

    case PaymentMethod.mobileMoney:
      return 'Mobile Money';

    case PaymentMethod.bank:
      return 'Bank';

    case PaymentMethod.card:
      return 'Card';

    case PaymentMethod.credit:
      return 'Credit';

    case PaymentMethod.smartBudget:
      return 'Smart Budget';
  }
}

//////////////////////////////////////////////////
// STRING
//////////////////////////////////////////////////

@override
String toString(){

return

'PaymentModel('

'method: $displayName, '

'amount: $amount, '

'reference: $reference, '

'customerName: $customerName'

')';

}

}