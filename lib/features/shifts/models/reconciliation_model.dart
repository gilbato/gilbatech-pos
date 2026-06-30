class ReconciliationModel {

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

final double cash;

final double mobile;

final double bank;

final double card;

final double credit;

//////////////////////////////////////////////////
// EXPECTED
//////////////////////////////////////////////////

final double expectedCash;

final double actualCash;

final double variance;

//////////////////////////////////////////////////
// REPORT
//////////////////////////////////////////////////

final double totalSales;

final double totalProfit;

final int totalTransactions;

//////////////////////////////////////////////////
// DATE
//////////////////////////////////////////////////

final DateTime createdAt;

const ReconciliationModel({

required this.cash,

required this.mobile,

required this.bank,

required this.card,

required this.credit,

required this.expectedCash,

required this.actualCash,

required this.variance,

required this.totalSales,

required this.totalProfit,

required this.totalTransactions,

required this.createdAt,

});

//////////////////////////////////////////////////
// MAP
//////////////////////////////////////////////////

Map<String,dynamic>
toMap(){

return{

'cash':cash,

'mobile':mobile,

'bank':bank,

'card':card,

'credit':credit,

'expectedCash':
expectedCash,

'actualCash':
actualCash,

'variance':
variance,

'totalSales':
totalSales,

'totalProfit':
totalProfit,

'totalTransactions':
totalTransactions,

'createdAt':
createdAt
.toIso8601String(),

};

}

//////////////////////////////////////////////////
// FROM
//////////////////////////////////////////////////

factory ReconciliationModel
.fromMap(
Map<dynamic,dynamic> map,
){

return ReconciliationModel(

cash:
(map['cash']??0)
.toDouble(),

mobile:
(map['mobile']??0)
.toDouble(),

bank:
(map['bank']??0)
.toDouble(),

card:
(map['card']??0)
.toDouble(),

credit:
(map['credit']??0)
.toDouble(),

expectedCash:
(map['expectedCash']??0)
.toDouble(),

actualCash:
(map['actualCash']??0)
.toDouble(),

variance:
(map['variance']??0)
.toDouble(),

totalSales:
(map['totalSales']??0)
.toDouble(),

totalProfit:
(map['totalProfit']??0)
.toDouble(),

totalTransactions:
map[
'totalTransactions'
] ?? 0,

createdAt:
DateTime.parse(
map['createdAt'],
),

);

}

}