import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// THEME
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

class BarcodeSearchWidget
extends StatefulWidget {

//////////////////////////////////////////////////
// CALLBACKS
//////////////////////////////////////////////////

final Function(
String barcode,
)? onSearch;

final VoidCallback?
onScan;

//////////////////////////////////////////////////
// CONSTRUCTOR
//////////////////////////////////////////////////

const BarcodeSearchWidget({

super.key,

this.onSearch,
this.onScan,

});

@override
State<BarcodeSearchWidget>
createState()=>

_BarcodeSearchWidgetState();

}

class _BarcodeSearchWidgetState
extends State<
BarcodeSearchWidget>{

//////////////////////////////////////////////////
// CONTROLLER
//////////////////////////////////////////////////

final TextEditingController
controller=

TextEditingController();

final FocusNode
focusNode=

FocusNode();

//////////////////////////////////////////////////
// SEARCH
//////////////////////////////////////////////////

void search(){

final barcode=

controller.text
.trim();

if(
barcode.isEmpty
){
return;
}

widget.onSearch
?.call(
barcode,
);

}

//////////////////////////////////////////////////
// CLEAR
//////////////////////////////////////////////////

void clear(){

controller.clear();

setState((){});

focusNode.requestFocus();

}

//////////////////////////////////////////////////
// DISPOSE
//////////////////////////////////////////////////

@override
void dispose(){

controller.dispose();

focusNode.dispose();

super.dispose();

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

focusNode:
focusNode,

autofocus:true,

textInputAction:
TextInputAction.search,

onSubmitted:(_){

search();

},

onChanged:(_){

setState((){});

},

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
'Search or scan barcode',

hintStyle:

TextStyle(

fontSize:14,

color:
Colors.grey.shade500,

),

//////////////////////////////////////////////////
// PREFIX
//////////////////////////////////////////////////

prefixIcon:

const Icon(

Icons.search,

size:20,

),

//////////////////////////////////////////////////
// SUFFIX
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

onPressed:
clear,

icon:

const Icon(
Icons.close,
size:18,
),

),

Container(

height:22,
width:1,

color:
Colors.grey.shade300,

),

IconButton(

onPressed:
widget.onScan,

icon:

const Icon(

Icons.qr_code_scanner,

size:20,

),

),

const SizedBox(
width:4,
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

OutlineInputBorder(

borderRadius:

BorderRadius.circular(
12,
),

borderSide:

BorderSide(

color:
Colors.grey.shade300,

),

),

focusedBorder:

OutlineInputBorder(

borderRadius:

BorderRadius.circular(
12,
),

borderSide:

const BorderSide(

color:
AppColors.primary,

width:1.2,

),

),

border:
InputBorder.none,

),

),

);

}

}