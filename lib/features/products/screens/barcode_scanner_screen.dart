import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

//////////////////////////////////////////////////
// THEME
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

enum BarcodeMode {

product,
sale,

}

class BarcodeScannerScreen
extends StatefulWidget {

final BarcodeMode mode;

const BarcodeScannerScreen({

super.key,

this.mode=
BarcodeMode.sale,

});

@override
State<BarcodeScannerScreen>
createState()=>

_BarcodeScannerScreenState();

}

class _BarcodeScannerScreenState
extends State<
BarcodeScannerScreen>{

//////////////////////////////////////////////////
// CONTROLLER
//////////////////////////////////////////////////

late final MobileScannerController
controller;

//////////////////////////////////////////////////
// AUDIO
//////////////////////////////////////////////////

final AudioPlayer player=
AudioPlayer();

//////////////////////////////////////////////////
// CONTROLLERS
//////////////////////////////////////////////////

final TextEditingController
manualController=

TextEditingController();

//////////////////////////////////////////////////
// STATE
//////////////////////////////////////////////////

bool scanned=false;

bool processing=false;

bool torchEnabled=false;

//////////////////////////////////////////////////
// INIT
//////////////////////////////////////////////////

@override
void initState(){

super.initState();

controller=

MobileScannerController(

formats:[
BarcodeFormat.all,
],

detectionSpeed:
DetectionSpeed.normal,

returnImage:false,

);

}

//////////////////////////////////////////////////
// BEEP
//////////////////////////////////////////////////

Future<void>
playBeep()
async{

try{

await player.play(

AssetSource(
'sounds/beep.mp3',
),

);

}catch(_){}

}

//////////////////////////////////////////////////
// FLASH
//////////////////////////////////////////////////

Future<void>
toggleFlash()
async{

await controller
.toggleTorch();

if(!mounted){
return;
}

setState((){

torchEnabled=
!torchEnabled;

});

}

//////////////////////////////////////////////////
// COMPLETE
//////////////////////////////////////////////////

Future<void>
complete(
String code,
)
async{

if(
processing
||
scanned
){
return;
}

processing=true;
scanned=true;

await controller.stop();

await playBeep();

if(
!mounted
){
return;
}

Navigator.pop(
context,
code.trim(),
);

}

//////////////////////////////////////////////////
// DETECT
//////////////////////////////////////////////////

Future<void>
onDetect(
BarcodeCapture capture,
)
async{

if(
processing
||
scanned
){
return;
}

if(
capture.barcodes
.isEmpty
){

return;

}

final barcode=

capture
.barcodes
.first;

final code=

barcode.rawValue;

if(

code==null

||

code.trim()
.isEmpty

){

return;

}

await complete(
code,
);

}

//////////////////////////////////////////////////
// MANUAL
//////////////////////////////////////////////////

void submitManual(){

final code=

manualController
.text
.trim();

if(
code.isEmpty
){

return;

}

complete(
code,
);

}

//////////////////////////////////////////////////
// DISPOSE
//////////////////////////////////////////////////

@override
void dispose(){

controller.dispose();

player.dispose();

manualController.dispose();

super.dispose();

}

//////////////////////////////////////////////////
// BUILD
//////////////////////////////////////////////////

@override
Widget build(
BuildContext context,
){

final title=

widget.mode
==
BarcodeMode.product

?

'Register Product'

:

'Sales Scanner';

final subtitle=

widget.mode
==
BarcodeMode.product

?

'Scan barcode to register product'

:

'Scan barcode to add item into cart';

return Scaffold(

backgroundColor:
Colors.black,

appBar:

AppBar(

backgroundColor:
Colors.black,

elevation:0,

title:
Text(
title,
),

actions:[

IconButton(

onPressed:
toggleFlash,

icon:

Icon(

torchEnabled

?

Icons.flash_on

:

Icons.flash_off,

),

),

],

),

body:

Stack(

children:[

//////////////////////////////////////////////////
// CAMERA
//////////////////////////////////////////////////

MobileScanner(

controller:
controller,

onDetect:
onDetect,

),

//////////////////////////////////////////////////
// SCANNER FRAME
//////////////////////////////////////////////////

Center(

child:

Container(

width:300,
height:220,

decoration:

BoxDecoration(

border:

Border.all(

color:
AppColors.primary,

width:2,

),

borderRadius:

BorderRadius.circular(
16,
),

),

),

),

//////////////////////////////////////////////////
// INSTRUCTION
//////////////////////////////////////////////////

Positioned(

bottom:160,

left:20,
right:20,

child:

Container(

padding:

const EdgeInsets.all(
14,
),

decoration:

BoxDecoration(

color:

Colors.black54,

borderRadius:

BorderRadius.circular(
12,
),

),

child:

Column(

children:[

const Icon(

Icons.qr_code_scanner,

color:
Colors.white,

size:30,

),

const SizedBox(
height:8,
),

Text(

subtitle,

textAlign:
TextAlign.center,

style:

const TextStyle(

color:
Colors.white,

fontWeight:
FontWeight.w600,

),

),

],

),

),

),

//////////////////////////////////////////////////
// MANUAL ENTRY
//////////////////////////////////////////////////

Positioned(

bottom:25,

left:20,
right:20,

child:

Container(

padding:

const EdgeInsets.all(
12,
),

decoration:

BoxDecoration(

color:
Colors.white,

borderRadius:

BorderRadius.circular(
12,
),

),

child:

Row(

children:[

Expanded(

child:

TextField(

controller:
manualController,

decoration:

const InputDecoration(

hintText:
'Manual barcode',

border:
InputBorder.none,

),

onSubmitted:(_){

submitManual();

},

),

),

IconButton(

onPressed:
submitManual,

icon:

const Icon(
Icons.check,
),

)

],

),

),

)

],

),

);

}

}