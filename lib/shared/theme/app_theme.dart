import 'package:flutter/material.dart';

/// App theme configuration with proper light and dark modes
class AppTheme {
  // Private constructor
  AppTheme._();

  // Premium color palette
  static const _primaryColor = Color(0xFF6366F1); // Indigo
  static const _secondaryColor = Color(0xFF8B5CF6); // Purple
  static const _tertiaryColor = Color(0xFF06B6D4); // Cyan

  // Dark theme colors
  static const _darkBackground = Color(0xFF0F0F1A);
  static const _darkSurface = Color(0xFF1A1A2E);
  static const _darkSurfaceVariant = Color(0xFF252542);

  // Light theme colors
  static const _lightBackground = Color(0xFFF8FAFC);
  static const _lightSurface = Color(0xFFFFFFFF);
  static const _lightSurfaceVariant = Color(0xFFF1F5F9);

  /// Dark theme
  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.dark(
      primary: _primaryColor,
      secondary: _secondaryColor,
      tertiary: _tertiaryColor,
      surface: _darkSurface,
      onSurface: Colors.white,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      surfaceContainerLowest: _darkBackground,
      surfaceContainerLow: const Color(0xFF151527),
      surfaceContainer: _darkSurface,
      surfaceContainerHigh: _darkSurfaceVariant,
      surfaceContainerHighest: const Color(0xFF2D2D4A),
      outline: Colors.white24,
      outlineVariant: Colors.white12,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _darkBackground,
      canvasColor: _darkSurface,

      // Typography
      textTheme: const TextTheme(
        displayLarge:
            TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        displayMedium:
            TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        displaySmall:
            TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        headlineLarge:
            TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        headlineMedium:
            TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        headlineSmall:
            TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        titleLarge: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        titleMedium:
            TextStyle(fontWeight: FontWeight.w500, color: Colors.white),
        titleSmall: TextStyle(fontWeight: FontWeight.w500, color: Colors.white),
        bodyLarge: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: Colors.white70),
        bodySmall: TextStyle(color: Colors.white60),
      ),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: _darkSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      // Card
      cardTheme: CardTheme(
        elevation: 0,
        color: _darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withAlpha(25)),
        ),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withAlpha(76)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: Colors.white70),
      ),

      // Input
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _darkSurfaceVariant,
        hintStyle: TextStyle(color: Colors.white.withAlpha(102)),
        labelStyle: const TextStyle(color: Colors.white70),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withAlpha(25)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primaryColor, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      // Dialog
      dialogTheme: DialogTheme(
        backgroundColor: _darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 16,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: const TextStyle(color: Colors.white70),
      ),

      // Snackbar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _darkSurfaceVariant,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // FAB
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      dividerTheme:
          DividerThemeData(color: Colors.white.withAlpha(25), thickness: 1),

      listTileTheme: ListTileThemeData(
        textColor: Colors.white,
        iconColor: Colors.white70,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return _primaryColor;
          return Colors.white70;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected))
            return _primaryColor.withAlpha(127);
          return Colors.white24;
        }),
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: _primaryColor,
        thumbColor: _primaryColor,
        inactiveTrackColor: Colors.white24,
        overlayColor: _primaryColor.withAlpha(51),
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return _primaryColor;
            return _darkSurfaceVariant;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return Colors.white;
            return Colors.white70;
          }),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: _darkSurfaceVariant,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(color: Colors.white),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: _primaryColor,
        linearTrackColor: Colors.white12,
      ),
    );
  }

  /// Light theme
  static ThemeData get lightTheme {
    const onSurfaceColor = Color(0xFF1E293B);

    final colorScheme = ColorScheme.light(
      primary: _primaryColor,
      secondary: _secondaryColor,
      tertiary: _tertiaryColor,
      surface: _lightSurface,
      onSurface: onSurfaceColor,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      surfaceContainerLowest: _lightBackground,
      surfaceContainerLow: const Color(0xFFF1F5F9),
      surfaceContainer: _lightSurface,
      surfaceContainerHigh: _lightSurfaceVariant,
      surfaceContainerHighest: const Color(0xFFE2E8F0),
      outline: const Color(0xFFCBD5E1),
      outlineVariant: const Color(0xFFE2E8F0),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: Brightness.light,
      scaffoldBackgroundColor: _lightBackground,
      canvasColor: _lightSurface,

      // Typography
      textTheme: const TextTheme(
        displayLarge:
            TextStyle(fontWeight: FontWeight.bold, color: onSurfaceColor),
        displayMedium:
            TextStyle(fontWeight: FontWeight.bold, color: onSurfaceColor),
        displaySmall:
            TextStyle(fontWeight: FontWeight.bold, color: onSurfaceColor),
        headlineLarge:
            TextStyle(fontWeight: FontWeight.bold, color: onSurfaceColor),
        headlineMedium:
            TextStyle(fontWeight: FontWeight.w600, color: onSurfaceColor),
        headlineSmall:
            TextStyle(fontWeight: FontWeight.w600, color: onSurfaceColor),
        titleLarge:
            TextStyle(fontWeight: FontWeight.w600, color: onSurfaceColor),
        titleMedium:
            TextStyle(fontWeight: FontWeight.w500, color: onSurfaceColor),
        titleSmall:
            TextStyle(fontWeight: FontWeight.w500, color: onSurfaceColor),
        bodyLarge: TextStyle(color: onSurfaceColor),
        bodyMedium: TextStyle(color: Color(0xFF64748B)),
        bodySmall: TextStyle(color: Color(0xFF94A3B8)),
      ),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: _lightSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          color: onSurfaceColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: onSurfaceColor),
      ),

      // Card
      cardTheme: CardTheme(
        elevation: 0,
        color: _lightSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurfaceColor,
          side: const BorderSide(color: Color(0xFFCBD5E1)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: const Color(0xFF64748B)),
      ),

      // Input
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _lightSurfaceVariant,
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        labelStyle: const TextStyle(color: Color(0xFF64748B)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primaryColor, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      // Dialog
      dialogTheme: DialogTheme(
        backgroundColor: _lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 8,
        titleTextStyle: const TextStyle(
          color: onSurfaceColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: const TextStyle(color: Color(0xFF64748B)),
      ),

      // Snackbar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: onSurfaceColor,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // FAB
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      dividerTheme:
          const DividerThemeData(color: Color(0xFFE2E8F0), thickness: 1),

      listTileTheme: ListTileThemeData(
        textColor: onSurfaceColor,
        iconColor: const Color(0xFF64748B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return _primaryColor;
          return const Color(0xFF94A3B8);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected))
            return _primaryColor.withAlpha(127);
          return const Color(0xFFCBD5E1);
        }),
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: _primaryColor,
        thumbColor: _primaryColor,
        inactiveTrackColor: const Color(0xFFCBD5E1),
        overlayColor: _primaryColor.withAlpha(51),
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return _primaryColor;
            return _lightSurfaceVariant;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return Colors.white;
            return onSurfaceColor;
          }),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: _lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(color: onSurfaceColor),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: _primaryColor,
        linearTrackColor: Color(0xFFE2E8F0),
      ),
    );
  }
}
