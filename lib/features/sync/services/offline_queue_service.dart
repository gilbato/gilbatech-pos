import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/pending_transaction_model.dart';
import '../enums/sync_status.dart';

class OfflineQueueService {

OfflineQueueService._();

//////////////////////////////////////////////////
// CONFIG
//////////////////////////////////////////////////

static const boxName=
'pendingTransactionsBox';

static const Uuid uuid=
Uuid();

//////////////////////////////////////////////////
// BOX
//////////////////////////////////////////////////

static Future<Box<Map>>
openBox()
async{

if(
!Hive.isBoxOpen(
boxName,
)
){

return await Hive
.openBox<Map>(
boxName,
);

}

return Hive.box<Map>(
boxName,
);

}

//////////////////////////////////////////////////
// ADD
//////////////////////////////////////////////////

static Future<void>
add({

required String module,

required String transactionId,

required Map<String,dynamic>
payload,

})
async{

try{

final box=
await openBox();

final pending=

PendingTransactionModel(

id:
uuid.v4(),

transactionId:
transactionId,

module:
module,

payload:
payload,

status:
SyncStatus.pending,

retryCount:0,

createdAt:
DateTime.now(),

);

await box.put(

pending.id,

pending.toMap(),

);

await box.flush();

}catch(e){

debugPrint(
'QUEUE ERROR: $e',
);

}

}

//////////////////////////////////////////////////
// GET ALL
//////////////////////////////////////////////////

static Future<
List<
PendingTransactionModel
>>
getPending()
async{

try{

final box=
await openBox();

return box.values

.map(

(e)=>

PendingTransactionModel
.fromMap(
e,
),

)

.where(

(e)=>

e.status !=
SyncStatus.completed,

)

.toList();

}catch(_){

return [];

}

}

//////////////////////////////////////////////////
// COMPLETE
//////////////////////////////////////////////////

static Future<void>
markCompleted(
String id,
)
async{

final box=
await openBox();

final data=
box.get(id);

if(
data==null
){
return;
}

final pending=

PendingTransactionModel
.fromMap(
data,
);

final updated=

pending.copyWith(

status:
SyncStatus
.completed,

syncedAt:
DateTime.now(),

);

await box.put(

id,

updated.toMap(),

);

await box.flush();

}

//////////////////////////////////////////////////
// FAILED
//////////////////////////////////////////////////

static Future<void>
markFailed(
String id,
)
async{

final box=
await openBox();

final data=
box.get(id);

if(
data==null
){
return;
}

final pending=

PendingTransactionModel
.fromMap(
data,
);

final updated=

pending.copyWith(

status:
SyncStatus.failed,

retryCount:

pending
.retryCount+1,

);

await box.put(

id,

updated.toMap(),

);

}

}