import 'dart:async';
import 'package:flutter/foundation.dart';

//////////////////////////////////////////////////
// QUEUE
//////////////////////////////////////////////////

import 'offline_queue_service.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/pending_transaction_model.dart';

class SyncService {

SyncService._();

//////////////////////////////////////////////////
// TIMER
//////////////////////////////////////////////////

static Timer?
_timer;

static bool
_running=false;

static bool
_processing=false;

//////////////////////////////////////////////////
// CACHE
//////////////////////////////////////////////////

static final Set<String>
_processingIds={};

//////////////////////////////////////////////////
// CONFIG
//////////////////////////////////////////////////

static const Duration
syncInterval=

Duration(
seconds:30,
);

static const int
batchSize=10;

//////////////////////////////////////////////////
// STATUS
//////////////////////////////////////////////////

static bool get isRunning=>
_running;

static bool get isProcessing=>
_processing;

//////////////////////////////////////////////////
// START
//////////////////////////////////////////////////

static void
start(){

if(
_running
){
return;
}

_running=true;

_timer=

Timer.periodic(

syncInterval,

(_)
async{

await processQueue();

},

);

debugPrint(
'SYNC STARTED',
);

}

//////////////////////////////////////////////////
// STOP
//////////////////////////////////////////////////

static void
stop(){

_timer?.cancel();

_timer=null;

_running=false;

_processing=false;

_processingIds.clear();

debugPrint(
'SYNC STOPPED',
);

}

//////////////////////////////////////////////////
// PROCESS QUEUE
//////////////////////////////////////////////////

static Future<void>
processQueue()
async{

if(
_processing
){
return;
}

_processing=true;

try{

final pending=

await OfflineQueueService
.getPending();

if(
pending.isEmpty
){

_processing=false;

return;

}

//////////////////////////////////////////////////
// LIMIT BATCH
//////////////////////////////////////////////////

final transactions=

pending.take(
batchSize,
);

for(
final transaction
in transactions
){

if(

_processingIds.contains(

transaction.id,

)

){

continue;

}

await processTransaction(
transaction,
);

}

}catch(e){

debugPrint(

'SYNC ERROR: $e',

);

}finally{

_processing=false;

}

}

//////////////////////////////////////////////////
// PROCESS ITEM
//////////////////////////////////////////////////

static Future<void>
processTransaction(

PendingTransactionModel
transaction,

)
async{

if(

_processingIds.contains(
transaction.id,
)

){

return;

}

_processingIds.add(
transaction.id,
);

try{

//////////////////////////////////////////////////
// FUTURE:
// CLOUD API
//////////////////////////////////////////////////

await Future.delayed(

const Duration(
milliseconds:500,
),

);

await OfflineQueueService
.markCompleted(

transaction.id,

);

debugPrint(

'SYNCED: '

'${transaction.transactionId}',

);

}catch(e){

await OfflineQueueService
.markFailed(
transaction.id,
);

debugPrint(

'SYNC FAILED: $e',

);

}finally{

_processingIds.remove(
transaction.id,
);

}

}

//////////////////////////////////////////////////
// MANUAL
//////////////////////////////////////////////////

static Future<void>
syncNow()
async{

await processQueue();

}

}