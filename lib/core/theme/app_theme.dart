import 'package:flutter/material.dart';

class AppColors {
  // Primary brand colours
  static const primary = Color(0xFF101D36);
  static const secondary = Color(0xFF4169C1);

  static const navy = Color(0xFF1B3155);
  static const royalBlue = Color(0xFF4169C1);
  static const iceBlue = Color(0xFFE8EFFB);
  static const lavender = Color(0xFFEEEAFB);

  // Background and surface
  static const background = Color(0xFFF4F6FA);
  static const surface = Color(0xFFFFFFFF);

  // Existing variable names retained for compatibility.
  // These now represent blue shades, not green.
  static const mint = Color(0xFFE8EFFB);
  static const mintDark = Color(0xFFCFDCF3);

  // Typography
  static const textPrimary = Color(0xFF101D36);
  static const textSecondary = Color(0xFF65758E);
  static const border = Color(0xFFE0E6F0);

  // Successful status
  static const success = Color(0xFF3474A8);
  static const successLight = Color(0xFFE5F0FA);

  // Pending status
  static const warning = Color(0xFFA17B3C);
  static const warningLight = Color(0xFFFAF0DF);

  // Failed status
  static const error = Color(0xFFB65B70);
  static const errorLight = Color(0xFFFBEAF0);

  // Secondary status
  static const blue = Color(0xFF7865AC);
  static const blueLight = Color(0xFFEEEAFB);

  // Accent colours
  static const gold = Color(0xFFDDBB80);
  static const goldLight = Color(0xFFF8F3E8);
  static const softBlue = Color(0xFF9DB8E8);

  static const primaryGradient = LinearGradient(
    colors: [Color(0xFF101D36), Color(0xFF1B3155), Color(0xFF34558B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const buttonGradient = LinearGradient(
    colors: [Color(0xFF101D36), Color(0xFF294B85)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const lightGradient = LinearGradient(
    colors: [Color(0xFFF0F4FC), Color(0xFFCFDCF3)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const goldGradient = LinearGradient(
    colors: [Color(0xFFF8F3E8), Color(0xFFDDBB80)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      scaffoldBackgroundColor: AppColors.background,

      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        tertiary: AppColors.gold,
        surface: AppColors.surface,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSurface: AppColors.textPrimary,
      ),

      appBarTheme: const AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),

      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.5,
          color: AppColors.textPrimary,
        ),

        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
          color: AppColors.textPrimary,
        ),

        headlineSmall: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),

        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: AppColors.textPrimary,
        ),

        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),

        bodyLarge: TextStyle(
          fontSize: 15,
          height: 1.5,
          color: AppColors.textPrimary,
        ),

        bodyMedium: TextStyle(
          fontSize: 13,
          height: 1.5,
          color: AppColors.textSecondary,
        ),

        bodySmall: TextStyle(
          fontSize: 11,
          height: 1.4,
          color: AppColors.textSecondary,
        ),

        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),

      iconTheme: const IconThemeData(color: AppColors.secondary, size: 22),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,

        hintStyle: const TextStyle(color: Color(0xFF9AA8BC), fontSize: 13),

        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 19,
        ),

        prefixIconColor: AppColors.secondary,
        suffixIconColor: AppColors.secondary,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.border),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.border),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.secondary, width: 1.6),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.error),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),

        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.mintDark,
          disabledForegroundColor: AppColors.textSecondary,
          elevation: 0,

          minimumSize: const Size(double.infinity, 56),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),

          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,

          side: const BorderSide(color: AppColors.border),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.secondary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: AppColors.primary,
        secondarySelectedColor: AppColors.mint,
        disabledColor: AppColors.background,

        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),

        labelStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),

        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),

        side: const BorderSide(color: AppColors.border),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.secondary,
        circularTrackColor: AppColors.mint,
        linearTrackColor: AppColors.mint,
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,

        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 3,
      ),

      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.secondary,
        selectionColor: AppColors.mintDark,
        selectionHandleColor: AppColors.secondary,
      ),
    );
  }
}
