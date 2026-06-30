class ShiftModel {

//////////////////////////////////////////////////
// IDS
//////////////////////////////////////////////////

final String id;

final String userId;

final String userName;

//////////////////////////////////////////////////
// OPENING
//////////////////////////////////////////////////

final double openingCash;

final DateTime openedAt;

//////////////////////////////////////////////////
// CLOSING
//////////////////////////////////////////////////

final double expectedCash;

final double actualCash;

final double variance;

final DateTime? closedAt;

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

final double cashSales;

final double mobileSales;

final double bankSales;

final double cardSales;

final double totalSales;

//////////////////////////////////////////////////
// STATUS
//////////////////////////////////////////////////

final bool isOpen;

//////////////////////////////////////////////////
// CONSTRUCTOR
//////////////////////////////////////////////////

const ShiftModel({

required this.id,

required this.userId,

required this.userName,

required this.openingCash,

required this.openedAt,

required this.expectedCash,

required this.actualCash,

required this.variance,

required this.closedAt,

required this.cashSales,

required this.mobileSales,

required this.bankSales,

required this.cardSales,

required this.totalSales,

required this.isOpen,

});

//////////////////////////////////////////////////
// COPY
//////////////////////////////////////////////////

ShiftModel copyWith({

double? expectedCash,

double? actualCash,

double? variance,

DateTime? closedAt,

bool? isOpen,

}){

return ShiftModel(

id:id,

userId:userId,

userName:userName,

openingCash:openingCash,

openedAt:openedAt,

expectedCash:
expectedCash ??
this.expectedCash,

actualCash:
actualCash ??
this.actualCash,

variance:
variance ??
this.variance,

closedAt:
closedAt ??
this.closedAt,

cashSales:
cashSales,

mobileSales:
mobileSales,

bankSales:
bankSales,

cardSales:
cardSales,

totalSales:
totalSales,

isOpen:
isOpen ??
this.isOpen,

);

}

//////////////////////////////////////////////////
// MAP
//////////////////////////////////////////////////

Map<String,dynamic>
toMap(){

return{

'id':id,

'userId':userId,

'userName':userName,

'openingCash':openingCash,

'openedAt':
openedAt
.toIso8601String(),

'expectedCash':
expectedCash,

'actualCash':
actualCash,

'variance':
variance,

'closedAt':
closedAt
?.toIso8601String(),

'cashSales':
cashSales,

'mobileSales':
mobileSales,

'bankSales':
bankSales,

'cardSales':
cardSales,

'totalSales':
totalSales,

'isOpen':
isOpen,

};

}

//////////////////////////////////////////////////
// FROM
//////////////////////////////////////////////////

factory ShiftModel.fromMap(
Map<dynamic,dynamic> map,
){

return ShiftModel(

id:
map['id'] ?? '',

userId:
map['userId'] ?? '',

userName:
map['userName'] ?? '',

openingCash:
(map['openingCash'] ?? 0)
.toDouble(),

openedAt:
DateTime.parse(
map['openedAt'],
),

expectedCash:
(map['expectedCash'] ?? 0)
.toDouble(),

actualCash:
(map['actualCash'] ?? 0)
.toDouble(),

variance:
(map['variance'] ?? 0)
.toDouble(),

closedAt:

map['closedAt']
!= null

?

DateTime.parse(
map['closedAt'],
)

:

null,

cashSales:
(map['cashSales'] ?? 0)
.toDouble(),

mobileSales:
(map['mobileSales'] ?? 0)
.toDouble(),

bankSales:
(map['bankSales'] ?? 0)
.toDouble(),

cardSales:
(map['cardSales'] ?? 0)
.toDouble(),

totalSales:
(map['totalSales'] ?? 0)
.toDouble(),

isOpen:
map['isOpen']
?? false,

);

}

}