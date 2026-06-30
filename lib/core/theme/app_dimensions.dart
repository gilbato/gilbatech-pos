import 'package:flutter/material.dart';

class AppDimensions {

AppDimensions._();

//////////////////////////////////////////////////
// BORDER RADIUS
//////////////////////////////////////////////////

static const double radiusXS = 4;

static const double radiusSmall = 8;

static const double radiusMedium = 12;

static const double radiusLarge = 16;

static const double radiusXLarge = 20;

//////////////////////////////////////////////////
// PADDING
//////////////////////////////////////////////////

static const double paddingXS = 4;

static const double paddingSmall = 8;

static const double paddingMedium = 12;

static const double paddingLarge = 16;

static const double paddingXLarge = 24;

//////////////////////////////////////////////////
// SPACING
//////////////////////////////////////////////////

static const double spacingXS = 4;

static const double spacingSmall = 8;

static const double spacingMedium = 12;

static const double spacingLarge = 16;

static const double spacingXLarge = 24;

static const double spacingXXLarge = 32;

//////////////////////////////////////////////////
// BUTTONS
//////////////////////////////////////////////////

static const double buttonHeight = 55;

static const double buttonSmallHeight = 40;

static const double buttonLargeHeight = 65;

//////////////////////////////////////////////////
// INPUTS
//////////////////////////////////////////////////

static const double inputHeight = 55;

static const double inputCompactHeight = 45;

//////////////////////////////////////////////////
// ICONS
//////////////////////////////////////////////////

static const double iconSmall = 16;

static const double iconMedium = 22;

static const double iconLarge = 30;

static const double iconXLarge = 40;

//////////////////////////////////////////////////
// CARD
//////////////////////////////////////////////////

static const double cardElevation = 2;

static const double cardBlurRadius = 6;

//////////////////////////////////////////////////
// APP LAYOUT
//////////////////////////////////////////////////

static const double appBarHeight = 60;

static const double sideBarWidth = 260;

static const double cartPanelWidth = 340;

static const double summaryPanelWidth = 280;

//////////////////////////////////////////////////
// DIALOG
//////////////////////////////////////////////////

static const double dialogMaxWidth = 550;

static const double dialogMaxHeight = 700;

//////////////////////////////////////////////////
// SEARCH
//////////////////////////////////////////////////

static const double searchResultsMaxHeight =
    150;

//////////////////////////////////////////////////
// RESPONSIVE
//////////////////////////////////////////////////

static bool isSmallScreen(
BuildContext context,
){

return MediaQuery.of(
context,
)
.size
.width < 800;

}

static bool isTablet(
BuildContext context,
){

final width=

MediaQuery.of(
context,
)
.size
.width;

return width >=800 &&
width<1200;

}

static bool isDesktop(
BuildContext context,
){

return MediaQuery.of(
context,
)
.size
.width >=1200;

}

//////////////////////////////////////////////////
// RESPONSIVE PADDING
//////////////////////////////////////////////////

static double responsivePadding(
BuildContext context,
){

if(
isSmallScreen(
context,
)
){

return paddingSmall;

}

if(
isTablet(
context,
)
){

return paddingMedium;

}

return paddingLarge;

}

//////////////////////////////////////////////////
// KEYBOARD
//////////////////////////////////////////////////

static bool isKeyboardOpen(
BuildContext context,
){

return MediaQuery.of(
context,
)
.viewInsets
.bottom >0;

}

//////////////////////////////////////////////////
// SALES PANEL HEIGHT
//////////////////////////////////////////////////

static double cartSectionHeight(
BuildContext context,
){

final screenHeight=

MediaQuery.of(
context,
)
.size
.height;

final keyboardHeight=

MediaQuery.of(
context,
)
.viewInsets
.bottom;

final available=

screenHeight -
keyboardHeight;

if(
keyboardHeight>0
){

return available*0.25;

}

return available*0.40;

}

}