import 'package:flutter/material.dart';

class DashboardConstants {

  DashboardConstants._();

//////////////////////////////////////////////////
// BASE COLORS
//////////////////////////////////////////////////

  static const Color background =
      Color(0xFFF8FAFC);

  static const Color surface =
      Colors.white;

  static const Color primary =
      Color(0xFF1565C0);

  static const Color secondary =
      Color(0xFF0F172A);

  static const Color textPrimary =
      Color(0xFF0F172A);

  static const Color textSecondary =
      Color(0xFF64748B);

  static const Color border =
      Color(0xFFE2E8F0);

//////////////////////////////////////////////////
// STATUS
//////////////////////////////////////////////////

  static const Color success =
      Color(0xFF16A34A);

  static const Color warning =
      Color(0xFFF59E0B);

  static const Color danger =
      Color(0xFFDC2626);

  static const Color info =
      Color(0xFF0284C7);

//////////////////////////////////////////////////
// BUSINESS HEALTH
//////////////////////////////////////////////////

  static const Color healthy =
      success;

  static const Color attention =
      warning;

  static const Color critical =
      danger;

//////////////////////////////////////////////////
// PAYMENTS
//////////////////////////////////////////////////

  static const Color cash =
      Color(0xFF10B981);

  static const Color mobile =
      Color(0xFF0EA5E9);

  static const Color bank =
      Color(0xFF8B5CF6);

  static const Color card =
      Color(0xFFF97316);

  static const Color credit =
      Color(0xFFF59E0B);

//////////////////////////////////////////////////
// MODULE COLORS
//////////////////////////////////////////////////

  static const Color sales =
      Color(0xFF3B82F6);

  static const Color inventory =
      Color(0xFF14B8A6);

  static const Color customers =
      Color(0xFF06B6D4);

  static const Color reports =
      Color(0xFF10B981);

  static const Color refunds =
      Color(0xFFEF4444);

  static const Color backup =
      Color(0xFF6366F1);

  static const Color audit =
      Color(0xFF64748B);

  static const Color settings =
      Color(0xFF8B5CF6);

//////////////////////////////////////////////////
// EXTRA COMPATIBILITY COLORS
//////////////////////////////////////////////////

  static const Color orderColor =
      Colors.orange;

//////////////////////////////////////////////////
// ALERTS
//////////////////////////////////////////////////

  static const Color lowStock =
      warning;

  static const Color risk =
      danger;

  static const Color pending =
      info;

//////////////////////////////////////////////////
// SPACING
//////////////////////////////////////////////////

  static const double xs = 4;

  static const double sm = 8;

  static const double md = 16;

  static const double lg = 24;

  static const double xl = 32;

  static const double screenPadding = 18;

//////////////////////////////////////////////////
// TEXT
//////////////////////////////////////////////////

  static const double heading = 28;

  static const double title = 18;

  static const double subtitle = 14;

  static const double metric = 28;

//////////////////////////////////////////////////
// RADIUS
//////////////////////////////////////////////////

  static const double radiusSmall = 10;

  static const double radiusMedium = 18;

  static const double radiusLarge = 28;

//////////////////////////////////////////////////
// ANIMATION
//////////////////////////////////////////////////

  static const Duration
      animationDuration =
      Duration(
    milliseconds:250,
  );

  static const Duration
      hoverAnimationDuration =
      Duration(
    milliseconds:300,
  );

//////////////////////////////////////////////////
// SHADOWS
//////////////////////////////////////////////////

  static List<BoxShadow>
      get cardShadow => [

    BoxShadow(

      color:

      Colors.black
          .withValues(
        alpha:.04,
      ),

      blurRadius:10,

      offset:
      const Offset(
        0,
        4,
      ),

    ),

  ];

//////////////////////////////////////////////////
// CARD
//////////////////////////////////////////////////

  static BoxDecoration
      cardDecoration({

    Color? color,

  }) {

    return BoxDecoration(

      color:
      color ?? surface,

      borderRadius:

      BorderRadius.circular(
        radiusLarge,
      ),

      border:

      Border.all(
        color:border,
      ),

      boxShadow:
      cardShadow,

    );
  }

//////////////////////////////////////////////////
// GRID
//////////////////////////////////////////////////

  static int gridCount(
      BuildContext context){

    final width =

    MediaQuery.of(
      context,
    ).size.width;

    if(width>=1200){
      return 5;
    }

    if(width>=900){
      return 4;
    }

    if(width>=700){
      return 3;
    }

    return 2;
  }

//////////////////////////////////////////////////
// MOBILE
//////////////////////////////////////////////////

  static bool isPhone(
      BuildContext context){

    return

    MediaQuery.of(
      context,
    ).size.width

    <700;

  }

//////////////////////////////////////////////////
// LEGACY SUPPORT
//////////////////////////////////////////////////

  static Color get primaryColor =>
      primary;

  static Color get secondaryColor =>
      secondary;

  static Color get salesColor =>
      sales;

  static Color get inventoryColor =>
      inventory;

  static Color get customerColor =>
      customers;

  static Color get refundColor =>
      refunds;

  static Color get successColor =>
      success;

  static Color get warningColor =>
      warning;

  static Color get creditColor =>
      credit;

  static Color get backupColor =>
      backup;

  static Color get riskColor =>
      risk;

  static Color get backgroundColor =>
      background;

  static Color get surfaceColor =>
      surface;

  static Color get borderColor =>
      border;

  static Color get primaryTextColor =>
      textPrimary;

  static Color get secondaryTextColor =>
      textSecondary;

  static Color get mobileMoneyColor =>
      mobile;

  static Color get profitColor =>
      success;

  static Color get dangerColor =>
      danger;

}