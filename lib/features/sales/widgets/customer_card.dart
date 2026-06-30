import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// THEME
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

class CustomerCard
extends StatelessWidget {

  final String name;
  final String phone;

  final VoidCallback
  onTap;

  const CustomerCard({

    super.key,

    required this.name,
    required this.phone,
    required this.onTap,

  });

//////////////////////////////////////////////////
// AVATAR LETTER
//////////////////////////////////////////////////

String get initial{

if(
name.trim().isEmpty
){

return '?';

}

return

name
.trim()
.substring(
0,
1,
)
.toUpperCase();

}

//////////////////////////////////////////////////
// BUILD
//////////////////////////////////////////////////

@override
Widget build(
BuildContext context,
){

return InkWell(

borderRadius:

BorderRadius.circular(
12,
),

onTap:
onTap,

child:

Container(

padding:

const EdgeInsets.all(
14,
),

decoration:

BoxDecoration(

color:
Colors.white,

borderRadius:

BorderRadius.circular(
12,
),

border:

Border.all(

color:
Colors.grey.shade200,

),

),

child:

Row(

children:[

//////////////////////////////////////////////////
// AVATAR
//////////////////////////////////////////////////

CircleAvatar(

radius:22,

backgroundColor:

AppColors.primary
.withValues(
alpha:
0.1,
),

child:

Text(

initial,

style:

const TextStyle(

fontWeight:
FontWeight.bold,

color:
AppColors.primary,

fontSize:16,

),

),

),

const SizedBox(
width:12,
),

//////////////////////////////////////////////////
// CUSTOMER INFO
//////////////////////////////////////////////////

Expanded(

child:

Column(

crossAxisAlignment:
CrossAxisAlignment.start,

children:[

Text(

name.isEmpty
?
'Walk-in Customer'
:
name,

maxLines:1,

overflow:
TextOverflow.ellipsis,

style:

const TextStyle(

fontSize:15,

fontWeight:
FontWeight.w600,

),

),

const SizedBox(
height:4,
),

Text(

phone.isEmpty
?
'No phone number'
:
phone,

maxLines:1,

overflow:
TextOverflow.ellipsis,

style:

TextStyle(

fontSize:13,

color:
Colors.grey.shade600,

),

),

]

),

),

//////////////////////////////////////////////////
// TRAILING
//////////////////////////////////////////////////

Icon(

Icons.chevron_right,

size:20,

color:
Colors.grey.shade500,

)

],

),

),

);

}

}