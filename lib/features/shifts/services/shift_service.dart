import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/shift_model.dart';

//////////////////////////////////////////////////
// AUTH
//////////////////////////////////////////////////

import '../../auth/models/user_model.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/models/dashboard_summary_model.dart';

//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////

import '../../audit_logs/services/audit_log_service.dart';

class ShiftService {

ShiftService._();

//////////////////////////////////////////////////
// CONSTANTS
//////////////////////////////////////////////////

static const String boxName=
'shiftsBox';

static const Uuid uuid=
Uuid();

//////////////////////////////////////////////////
// OPEN BOX
//////////////////////////////////////////////////

static Future<Box>
openBox()
async{

if(
!Hive.isBoxOpen(
boxName,
)
){

return await Hive.openBox(
boxName,
);

}

return Hive.box(
boxName,
);

}

//////////////////////////////////////////////////
// OPEN SHIFT
//////////////////////////////////////////////////

static Future<ShiftModel>
openShift({

required UserModel user,

required double openingCash,

}) async {

final active=

await getOpenShift(
user.id,
);

if(
active != null
){

throw Exception(
'Shift already opened',
);

}

final shift=

ShiftModel(

id:
uuid.v4(),

userId:
user.id,

userName:
user.fullName,

openingCash:
openingCash,

openedAt:
DateTime.now(),

expectedCash:
openingCash,

actualCash:
0,

variance:
0,

closedAt:
null,

cashSales:
0,

mobileSales:
0,

bankSales:
0,

cardSales:
0,

totalSales:
0,

isOpen:true,

);

final box=
await openBox();

await box.put(
shift.id,
shift.toMap(),
);

await AuditLogService
.logShift(

userId:
user.id,

userName:
user.fullName,

opening:true,

cash:
openingCash,

);

return shift;

}

//////////////////////////////////////////////////
// CLOSE SHIFT
//////////////////////////////////////////////////

static Future<ShiftModel>
closeShift({

required UserModel user,

required DashboardSummaryModel dashboard,

required double actualCash,

}) async {

final shift=

await getOpenShift(
user.id,
);

if(
shift==null
){

throw Exception(
'No open shift',
);

}

final expected=

shift.openingCash +

dashboard.todayCash;

final variance=

actualCash -
expected;

final updated=

shift.copyWith(

expectedCash:
expected,

actualCash:
actualCash,

variance:
variance,

closedAt:
DateTime.now(),

isOpen:false,

);

final box=
await openBox();

await box.put(

updated.id,

updated.toMap(),

);

await AuditLogService
.logShift(

userId:
user.id,

userName:
user.fullName,

opening:false,

cash:
actualCash,

);

if(
variance.abs()>0
){

await AuditLogService
.logAction(

userId:
user.id,

userName:
user.fullName,

userRole:
user.role.name,

action:
'SHIFT_VARIANCE',

module:
'shift',

description:

'Variance: '
'$variance',

severity:

variance.abs()>50000

?

'critical'

:

'warning',

);

}

return updated;

}

//////////////////////////////////////////////////
// CURRENT SHIFT
//////////////////////////////////////////////////

static Future<ShiftModel?>
getOpenShift(
String userId,
)
async{

final shifts=

await getShifts();

try{

return shifts.firstWhere(

(e)=>

e.userId ==
userId

&&

e.isOpen,

);

}catch(_){

return null;

}

}

//////////////////////////////////////////////////
// GET SHIFTS
//////////////////////////////////////////////////

static Future<
List<ShiftModel>>
getShifts()
async{

final box=
await openBox();

final shifts=

box.values

.map(

(e)=>

ShiftModel.fromMap(
e,
),

)

.toList();

shifts.sort(

(a,b)=>

b.openedAt
.compareTo(
a.openedAt,
),

);

return shifts;

}

//////////////////////////////////////////////////
// TODAY SHIFTS
//////////////////////////////////////////////////

static Future<
List<ShiftModel>>
getTodayShifts()
async{

final shifts=
await getShifts();

final today=
DateTime.now();

return shifts.where(

(e){

return

e.openedAt.year==
today.year

&&

e.openedAt.month==
today.month

&&

e.openedAt.day==
today.day;

},

).toList();

}

//////////////////////////////////////////////////
// TOTAL CASH
//////////////////////////////////////////////////

static Future<double>
getTodayCash()
async{

final shifts=

await getTodayShifts();

double total=0;

for(
final shift
in shifts
){

total +=
shift.actualCash;

}

return total;

}

}