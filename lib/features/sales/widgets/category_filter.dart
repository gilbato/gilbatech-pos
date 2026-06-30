import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// THEME
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

class CategoryFilter
extends StatelessWidget {

  final String selected;

  final Function(String)
  onChanged;

  const CategoryFilter({

    super.key,

    required this.selected,
    required this.onChanged,

  });

//////////////////////////////////////////////////
// CATEGORIES
//////////////////////////////////////////////////

static const List<String>
categories=[

'All',
'Food',
'Drinks',
'Electronics',
'Clothes',
'Services',

];

//////////////////////////////////////////////////
// CHIP
//////////////////////////////////////////////////

Widget chip(
String category,
){

final active=

selected
==
category;

return Padding(

padding:

const EdgeInsets.only(
right:8,
),

child:

AnimatedContainer(

duration:

const Duration(
milliseconds:200,
),

child:

Material(

color:

active

?

AppColors.primary

:

Colors.white,

borderRadius:

BorderRadius.circular(
10,
),

child:

InkWell(

borderRadius:

BorderRadius.circular(
10,
),

onTap:(){

onChanged(
category,
);

},

child:

Container(

padding:

const EdgeInsets.symmetric(

horizontal:18,
vertical:10,

),

decoration:

BoxDecoration(

borderRadius:

BorderRadius.circular(
10,
),

border:

Border.all(

color:

active

?

AppColors.primary

:

Colors.grey.shade300,

),

),

child:

Text(

category,

style:

TextStyle(

fontSize:14,

fontWeight:
FontWeight.w600,

color:

active

?

Colors.white

:

Colors.black87,

),

),

),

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

return SizedBox(

height:48,

child:

ListView.builder(

scrollDirection:
Axis.horizontal,

padding:
EdgeInsets.zero,

physics:

const BouncingScrollPhysics(),

itemCount:
categories.length,

itemBuilder:
(
context,
index,
){

return chip(

categories[
index
],

);

},

),

);

}

}