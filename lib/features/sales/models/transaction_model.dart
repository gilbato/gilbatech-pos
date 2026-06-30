import 'payment_model.dart';

class TransactionModel {

//////////////////////////////////////////////////
// DATA
//////////////////////////////////////////////////

final String id;

final String saleId;

final List<PaymentModel> payments;

final double totalAmount;

final double amountPaid;

final double balance;

final double change;

final DateTime createdAt;

//////////////////////////////////////////////////
// CONSTRUCTOR
//////////////////////////////////////////////////

const TransactionModel({

required this.id,

required this.saleId,

required this.payments,

required this.totalAmount,

required this.amountPaid,

required this.balance,

required this.change,

required this.createdAt,

});

//////////////////////////////////////////////////
// MAP
//////////////////////////////////////////////////

Map<String,dynamic> toMap(){

return{

'id':
id,

'saleId':
saleId,

'payments':

payments
.map(

(item)=>

item.toMap(),

)
.toList(),

'totalAmount':
totalAmount,

'amountPaid':
amountPaid,

'balance':
balance,

'change':
change,

'createdAt':
createdAt
.millisecondsSinceEpoch,

};

}

//////////////////////////////////////////////////
// FROM MAP
//////////////////////////////////////////////////

factory TransactionModel.fromMap(
Map map){

return TransactionModel(

id:
map['id'],

saleId:
map['saleId'],

payments:

(map['payments']
as List)

.map(

(item)=>

PaymentModel
.fromMap(
item,
),

)

.toList(),

totalAmount:

(map[
'totalAmount'
]??0)
.toDouble(),

amountPaid:

(map[
'amountPaid'
]??0)
.toDouble(),

balance:

(map[
'balance'
]??0)
.toDouble(),

change:

(map[
'change'
]??0)
.toDouble(),

createdAt:

DateTime
.fromMillisecondsSinceEpoch(

map[
'createdAt'
],

),

);

}

}