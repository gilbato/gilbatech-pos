import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// THEME
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

import 'business_settings_screen.dart';
import 'currency_settings_screen.dart';
import 'receipt_settings_screen.dart';
import 'security_settings_screen.dart';
import 'user_management_screen.dart';

//////////////////////////////////////////////////
// LICENSE
//////////////////////////////////////////////////

import '../../../core/license/screens/activation_screen.dart';

class SettingsScreen extends StatelessWidget {

  const SettingsScreen({
    super.key,
  });

//////////////////////////////////////////////////
// OPEN SCREEN
//////////////////////////////////////////////////

Future<void> openScreen({

required BuildContext context,
required Widget screen,

}) async {

final result =
await Navigator.push<bool>(

context,

MaterialPageRoute(
builder: (_) => screen,
),
);

//////////////////////////////////////////////////
// REFRESH PARENT IF SETTINGS CHANGED
//////////////////////////////////////////////////

if(
result == true &&
context.mounted
){

Navigator.pop(
context,
true,
);

}

}

//////////////////////////////////////////////////
// SETTINGS CARD
//////////////////////////////////////////////////

Widget buildSettingsCard({

required BuildContext context,
required IconData icon,
required String title,
required String subtitle,
required VoidCallback onTap,

}) {

return Material(

color: Colors.transparent,

child: InkWell(

onTap: onTap,

borderRadius:
BorderRadius.circular(
24,
),

child: Container(

margin:
const EdgeInsets.only(
bottom:18,
),

padding:
const EdgeInsets.all(
18,
),

decoration:
BoxDecoration(

color: Colors.white,

borderRadius:
BorderRadius.circular(
24,
),

boxShadow:[

BoxShadow(

color:
Colors.black.withValues(
alpha:0.04,
),

blurRadius:12,

offset:
const Offset(
0,
5,
),

),

],

),

child: Row(

children:[

//////////////////////////////////////////////////
// ICON
//////////////////////////////////////////////////

Container(

width:70,
height:70,

decoration:
BoxDecoration(

color:
AppColors.primary
.withValues(
alpha:0.08,
),

borderRadius:
BorderRadius.circular(
18,
),

),

child: Icon(

icon,

color:
AppColors.primary,

size:34,

),

),

const SizedBox(
width:16,
),

//////////////////////////////////////////////////
// TEXT
//////////////////////////////////////////////////

Expanded(

child: Column(

crossAxisAlignment:
CrossAxisAlignment.start,

children:[

Text(

title,

style:
const TextStyle(

fontSize:16,

fontWeight:
FontWeight.bold,

),

),

const SizedBox(
height:6,
),

Text(

subtitle,

maxLines:2,

overflow:
TextOverflow.ellipsis,

style:
TextStyle(

fontSize:13,

color:
Colors.grey.shade600,

),

),

],

),

),

//////////////////////////////////////////////////
// ARROW
//////////////////////////////////////////////////

const Icon(

Icons.chevron_right_rounded,

),

],

),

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

appBar: AppBar(

elevation:0,

centerTitle:true,

backgroundColor:
AppColors.primary,

title:
const Text(
'Settings',
),

),

body: SafeArea(

child:
SingleChildScrollView(

physics:
const BouncingScrollPhysics(),

padding:
const EdgeInsets.all(
20,
),

child: Column(

children:[

buildSettingsCard(

context:context,

icon:
Icons.storefront,

title:
'Business Settings',

subtitle:
'Shop name, logo and address',

onTap:
()=>openScreen(

context:
context,

screen:
const BusinessSettingsScreen(),

),

),

buildSettingsCard(

context:context,

icon:
Icons.people,

title:
'User Management',

subtitle:
'Owner, managers and cashiers',

onTap:
()=>openScreen(

context:context,

screen:
const UserManagementScreen(),

),

),

buildSettingsCard(

context:context,

icon:
Icons.currency_exchange,

title:
'Currency Settings',

subtitle:
'All African currencies',

onTap:
()=>openScreen(

context:context,

screen:
const CurrencySettingsScreen(),

),

),

buildSettingsCard(

context:context,

icon:
Icons.security,

title:
'Security Settings',

subtitle:
'Fingerprint and approvals',

onTap:
()=>openScreen(

context:context,

screen:
const SecuritySettingsScreen(),

),

),

buildSettingsCard(

context:context,

icon:
Icons.receipt_long,

title:
'Receipt Settings',

subtitle:
'WhatsApp and printing',

onTap:
()=>openScreen(

context:context,

screen:
const ReceiptSettingsScreen(),

),

),

buildSettingsCard(

context:context,

icon:
Icons.verified_user,

title:
'License & Activation',

subtitle:
'Premium activation details',

onTap:
()=>openScreen(

context:context,

screen:
const ActivationScreen(),

),

),

const SizedBox(
height:30,
),

],

),

),

),

);

}
}