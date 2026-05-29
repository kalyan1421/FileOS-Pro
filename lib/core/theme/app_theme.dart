import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_radius.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg0,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accent,
          secondary: AppColors.teal,
          surface: AppColors.bg2,
          error: AppColors.red,
          onPrimary: Colors.white,
          onSurface: AppColors.t1,
        ),
        fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
        dividerColor: AppColors.b1,
        dividerTheme: const DividerThemeData(
            color: AppColors.b1, thickness: 0.5, space: 1),
        cardTheme: CardThemeData(
          color: AppColors.bg2,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: AppRadius.lg_,
              side: const BorderSide(color: AppColors.b1, width: 0.5)),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.bg1,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.t1,
              letterSpacing: -0.3),
          iconTheme: const IconThemeData(color: AppColors.t2, size: 20),
          surfaceTintColor: Colors.transparent,
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: AppColors.bg1,
          elevation: 0,
          scrimColor: Colors.black54,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.bg1,
          selectedItemColor: AppColors.accent,
          unselectedItemColor: AppColors.t3,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
        navigationRailTheme: const NavigationRailThemeData(
          backgroundColor: AppColors.bg1,
          selectedIconTheme: IconThemeData(color: AppColors.accent),
          unselectedIconTheme: IconThemeData(color: AppColors.t3),
          indicatorColor: Colors.transparent,
        ),
        tabBarTheme: TabBarThemeData(
          labelColor: AppColors.accent2,
          unselectedLabelColor: AppColors.t3,
          indicatorColor: AppColors.accent,
          indicatorSize: TabBarIndicatorSize.tab,
          labelStyle: GoogleFonts.plusJakartaSans(
              fontSize: 13, fontWeight: FontWeight.w600),
          unselectedLabelStyle: GoogleFonts.plusJakartaSans(
              fontSize: 13, fontWeight: FontWeight.w500),
          dividerColor: AppColors.b1,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.bg3,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
              borderRadius: AppRadius.md_,
              borderSide: const BorderSide(color: AppColors.b2)),
          enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.md_,
              borderSide: const BorderSide(color: AppColors.b2)),
          focusedBorder: OutlineInputBorder(
              borderRadius: AppRadius.md_,
              borderSide: const BorderSide(color: AppColors.accent, width: 1.5)),
          errorBorder: OutlineInputBorder(
              borderRadius: AppRadius.md_,
              borderSide: const BorderSide(color: AppColors.red)),
          hintStyle:
              GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.t3),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.md_),
            textStyle: GoogleFonts.plusJakartaSans(
                fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.t1,
            side: const BorderSide(color: AppColors.b2),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.md_),
            textStyle: GoogleFonts.plusJakartaSans(
                fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.accent,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            textStyle: GoogleFonts.plusJakartaSans(
                fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected)
                  ? AppColors.accent
                  : AppColors.bg4),
          checkColor: WidgetStateProperty.all(Colors.white),
          side: const BorderSide(color: AppColors.b3, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.xs_),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected) ? AppColors.accent : AppColors.t3),
          trackColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected)
                  ? AppColors.accent.withOpacity(0.3)
                  : AppColors.bg4),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: AppColors.bg2,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: AppRadius.xl_,
              side: const BorderSide(color: AppColors.b2)),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.bg3,
          contentTextStyle:
              GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.t1),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.md_),
          behavior: SnackBarBehavior.floating,
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppColors.accent,
          linearTrackColor: AppColors.bg4,
        ),
        tooltipTheme: TooltipThemeData(
          decoration: BoxDecoration(
              color: AppColors.bg4,
              borderRadius: AppRadius.sm_,
              border: Border.all(color: AppColors.b2)),
          textStyle:
              GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.t1),
        ),
      );
}
