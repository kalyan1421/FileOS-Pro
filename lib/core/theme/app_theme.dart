import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_radius.dart';

class AppTheme {
  AppTheme._();

  /// Light theme (primary). Reading this getter also sets the active palette
  /// so [AppColors] getters resolve to light values.
  static ThemeData get light {
    AppColors.setTheme(Brightness.light);
    return _build(Brightness.light);
  }

  /// Dark theme. Reading this getter sets the active palette to dark.
  static ThemeData get dark {
    AppColors.setTheme(Brightness.dark);
    return _build(Brightness.dark);
  }

  static ThemeData _build(Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: AppColors.bg0,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.accent,
        onPrimary: Colors.white,
        secondary: AppColors.teal,
        onSecondary: Colors.white,
        surface: AppColors.bg2,
        onSurface: AppColors.t1,
        error: AppColors.red,
        onError: Colors.white,
      ),
      fontFamily: GoogleFonts.inter().fontFamily,
      dividerColor: AppColors.b1,
      dividerTheme: DividerThemeData(color: AppColors.b1, thickness: 0.5, space: 1),
      cardTheme: CardThemeData(
        color: AppColors.bg2,
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: AppRadius.lg_,
            side: BorderSide(color: AppColors.b1, width: 0.5)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bg1,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.t1,
            letterSpacing: -0.3),
        iconTheme: IconThemeData(color: AppColors.t2, size: 20),
        surfaceTintColor: Colors.transparent,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: AppColors.bg1,
        elevation: 0,
        scrimColor: Colors.black54,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.bg1,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.t3,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.bg1,
        selectedIconTheme: IconThemeData(color: AppColors.accent),
        unselectedIconTheme: IconThemeData(color: AppColors.t3),
        indicatorColor: Colors.transparent,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.accent,
        unselectedLabelColor: AppColors.t3,
        indicatorColor: AppColors.accent,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600),
        unselectedLabelStyle:
            GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500),
        dividerColor: AppColors.b1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bg3,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
            borderRadius: AppRadius.md_, borderSide: BorderSide(color: AppColors.b2)),
        enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.md_, borderSide: BorderSide(color: AppColors.b2)),
        focusedBorder: OutlineInputBorder(
            borderRadius: AppRadius.md_,
            borderSide: BorderSide(color: AppColors.accent, width: 1.5)),
        errorBorder: OutlineInputBorder(
            borderRadius: AppRadius.md_, borderSide: BorderSide(color: AppColors.red)),
        hintStyle: GoogleFonts.inter(fontSize: 13, color: AppColors.t3),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.md_),
          textStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.t1,
          side: BorderSide(color: AppColors.b2),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.md_),
          textStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          textStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? AppColors.accent : AppColors.bg4),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: BorderSide(color: AppColors.b3, width: 1.5),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xs_),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? AppColors.accent : AppColors.t3),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? AppColors.accent.withValues(alpha: 0.3)
                : AppColors.bg4),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.bg2,
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: AppRadius.xl_, side: BorderSide(color: AppColors.b2)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.bg3,
        contentTextStyle: GoogleFonts.inter(fontSize: 13, color: AppColors.t1),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.md_),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.accent,
        linearTrackColor: AppColors.bg4,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
            color: AppColors.bg4,
            borderRadius: AppRadius.sm_,
            border: Border.all(color: AppColors.b2)),
        textStyle: GoogleFonts.inter(fontSize: 11, color: AppColors.t1),
      ),
    );
  }
}
