import 'user_role.dart';

class UserModel {

//////////////////////////////////////////////////
// BASIC
//////////////////////////////////////////////////

final String id;

final String fullName;

final String username;

final String password;

//////////////////////////////////////////////////
// SECURITY
//////////////////////////////////////////////////

final String pin;

final bool fingerprintEnabled;

final int failedAttempts;

final bool accountLocked;

final DateTime? lockedUntil;

//////////////////////////////////////////////////
// ROLE
//////////////////////////////////////////////////

final UserRole role;

final List<String>
permissions;

final bool canApproveCredit;

final bool canApproveRefunds;

final bool canVoidSales;

//////////////////////////////////////////////////
// STATUS
//////////////////////////////////////////////////

final bool isActive;

final bool shiftOpened;

//////////////////////////////////////////////////
// ANALYTICS
//////////////////////////////////////////////////

final int completedSales;

final int refundedSales;

final double totalSalesAmount;

//////////////////////////////////////////////////
// DATES
//////////////////////////////////////////////////

final DateTime createdAt;

final DateTime? lastLogin;

final DateTime? lastShiftOpen;

//////////////////////////////////////////////////
// CONSTRUCTOR
//////////////////////////////////////////////////

const UserModel({

required this.id,

required this.fullName,

required this.username,

required this.password,

required this.pin,

required this.fingerprintEnabled,

required this.failedAttempts,

required this.accountLocked,

required this.lockedUntil,

required this.role,

required this.permissions,

required this.canApproveCredit,

required this.canApproveRefunds,

required this.canVoidSales,

required this.isActive,

required this.shiftOpened,

required this.completedSales,

required this.refundedSales,

required this.totalSalesAmount,

required this.createdAt,

required this.lastLogin,

required this.lastShiftOpen,

});

//////////////////////////////////////////////////
// COPY WITH
//////////////////////////////////////////////////

UserModel copyWith({

String? id,

String? fullName,

String? username,

String? password,

String? pin,

bool? fingerprintEnabled,

int? failedAttempts,

bool? accountLocked,

DateTime? lockedUntil,

UserRole? role,

List<String>? permissions,

bool? canApproveCredit,

bool? canApproveRefunds,

bool? canVoidSales,

bool? isActive,

bool? shiftOpened,

int? completedSales,

int? refundedSales,

double? totalSalesAmount,

DateTime? createdAt,

DateTime? lastLogin,

DateTime? lastShiftOpen,

}){

return UserModel(

id:
id ?? this.id,

fullName:
fullName ?? this.fullName,

username:
username ?? this.username,

password:
password ?? this.password,

pin:
pin ?? this.pin,

fingerprintEnabled:
fingerprintEnabled ??
this.fingerprintEnabled,

failedAttempts:
failedAttempts ??
this.failedAttempts,

accountLocked:
accountLocked ??
this.accountLocked,

lockedUntil:
lockedUntil ??
this.lockedUntil,

role:
role ?? this.role,

permissions:
permissions ??
this.permissions,

canApproveCredit:
canApproveCredit ??
this.canApproveCredit,

canApproveRefunds:
canApproveRefunds ??
this.canApproveRefunds,

canVoidSales:
canVoidSales ??
this.canVoidSales,

isActive:
isActive ??
this.isActive,

shiftOpened:
shiftOpened ??
this.shiftOpened,

completedSales:
completedSales ??
this.completedSales,

refundedSales:
refundedSales ??
this.refundedSales,

totalSalesAmount:
totalSalesAmount ??
this.totalSalesAmount,

createdAt:
createdAt ??
this.createdAt,

lastLogin:
lastLogin ??
this.lastLogin,

lastShiftOpen:
lastShiftOpen ??
this.lastShiftOpen,

);

}

//////////////////////////////////////////////////
// TO MAP
//////////////////////////////////////////////////

Map<String,dynamic>
toMap(){

return {

'id':
id,

'fullName':
fullName,

'username':
username,

'password':
password,

'pin':
pin,

'fingerprintEnabled':
fingerprintEnabled,

'failedAttempts':
failedAttempts,

'accountLocked':
accountLocked,

'lockedUntil':
lockedUntil
?.toIso8601String(),

'role':
role.name,

'permissions':
permissions,

'canApproveCredit':
canApproveCredit,

'canApproveRefunds':
canApproveRefunds,

'canVoidSales':
canVoidSales,

'isActive':
isActive,

'shiftOpened':
shiftOpened,

'completedSales':
completedSales,

'refundedSales':
refundedSales,

'totalSalesAmount':
totalSalesAmount,

'createdAt':
createdAt.toIso8601String(),

'lastLogin':
lastLogin
?.toIso8601String(),

'lastShiftOpen':
lastShiftOpen
?.toIso8601String(),

};

}

//////////////////////////////////////////////////
// FROM MAP
//////////////////////////////////////////////////

factory UserModel.fromMap(
Map<dynamic,dynamic> map,
){

return UserModel(

id:
map['id'] ?? '',

fullName:
map['fullName'] ?? '',

username:
map['username'] ?? '',

password:
map['password'] ?? '',

pin:
map['pin'] ?? '0000',

fingerprintEnabled:
map['fingerprintEnabled']
?? false,

failedAttempts:
map['failedAttempts']
?? 0,

accountLocked:
map['accountLocked']
?? false,

lockedUntil:

map['lockedUntil']
!= null

?

DateTime.parse(
map['lockedUntil'],
)

:

null,

role:

UserRole.values
.firstWhere(

(role)=>

role.name ==

map['role'],

orElse:
()=>

UserRole.cashier,

),

permissions:

List<String>
.from(

map['permissions']
?? [],

),

canApproveCredit:

map[
'canApproveCredit'
]

?? false,

canApproveRefunds:

map[
'canApproveRefunds'
]

?? false,

canVoidSales:

map[
'canVoidSales'
]

?? false,

isActive:
map['isActive']
?? true,

shiftOpened:
map['shiftOpened']
?? false,

completedSales:
map['completedSales']
?? 0,

refundedSales:
map['refundedSales']
?? 0,

totalSalesAmount:

(
map[
'totalSalesAmount'
]

?? 0

).toDouble(),

createdAt:

DateTime.parse(

map[
'createdAt'
]

??

DateTime.now()
.toIso8601String(),

),

lastLogin:

map[
'lastLogin'
]

!= null

?

DateTime.parse(

map[
'lastLogin'
],

)

:

null,

lastShiftOpen:

map[
'lastShiftOpen'
]

!= null

?

DateTime.parse(

map[
'lastShiftOpen'
],

)

:

null,

);

}

//////////////////////////////////////////////////
// EMPTY
//////////////////////////////////////////////////

factory UserModel.empty(){

return UserModel(

id:'',

fullName:'',

username:'',

password:'',

pin:'0000',

fingerprintEnabled:false,

failedAttempts:0,

accountLocked:false,

lockedUntil:null,

role:UserRole.cashier,

permissions:[],

canApproveCredit:false,

canApproveRefunds:false,

canVoidSales:false,

isActive:true,

shiftOpened:false,

completedSales:0,

refundedSales:0,

totalSalesAmount:0,

createdAt:
DateTime.now(),

lastLogin:null,

lastShiftOpen:null,

);

}

}