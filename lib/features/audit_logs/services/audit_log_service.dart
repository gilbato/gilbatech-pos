import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

//////////////////////////////////////////////////
// MODEL
//////////////////////////////////////////////////

import '../models/audit_log_model.dart';

class AuditLogService {

AuditLogService._();

//////////////////////////////////////////////////
// CONSTANTS
//////////////////////////////////////////////////

static const String
boxName='auditLogsBox';

static const Uuid
uuid=Uuid();

static Box<Map>?
_cachedBox;

//////////////////////////////////////////////////
// CACHE
//////////////////////////////////////////////////

static final Set<String>
_recentLogs={};

//////////////////////////////////////////////////
// OPEN BOX
//////////////////////////////////////////////////

static Future<Box<Map>>
openBox()
async{

if(

_cachedBox!=null

&&

_cachedBox!.isOpen

){

return _cachedBox!;

}

if(

!Hive.isBoxOpen(
boxName,
)

){

_cachedBox=

await Hive.openBox<Map>(
boxName,
);

}else{

_cachedBox=

Hive.box<Map>(
boxName,
);

}

return _cachedBox!;

}

//////////////////////////////////////////////////
// LOG ACTION
//////////////////////////////////////////////////

static Future<void>
logAction({

required String userId,

required String userName,

required String userRole,

required String action,

required String module,

required String description,

String entityType='',

String entityId='',

String entityName='',

String severity='info',

String referenceId='',

String category='',

bool requiresAttention=
false,

String deviceId=
'unknown-device',

String ipAddress=
'0.0.0.0',

String transactionStatus=
'completed',

Map<String,dynamic>
metadata=
const {},

}) async {

try{

//////////////////////////////////////////////////
// DUPLICATE
//////////////////////////////////////////////////

final duplicateKey=

'$action'
'-$entityId'
'-$referenceId';

if(

_recentLogs.contains(
duplicateKey,
)

){

return;

}

_recentLogs.add(
duplicateKey,
);

final box=
await openBox();

//////////////////////////////////////////////////
// CREATE
//////////////////////////////////////////////////

final log=

AuditLogModel(

id:
uuid.v4(),

userId:
userId,

userName:
userName,

userRole:
userRole,

action:
action,

module:
module,

description:
description,

entityType:
entityType,

entityId:
entityId,

entityName:
entityName,

referenceId:
referenceId,

severity:
severity,

category:

category.isEmpty

?

module

:

category,

requiresAttention:

requiresAttention

||

severity
==
'critical',

metadata:
metadata,

deviceId:
deviceId,

ipAddress:
ipAddress,

transactionStatus:
transactionStatus,

createdAt:
DateTime.now(),

updatedAt:
null,

);

await box.put(

log.id,

log.toMap(),

);

//////////////////////////////////////////////////
// FLUSH PERIODICALLY
//////////////////////////////////////////////////

if(
box.length
%
20
==
0
){

await box.flush();

}

//////////////////////////////////////////////////
// LIMIT GROWTH
//////////////////////////////////////////////////

await trimLogs();

}catch(e){

debugPrint(

'[AUDIT ERROR] $e',

);

}

}

//////////////////////////////////////////////////
// SYSTEM
//////////////////////////////////////////////////

static Future<void>
logSystemEvent({

required String action,

required String description,

Map<String,dynamic>
metadata=
const {},

String severity=
'info',

}) async {

await logAction(

userId:
'SYSTEM',

userName:
'System',

userRole:
'system',

action:
action,

module:
'system',

description:
description,

severity:
severity,

metadata:
metadata,

);

}

//////////////////////////////////////////////////
// REFUND
//////////////////////////////////////////////////

static Future<void>
logRefund({

required String refundId,

required String userId,

String userName=
'System',

String userRole=
'system',

}) async {

await logAction(

userId:
userId,

userName:
userName,

userRole:
userRole,

action:
'REFUND',

module:
'refund',

description:
'Refund processed',

entityType:
'refund',

entityId:
refundId,

severity:
'warning',

);

}

//////////////////////////////////////////////////
// SHIFT
//////////////////////////////////////////////////

static Future<void>
logShift({

required String userId,

required String userName,

required bool opening,

required double cash,

}) async {

await logAction(

userId:
userId,

userName:
userName,

userRole:
'cashier',

action:

opening

?

'SHIFT_OPEN'

:

'SHIFT_CLOSE',

module:
'shift',

description:

opening

?

'Shift opened'

:

'Shift closed',

metadata:{

'cash':
cash,

},

);

}

//////////////////////////////////////////////////
// GET LOGS
//////////////////////////////////////////////////

static Future<
List<AuditLogModel>
>

getLogs()
async{

try{

final box=
await openBox();

final logs=

box.values

.map(

(e)=>

AuditLogModel
.fromMap(

Map<dynamic,dynamic>
.from(e),

),

)

.toList();

logs.sort(

(a,b)=>

b.createdAt
.compareTo(
a.createdAt,
),

);

return logs;

}catch(e){

debugPrint(
e.toString(),
);

return [];

}

}

//////////////////////////////////////////////////
// RECENT
//////////////////////////////////////////////////

static Future<
List<AuditLogModel>
>

getRecentLogs({

int limit=10,

}) async {

final logs=

await getLogs();

return logs
.take(limit)
.toList();

}

//////////////////////////////////////////////////
// COUNT
//////////////////////////////////////////////////

static Future<int>
getLogCount()
async{

final box=
await openBox();

return box.length;

}

//////////////////////////////////////////////////
// TRIM
//////////////////////////////////////////////////

static Future<void>
trimLogs({

int maxLogs=5000,

}) async {

final box=
await openBox();

if(
box.length
<=
maxLogs
){
return;
}

final logs=

await getLogs();

final remove=

logs.skip(
maxLogs,
);

for(
final log
in remove
){

await box.delete(
log.id,
);

}

}

//////////////////////////////////////////////////
// CLEAR
//////////////////////////////////////////////////

static Future<void>
clearLogs()
async{

final box=
await openBox();

await box.clear();

_recentLogs.clear();

}

}