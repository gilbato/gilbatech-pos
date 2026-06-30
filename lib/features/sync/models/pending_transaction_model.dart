import '../enums/sync_status.dart';

class PendingTransactionModel {

//////////////////////////////////////////////////
// IDS
//////////////////////////////////////////////////

final String id;

final String transactionId;

final String module;

//////////////////////////////////////////////////
// DATA
//////////////////////////////////////////////////

final Map<String,dynamic>
payload;

//////////////////////////////////////////////////
// STATUS
//////////////////////////////////////////////////

final SyncStatus status;

final int retryCount;

//////////////////////////////////////////////////
// DATES
//////////////////////////////////////////////////

final DateTime createdAt;

final DateTime? syncedAt;

const PendingTransactionModel({

required this.id,

required this.transactionId,

required this.module,

required this.payload,

required this.status,

required this.retryCount,

required this.createdAt,

this.syncedAt,

});

//////////////////////////////////////////////////
// COPY
//////////////////////////////////////////////////

PendingTransactionModel
copyWith({

String? id,

String? transactionId,

String? module,

Map<String,dynamic>?
payload,

SyncStatus? status,

int? retryCount,

DateTime? createdAt,

DateTime? syncedAt,

}){

return PendingTransactionModel(

id:
id ?? this.id,

transactionId:
transactionId ??
this.transactionId,

module:
module ??
this.module,

payload:
payload ??
this.payload,

status:
status ??
this.status,

retryCount:
retryCount ??
this.retryCount,

createdAt:
createdAt ??
this.createdAt,

syncedAt:
syncedAt ??
this.syncedAt,

);

}

//////////////////////////////////////////////////
// MAP
//////////////////////////////////////////////////

Map<String,dynamic>
toMap(){

return{

'id':id,

'transactionId':
transactionId,

'module':
module,

'payload':
payload,

'status':
status.name,

'retryCount':
retryCount,

'createdAt':
createdAt
.millisecondsSinceEpoch,

'syncedAt':
syncedAt
?.millisecondsSinceEpoch,

};

}

//////////////////////////////////////////////////
// FROM
//////////////////////////////////////////////////

factory PendingTransactionModel
.fromMap(
Map<dynamic,dynamic>
map,
){

DateTime? parse(
dynamic value,
){

if(
value==null
){

return null;

}

return DateTime
.fromMillisecondsSinceEpoch(
value,
);

}

return PendingTransactionModel(

id:
map['id'] ?? '',

transactionId:
map['transactionId']
?? '',

module:
map['module']
?? '',

payload:

Map<String,dynamic>
.from(

map['payload']
?? {},

),

status:

SyncStatus.values
.firstWhere(

(e)=>

e.name==

map[
'status'
],

orElse:
()=>

SyncStatus.pending,

),

retryCount:

map[
'retryCount'
]

?? 0,

createdAt:

parse(

map[
'createdAt'
],

)

??

DateTime.now(),

syncedAt:

parse(

map[
'syncedAt'
],

),

);

}

}