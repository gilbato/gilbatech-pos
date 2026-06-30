import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/models/user_model.dart';
import '../../auth/models/user_role.dart';
import '../../auth/services/auth_service.dart';

class UserManagementScreen extends StatefulWidget {

  const UserManagementScreen({
    super.key,
  });

  @override
  State<UserManagementScreen> createState() =>
      _UserManagementScreenState();

}

class _UserManagementScreenState
    extends State<UserManagementScreen> {

//////////////////////////////////////////////////
// STATE
//////////////////////////////////////////////////

List<UserModel> users=[];

bool isLoading=true;

//////////////////////////////////////////////////
// INIT
//////////////////////////////////////////////////

@override
void initState(){

super.initState();

loadUsers();

}

//////////////////////////////////////////////////
// LOAD USERS
//////////////////////////////////////////////////

Future<void> loadUsers() async {

try{

final loaded=
await AuthService.getUsers();

if(!mounted){
return;
}

setState((){

users=loaded;

isLoading=false;

});

}catch(_){

if(!mounted){
return;
}

setState((){

isLoading=false;

});

}

}

//////////////////////////////////////////////////
// ROLE COLOR
//////////////////////////////////////////////////

Color roleColor(
UserRole role,
){

switch(role){

case UserRole.owner:
return Colors.red;

case UserRole.manager:
return Colors.orange;

case UserRole.cashier:
return AppColors.primary;

}

}

//////////////////////////////////////////////////
// INPUT
//////////////////////////////////////////////////

Widget input({

required TextEditingController controller,

required String label,

bool obscure=false,

}){

return TextField(

controller:controller,

obscureText:obscure,

decoration:InputDecoration(

labelText:label,

filled:true,

fillColor:
Colors.white,

border:

OutlineInputBorder(

borderRadius:
BorderRadius.circular(
12,
),

),

),

);

}

//////////////////////////////////////////////////
// CREATE USER
//////////////////////////////////////////////////

Future<void>
createUserDialog()
async {

final fullName=
TextEditingController();

final username=
TextEditingController();

final password=
TextEditingController();

final pin=
TextEditingController();

UserRole role=
UserRole.cashier;

await showDialog(

context:context,

builder:(dialogContext){

final navigator=

Navigator.of(
dialogContext,
);

return StatefulBuilder(

builder:(context,setDialogState){

return AlertDialog(

title:

const Text(
'Create User',
),

content:

SingleChildScrollView(

child:

Column(

mainAxisSize:
MainAxisSize.min,

children:[

input(
controller:fullName,
label:'Full Name',
),

const SizedBox(
height:10,
),

input(
controller:username,
label:'Username',
),

const SizedBox(
height:10,
),

input(
controller:password,
label:'Password',
obscure:true,
),

const SizedBox(
height:10,
),

input(
controller:pin,
label:'PIN',
),

const SizedBox(
height:10,
),

DropdownButtonFormField<UserRole>(

initialValue:
role,

items:

UserRole.values
.map(

(role){

return DropdownMenuItem(

value:role,

child:
Text(
role.name,
),

);

},

)

.toList(),

onChanged:(value){

if(value==null){
return;
}

setDialogState((){

role=value;

});

},

),

],

),

),

actions:[

ElevatedButton(

onPressed:() async {

final user=

UserModel(

id:
const Uuid().v4(),

fullName:
fullName.text,

username:
username.text,

password:
password.text,

pin:
pin.text,

fingerprintEnabled:false,

failedAttempts:0,

accountLocked:false,

lockedUntil:null,

role:role,

permissions:[
role.name,
],

canApproveCredit:
role!=UserRole.cashier,

canApproveRefunds:
role!=UserRole.cashier,

canVoidSales:
role!=UserRole.cashier,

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

await AuthService
.createUser(
user,
);

await loadUsers();

if(!mounted){
return;
}

navigator.pop();

},

child:

const Text(
'Save',
),

),

],

);

},

);

},

);

}

//////////////////////////////////////////////////
// RESET PASSWORD
//////////////////////////////////////////////////

Future<void>
resetPassword(
UserModel user,
)
async {

final controller=
TextEditingController();

await showDialog(

context:context,

builder:(dialogContext){

final navigator=

Navigator.of(
dialogContext,
);

return AlertDialog(

title:

const Text(
'Reset Password',
),

content:

input(

controller:
controller,

label:
'Password',

obscure:true,

),

actions:[

ElevatedButton(

onPressed:() async {

await AuthService
.updateUser(

user.copyWith(

password:
controller.text,

),

);

await loadUsers();

if(!mounted){
return;
}

navigator.pop();

},

child:

const Text(
'Save',
),

),

],

);

},

);

}

//////////////////////////////////////////////////
// RESET PIN
//////////////////////////////////////////////////

Future<void>
resetPin(
UserModel user,
)
async {

final controller=
TextEditingController();

await showDialog(

context:context,

builder:(dialogContext){

final navigator=

Navigator.of(
dialogContext,
);

return AlertDialog(

title:

const Text(
'Reset PIN',
),

content:

input(

controller:
controller,

label:'PIN',

),

actions:[

ElevatedButton(

onPressed:() async {

await AuthService
.updateUser(

user.copyWith(

pin:
controller.text,

),

);

await loadUsers();

if(!mounted){
return;
}

navigator.pop();

},

child:

const Text(
'Save',
),

),

],

);

},

);

}

//////////////////////////////////////////////////
// USER CARD
//////////////////////////////////////////////////

Widget userCard(
UserModel user,
){

return Card(

child:

ListTile(

leading:

CircleAvatar(

backgroundColor:
roleColor(
user.role,
),

child:

Text(

user.fullName[0]
.toUpperCase(),

),

),

title:
Text(
user.fullName,
),

subtitle:

Text(
user.role.name,
),

trailing:

PopupMenuButton(

onSelected:
(value) async {

switch(value){

case 'pin':

await resetPin(
user,
);

break;

case 'password':

await resetPassword(
user,
);

break;

case 'toggle':

await AuthService
.updateUser(

user.copyWith(

isActive:
!user.isActive,

),

);

await loadUsers();

break;

case 'delete':

await AuthService
.deleteUser(
user.id,
);

await loadUsers();

break;

}

},

itemBuilder:(_)=>[

const PopupMenuItem(
value:'pin',
child:Text(
'Reset PIN',
),
),

const PopupMenuItem(
value:'password',
child:Text(
'Reset Password',
),
),

PopupMenuItem(
value:'toggle',
child:Text(

user.isActive
?
'Disable User'
:
'Enable User',

),
),

const PopupMenuItem(
value:'delete',
child:Text(
'Delete User',
),
),

],

),

),

);

}

//////////////////////////////////////////////////
// BUILD
//////////////////////////////////////////////////

@override
Widget build(
BuildContext context,
){

return Scaffold(

backgroundColor:
AppColors.background,

appBar:

AppBar(

title:

const Text(
'User Management',
),

),

floatingActionButton:

FloatingActionButton(

backgroundColor:
AppColors.primary,

onPressed:
createUserDialog,

child:

const Icon(
Icons.add,
),

),

body:

isLoading

?

const Center(
child:
CircularProgressIndicator(),
)

:

ListView.builder(

padding:
const EdgeInsets.all(
12,
),

itemCount:
users.length,

itemBuilder:
(
context,
index,
){

return userCard(
users[index],
);

},

),

);

}

}