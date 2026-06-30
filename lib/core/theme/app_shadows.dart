import 'package:flutter/material.dart';

class AppShadows {

  AppShadows._();

//////////////////////////////////////////////////
// CARD SHADOW
//////////////////////////////////////////////////

  static final List<BoxShadow>
      cardShadow = [

    BoxShadow(

      color:
          Colors.black
              .withValues(
        alpha: 0.05,
      ),

      blurRadius: 6,

      spreadRadius: 0,

      offset:
          const Offset(
        0,
        2,
      ),

    ),

  ];

//////////////////////////////////////////////////
// PRIMARY SHADOW
//////////////////////////////////////////////////

  static final List<BoxShadow>
      primaryShadow = [

    BoxShadow(

      color:
          Colors.black
              .withValues(
        alpha: 0.08,
      ),

      blurRadius: 12,

      spreadRadius: 0,

      offset:
          const Offset(
        0,
        4,
      ),

    ),

  ];

//////////////////////////////////////////////////
// ELEVATED SHADOW
//////////////////////////////////////////////////

  static final List<BoxShadow>
      elevatedShadow = [

    BoxShadow(

      color:
          Colors.black
              .withValues(
        alpha: 0.10,
      ),

      blurRadius: 20,

      spreadRadius: 1,

      offset:
          const Offset(
        0,
        8,
      ),

    ),

  ];

//////////////////////////////////////////////////
// DIALOG SHADOW
//////////////////////////////////////////////////

  static final List<BoxShadow>
      dialogShadow = [

    BoxShadow(

      color:
          Colors.black
              .withValues(
        alpha: 0.15,
      ),

      blurRadius: 30,

      spreadRadius: 2,

      offset:
          const Offset(
        0,
        10,
      ),

    ),

  ];

//////////////////////////////////////////////////
// BUTTON SHADOW
//////////////////////////////////////////////////

  static final List<BoxShadow>
      buttonShadow = [

    BoxShadow(

      color:
          Colors.black
              .withValues(
        alpha: 0.08,
      ),

      blurRadius: 8,

      spreadRadius: 0,

      offset:
          const Offset(
        0,
        3,
      ),

    ),

  ];

//////////////////////////////////////////////////
// HOVER SHADOW
//////////////////////////////////////////////////

  static final List<BoxShadow>
      hoverShadow = [

    BoxShadow(

      color:
          Colors.black
              .withValues(
        alpha: 0.12,
      ),

      blurRadius: 16,

      spreadRadius: 1,

      offset:
          const Offset(
        0,
        6,
      ),

    ),

  ];

//////////////////////////////////////////////////
// NO SHADOW
//////////////////////////////////////////////////

  static const List<BoxShadow>
      none = [];

}