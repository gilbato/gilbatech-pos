import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';

class AppTheme {

  AppTheme._();

//////////////////////////////////////////////////
// LIGHT THEME
//////////////////////////////////////////////////

  static ThemeData lightTheme =
      ThemeData(

    useMaterial3: true,

    fontFamily: 'Poppins',

//////////////////////////////////////////////////
// SCAFFOLD
//////////////////////////////////////////////////

    scaffoldBackgroundColor:
        AppColors.background,

//////////////////////////////////////////////////
// COLOR SCHEME
//////////////////////////////////////////////////

    colorScheme:
        ColorScheme.fromSeed(

      seedColor:
          AppColors.primary,

      primary:
          AppColors.primary,

      secondary:
          AppColors.secondary,

      error:
          AppColors.danger,

      surface:
          AppColors.background,

    ),

//////////////////////////////////////////////////
// APP BAR
//////////////////////////////////////////////////

    appBarTheme:
        const AppBarTheme(

      centerTitle: false,

      elevation: 0,

      backgroundColor:
          AppColors.primary,

      foregroundColor:
          Colors.white,

      titleTextStyle:
          TextStyle(

        fontSize: 18,

        fontWeight:
            FontWeight.bold,

        color:
            Colors.white,

      ),

    ),

//////////////////////////////////////////////////
// CARD
//////////////////////////////////////////////////

    cardTheme:
        CardThemeData(

      color:
          AppColors.card,

      elevation:
          AppDimensions
              .cardElevation,

      shape:
          RoundedRectangleBorder(

        borderRadius:
            BorderRadius.circular(

          AppDimensions
              .radiusSmall,

        ),

      ),

    ),

//////////////////////////////////////////////////
// INPUTS
//////////////////////////////////////////////////

    inputDecorationTheme:
        InputDecorationTheme(

      filled: true,

      fillColor:
          AppColors.card,

      contentPadding:
          const EdgeInsets.symmetric(

        horizontal: 16,
        vertical: 14,

      ),

      hintStyle:
          const TextStyle(

        color:
            AppColors
                .textSecondary,

      ),

      border:
          OutlineInputBorder(

        borderRadius:
            BorderRadius.circular(

          AppDimensions
              .radiusSmall,

        ),

        borderSide:
            const BorderSide(

          color:
              AppColors.border,

        ),

      ),

      enabledBorder:
          OutlineInputBorder(

        borderRadius:
            BorderRadius.circular(

          AppDimensions
              .radiusSmall,

        ),

        borderSide:
            const BorderSide(

          color:
              AppColors.border,

        ),

      ),

      focusedBorder:
          OutlineInputBorder(

        borderRadius:
            BorderRadius.circular(

          AppDimensions
              .radiusSmall,

        ),

        borderSide:
            const BorderSide(

          color:
              AppColors.primary,

          width: 2,

        ),

      ),

    ),

//////////////////////////////////////////////////
// ELEVATED BUTTON
//////////////////////////////////////////////////

    elevatedButtonTheme:
        ElevatedButtonThemeData(

      style:
          ElevatedButton.styleFrom(

        elevation: 0,

        backgroundColor:
            AppColors.primary,

        foregroundColor:
            Colors.white,

        minimumSize:
            const Size(

          double.infinity,

          AppDimensions
              .buttonHeight,

        ),

        shape:
            RoundedRectangleBorder(

          borderRadius:
              BorderRadius.circular(

            AppDimensions
                .radiusSmall,

          ),

        ),

      ),

    ),

//////////////////////////////////////////////////
// OUTLINED BUTTON
//////////////////////////////////////////////////

    outlinedButtonTheme:
        OutlinedButtonThemeData(

      style:
          OutlinedButton.styleFrom(

        minimumSize:
            const Size(

          double.infinity,

          AppDimensions
              .buttonHeight,

        ),

        side:
            const BorderSide(

          color:
              AppColors.primary,

        ),

        shape:
            RoundedRectangleBorder(

          borderRadius:
              BorderRadius.circular(

            AppDimensions
                .radiusSmall,

          ),

        ),

      ),

    ),

//////////////////////////////////////////////////
// TEXT
//////////////////////////////////////////////////

    textTheme:
        const TextTheme(

      titleLarge:
          TextStyle(

        fontSize: 20,

        fontWeight:
            FontWeight.bold,

        color:
            AppColors.textPrimary,

      ),

      bodyMedium:
          TextStyle(

        color:
            AppColors.textPrimary,

      ),

      bodySmall:
          TextStyle(

        color:
            AppColors.textSecondary,

      ),

    ),

//////////////////////////////////////////////////
// DIALOG
//////////////////////////////////////////////////

    dialogTheme:
        DialogThemeData(

      backgroundColor:
          AppColors.card,

      shape:
          RoundedRectangleBorder(

        borderRadius:
            BorderRadius.circular(

          AppDimensions
              .radiusMedium,

        ),

      ),

    ),

//////////////////////////////////////////////////
// DIVIDER
//////////////////////////////////////////////////

    dividerTheme:
        const DividerThemeData(

      color:
          AppColors.border,

      thickness: 1,

    ),

  );

}