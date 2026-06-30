import 'license_status.dart';

class LicenseModel {

//////////////////////////////////////////////////
// LICENSE
//////////////////////////////////////////////////

final String licenseKey;

final String deviceId;

//////////////////////////////////////////////////
// DATES
//////////////////////////////////////////////////

final DateTime firstInstallDate;

final DateTime expiryDate;

final DateTime lastValidationDate;

//////////////////////////////////////////////////
// STATUS
//////////////////////////////////////////////////

final LicenseStatus status;

final bool isActive;

//////////////////////////////////////////////////
// BUSINESS
//////////////////////////////////////////////////

final String businessName;

//////////////////////////////////////////////////
// CONSTRUCTOR
//////////////////////////////////////////////////

const LicenseModel({

required this.licenseKey,

required this.deviceId,

required this.firstInstallDate,

required this.expiryDate,

required this.lastValidationDate,

required this.status,

required this.isActive,

this.businessName='',

});

//////////////////////////////////////////////////
// HELPERS
//////////////////////////////////////////////////

bool get isExpired{

return DateTime.now()
.isAfter(
expiryDate,
);

}

int get remainingDays{

final days=

expiryDate
.difference(
DateTime.now(),
)
.inDays;

return days < 0
? 0
: days;

}

bool get isPremium{

return status ==
LicenseStatus.premium;

}

bool get isTrial{

return status ==
LicenseStatus.trial;

}

bool get isFreemium{

return status ==
LicenseStatus.freemium;

}

bool get isValid{

return

isActive

&&

!isExpired;

}

//////////////////////////////////////////////////
// COPY WITH
//////////////////////////////////////////////////

LicenseModel copyWith({

String? licenseKey,

String? deviceId,

DateTime? firstInstallDate,

DateTime? expiryDate,

DateTime? lastValidationDate,

LicenseStatus? status,

bool? isActive,

String? businessName,

}){

return LicenseModel(

licenseKey:
licenseKey ??
this.licenseKey,

deviceId:
deviceId ??
this.deviceId,

firstInstallDate:
firstInstallDate ??
this.firstInstallDate,

expiryDate:
expiryDate ??
this.expiryDate,

lastValidationDate:
lastValidationDate ??
this.lastValidationDate,

status:
status ??
this.status,

isActive:
isActive ??
this.isActive,

businessName:
businessName ??
this.businessName,

);

}

//////////////////////////////////////////////////
// MAP
//////////////////////////////////////////////////

Map<String,dynamic>
toMap(){

return{

'licenseKey':
licenseKey,

'deviceId':
deviceId,

'firstInstallDate':
firstInstallDate
.toIso8601String(),

'expiryDate':
expiryDate
.toIso8601String(),

'lastValidationDate':
lastValidationDate
.toIso8601String(),

'status':
status.name,

'isActive':
isActive,

'businessName':
businessName,

};

}

//////////////////////////////////////////////////
// FROM MAP
//////////////////////////////////////////////////

factory LicenseModel.fromMap(
Map<dynamic,dynamic> map,
){

return LicenseModel(

licenseKey:
map['licenseKey']
?? '',

deviceId:
map['deviceId']
?? '',

firstInstallDate:

DateTime.tryParse(

map[
'firstInstallDate'
] ?? '',

)

??

DateTime.now(),

expiryDate:

DateTime.tryParse(

map[
'expiryDate'
] ?? '',

)

??

DateTime.now(),

lastValidationDate:

DateTime.tryParse(

map[
'lastValidationDate'
] ?? '',

)

??

DateTime.now(),

status:

LicenseStatus
.values
.firstWhere(

(e)=>

e.name ==

map[
'status'
],

orElse:
()=>

LicenseStatus
.trial,

),

isActive:

map[
'isActive'
]

?? false,

businessName:

map[
'businessName'
]

?? '',

);

}

//////////////////////////////////////////////////
// EMPTY
//////////////////////////////////////////////////

factory LicenseModel.empty(){

return LicenseModel(

licenseKey:'',

deviceId:'',

firstInstallDate:
DateTime.now(),

expiryDate:
DateTime.now(),

lastValidationDate:
DateTime.now(),

status:
LicenseStatus.trial,

isActive:false,

businessName:'',

);

}

//////////////////////////////////////////////////
// STRING
//////////////////////////////////////////////////

@override
String toString(){

return

'LicenseModel('
'status:${status.name},'
'active:$isActive,'
'expired:$isExpired,'
'days:$remainingDays'
')';

}

}