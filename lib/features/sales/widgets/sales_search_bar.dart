import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// THEME
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

class SalesSearchBar
extends StatelessWidget {

  final TextEditingController
  controller;

  final Function(String)
  onChanged;

  final VoidCallback
  onScan;

  const SalesSearchBar({

    super.key,

    required this.controller,

    required this.onChanged,

    required this.onScan,

  });

//////////////////////////////////////////////////
// BORDER
//////////////////////////////////////////////////

InputBorder border(
BuildContext context, {

Color? color,

}){

return OutlineInputBorder(

borderRadius:

BorderRadius.circular(
12,
),

borderSide:

BorderSide(

color:

color
??

Colors.grey.shade300,

width:1,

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

height:54,

child:

TextField(

controller:
controller,

onChanged:
onChanged,

autofocus:true,

textInputAction:
TextInputAction.search,

style:

const TextStyle(

fontSize:15,

fontWeight:
FontWeight.w500,

),

decoration:

InputDecoration(

//////////////////////////////////////////////////
// HINT
//////////////////////////////////////////////////

hintText:
'Search product or scan barcode',

hintStyle:

TextStyle(

color:
Colors.grey.shade500,

fontSize:14,

),

//////////////////////////////////////////////////
// SEARCH ICON
//////////////////////////////////////////////////

prefixIcon:

const Icon(

Icons.search,

size:20,

),

//////////////////////////////////////////////////
// CLEAR BUTTON
//////////////////////////////////////////////////

suffixIcon:

Row(

mainAxisSize:
MainAxisSize.min,

children:[

if(
controller.text
.isNotEmpty
)

IconButton(

onPressed:(){

controller.clear();

onChanged('');

},

icon:

const Icon(
Icons.close,
size:18,
),

),

Container(

width:1,

height:22,

color:
Colors.grey.shade300,

),

IconButton(

onPressed:
onScan,

icon:

const Icon(

Icons.qr_code_scanner,

size:20,

),

),

],

),

//////////////////////////////////////////////////
// STYLE
//////////////////////////////////////////////////

filled:true,

fillColor:
Colors.white,

contentPadding:

const EdgeInsets.symmetric(

horizontal:14,
vertical:12,

),

enabledBorder:

border(
context,
),

focusedBorder:

border(

context,

color:
AppColors.primary,

),

errorBorder:

border(

context,

color:
Colors.red,

),

focusedErrorBorder:

border(

context,

color:
Colors.red,

),

),

),

);

}

}