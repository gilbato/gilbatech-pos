import 'package:flutter/foundation.dart';

//////////////////////////////////////////////////
// INVENTORY
//////////////////////////////////////////////////

import '../../inventory/services/inventory_transaction_service.dart';

//////////////////////////////////////////////////
// QUEUE
//////////////////////////////////////////////////

import 'offline_queue_service.dart';

class RecoveryService {

RecoveryService._();

//////////////////////////////////////////////////
// RECOVER
//////////////////////////////////////////////////

static Future<void>
repairPendingTransactions()
async{

try{

final transactions=

await OfflineQueueService
.getPending();

for(
final item
in transactions
){

try{

if(

item.module
==

'inventory'

){

await InventoryTransactionService
.repairInventoryTransaction(

item.payload[
'transaction'
],

);

}

}catch(e){

debugPrint(
'RECOVERY ITEM ERROR: $e',
);

}

}

}catch(e){

debugPrint(
'RECOVERY ERROR: $e',
);

}

}

}