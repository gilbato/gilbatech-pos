import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';
//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/user_model.dart';
import '../models/user_role.dart';

//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////

import '../../audit_logs/services/audit_log_service.dart';

class AuthService {

AuthService._();

//////////////////////////////////////////////////
// BOXES
//////////////////////////////////////////////////

static const String usersBox=
'usersBox';

static const String sessionBox=
'sessionBox';

//////////////////////////////////////////////////
// UUID
//////////////////////////////////////////////////

static const Uuid uuid=
Uuid();

//////////////////////////////////////////////////
// OPEN BOX
//////////////////////////////////////////////////

static Future<Box>
openUsersBox() async {

if(
!Hive.isBoxOpen(
usersBox,
)
){

return await Hive.openBox(
usersBox,
);

}

return Hive.box(
usersBox,
);

}

static Future<Box>
openSessionBox() async {

if(
!Hive.isBoxOpen(
sessionBox,
)
){

return await Hive.openBox(
sessionBox,
);

}

return Hive.box(
sessionBox,
);

}

//////////////////////////////////////////////////
// DEFAULT OWNER
//////////////////////////////////////////////////

static Future<void>
initializeDefaultAdmin()
async{

final users=
await getUsers();

if(
users.isNotEmpty
){
return;
}

final owner=

UserModel(

id:
uuid.v4(),

fullName:
'System Administrator',

username:
'admin',

password:
'admin123',

pin:
'1234',

fingerprintEnabled:
true,

failedAttempts:0,

accountLocked:false,

lockedUntil:null,

role:
UserRole.owner,

permissions:[

'ALL',

],

canApproveCredit:true,

canApproveRefunds:true,

canVoidSales:true,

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

await createUser(
owner,
);

}

//////////////////////////////////////////////////
// CREATE USER
//////////////////////////////////////////////////

static Future<bool>
createUser(
UserModel user,
)
async{

final box=
await openUsersBox();

final exists=

box.values.any(

(e){

final existing=

UserModel.fromMap(
e,
);

return

existing.username
.toLowerCase()

==

user.username
.toLowerCase();

},

);

if(
exists
){
return false;
}

await box.put(
user.id,
user.toMap(),
);

await AuditLogService
.logAction(

userId:
user.id,

userName:
user.fullName,

userRole:
user.role.name,

action:
'CREATE_USER',

module:
'auth',

description:
user.username,

);

return true;

}

//////////////////////////////////////////////////
// USERS
//////////////////////////////////////////////////

static Future<List<UserModel>>
getUsers()
async{

final box=
await openUsersBox();

final users=

box.values

.map(

(e)=>

UserModel.fromMap(
e,
),

)

.toList();

users.sort(

(a,b)=>

a.fullName
.compareTo(
b.fullName,
),

);

return users;

}

//////////////////////////////////////////////////
// ACTIVE USERS
//////////////////////////////////////////////////

static Future<List<UserModel>>
getActiveUsers()
async{

final users=
await getUsers();

return users.where(

(e)=>

e.isActive,

).toList();

}

//////////////////////////////////////////////////
// LOGIN
//////////////////////////////////////////////////

static Future<UserModel?>
login({

required String username,

required String password,

})
async{

final users=

await getActiveUsers();

try{

final user=

users.firstWhere(

(user){

return

user.username
.trim()
.toLowerCase()

==

username
.trim()
.toLowerCase();

},

);

//////////////////////////////////////////////////
// ACCOUNT LOCK
//////////////////////////////////////////////////

if(
user.accountLocked
){

if(

user.lockedUntil !=
null

&&

DateTime.now()
.isBefore(

user.lockedUntil!,

)

){

throw Exception(
'Account locked',
);

}

}

//////////////////////////////////////////////////
// PASSWORD
//////////////////////////////////////////////////

if(
user.password
!=
password
){

final attempts=

user.failedAttempts
+1;

final updated=

user.copyWith(

failedAttempts:
attempts,

accountLocked:
attempts>=5,

lockedUntil:

attempts>=5

?

DateTime.now()
.add(

const Duration(
minutes:15,
),

)

:

null,

);

await updateUser(
updated,
);

throw Exception(
'Invalid credentials',
);

}

//////////////////////////////////////////////////
// SUCCESS
//////////////////////////////////////////////////

final updated=

user.copyWith(

failedAttempts:0,

accountLocked:false,

lockedUntil:null,

lastLogin:
DateTime.now(),

);

await updateUser(
updated);

await saveSession(
updated,
);

await AuditLogService
.logAction(

userId:
updated.id,

userName:
updated.fullName,

userRole:
updated.role.name,

action:
'LOGIN',

module:
'auth',

description:
'User login',

);

return updated;

}catch(e){

return null;

}

}

//////////////////////////////////////////////////
// PIN LOGIN
//////////////////////////////////////////////////

static Future<UserModel?>
loginWithPin({

required String pin,

})
async{

final users=

await getActiveUsers();

try{

final user=

users.firstWhere(

(e)=>

e.pin == pin,

);

await saveSession(
user,
);

return user;

}catch(_){

return null;

}

}

//////////////////////////////////////////////////
// SAVE SESSION
//////////////////////////////////////////////////

static Future<void>
saveSession(
UserModel user,
)
async{

final box=

await openSessionBox();

await box.put(

'currentUser',

user.toMap(),

);

}

//////////////////////////////////////////////////
// CURRENT USER
//////////////////////////////////////////////////

static Future<UserModel?>
getCurrentUser()
async{

final box=

await openSessionBox();

final data=

box.get(
'currentUser',
);

if(
data==null
){
return null;
}

return UserModel
.fromMap(
data,
);

}

//////////////////////////////////////////////////
// SESSION
//////////////////////////////////////////////////

static Future<bool>
hasActiveSession()
async{

return

await getCurrentUser()

!= null;

}

//////////////////////////////////////////////////
// MANAGER APPROVAL PIN
//////////////////////////////////////////////////

static Future<bool>
validateManagerPin(
  String pin,
) async {

  final users =
      await getActiveUsers();

  try {

    users.firstWhere(

      (user) =>

          (
            user.role ==
                UserRole.owner ||

            user.role ==
                UserRole.manager
          )

          &&

          user.pin.trim() ==
              pin.trim(),

    );

    return true;

  } catch (_) {

    return false;

  }

}
//////////////////////////////////////////////////
// UPDATE USER
//////////////////////////////////////////////////

static Future<bool>
updateUser(
UserModel user,
)
async{

final box=

await openUsersBox();

await box.put(

user.id,

user.toMap(),

);

return true;

}

//////////////////////////////////////////////////
// LOGOUT
//////////////////////////////////////////////////

static Future<void> logout() async {

try {


final box =
    await openSessionBox();

await box.delete(
  'currentUser',
);

await box.flush();

await AuditLogService
    .logSystemEvent(
  action: 'LOGOUT',
  description:
      'User logged out',
);


} catch (e) {


debugPrint(
  '[Auth Logout] $e',
);


}

}


//////////////////////////////////////////////////
// DELETE USER
//////////////////////////////////////////////////

static Future<bool>
deleteUser(
String id,
)
async{

final box=
await openUsersBox();

final data=

box.get(id);

if(
data==null
){
return false;
}

final user=

UserModel.fromMap(
data,
);

if(
user.role==
UserRole.owner
){

return false;

}

await box.delete(
id,
);

return true;

}

}