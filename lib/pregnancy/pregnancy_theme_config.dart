import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Completely independent Sage & Ivory colour tokens and Material 3 theme for
/// Flora's Virtual Pregnancy Assessment module. Never shared with Flora purple or PMOS.
abstract final class PregnancyColors {
  // Light Mode Palette (Sage & Ivory)
  static const Color lightBackground = Color(0xFFF8F5EC);
  static const Color lightSecondaryBackground = Color(0xFFE8EFE5);
  static const Color lightPrimaryAccent = Color(0xFF78917A);
  static const Color lightDarkAccent = Color(0xFF526B58);
  static const Color lightSecondaryAccent = Color(0xFFD8C9A7);
  static const Color lightSupportingAccent = Color(0xFFE7D9D0);
  static const Color lightPrimaryText = Color(0xFF344A3B);
  static const Color lightSecondaryText = Color(0xFF626B60);
  static const Color lightCardBackground = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFD7E0D4);

  // Dark Mode Palette (Deep Forest & Muted Sage)
  static const Color darkBackground = Color(0xFF19231D);
  static const Color darkSecondaryBackground = Color(0xFF26352B);
  static const Color darkPrimaryAccent = Color(0xFFA5BDA2);
  static const Color darkSecondaryAccent = Color(0xFFD8C9A7);
  static const Color darkPrimaryText = Color(0xFFF3F1E9);
  static const Color darkSecondaryText = Color(0xFFC0CBBF);
  static const Color darkCardBackground = Color(0xFF26352B);
  static const Color darkBorder = Color(0xFF405344);

  // Accessible status tones tuned to Sage & Ivory (no purple/pink leakage)
  static const Color lightAlertBg = Color(0xFFF2E6DF);
  static const Color lightAlertBorder = Color(0xFFC79F8E);
  static const Color lightAlertText = Color(0xFF5E392E);

  static const Color darkAlertBg = Color(0xFF3B2B26);
  static const Color darkAlertBorder = Color(0xFFC99D8E);
  static const Color darkAlertText = Color(0xFFF5E6E0);

  static const Color lightChampagneBg = Color(0xFFF4EFE2);
  static const Color darkChampagneBg = Color(0xFF313328);
}

abstract final class PregnancyThemeConfig {
  static SystemUiOverlayStyle overlayStyleFor(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: PregnancyColors.darkSecondaryBackground,
        systemNavigationBarIconBrightness: Brightness.light,
      );
    }
    return SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: PregnancyColors.lightSecondaryBackground,
      systemNavigationBarIconBrightness: Brightness.dark,
    );
  }

  static TextTheme _buildTextTheme(
    TextTheme base,
    Color primary,
    Color muted,
  ) {
    final nunito = GoogleFonts.nunitoTextTheme(base);
    return nunito.copyWith(
      displaySmall: nunito.displaySmall?.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      headlineMedium: nunito.headlineMedium?.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: nunito.headlineSmall?.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: nunito.titleLarge?.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: nunito.titleMedium?.copyWith(
        color: primary,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: nunito.titleSmall?.copyWith(
        color: primary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: nunito.bodyLarge?.copyWith(color: primary, height: 1.45),
      bodyMedium: nunito.bodyMedium?.copyWith(color: primary, height: 1.45),
      bodySmall: nunito.bodySmall?.copyWith(color: muted, height: 1.4),
      labelLarge: nunito.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    );
  }

  static ThemeData light() {
    // Primary interactive fill uses Dark Sage (#526B58) with crisp white labels
    // so white text never sits on low-contrast pale sage (#78917A / #A5BDA2).
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: PregnancyColors.lightDarkAccent,
      onPrimary: Colors.white,
      primaryContainer: PregnancyColors.lightSecondaryBackground,
      onPrimaryContainer: PregnancyColors.lightPrimaryText,
      secondary: PregnancyColors.lightPrimaryAccent,
      onSecondary: PregnancyColors.lightPrimaryText,
      secondaryContainer: PregnancyColors.lightChampagneBg,
      onSecondaryContainer: PregnancyColors.lightPrimaryText,
      tertiary: PregnancyColors.lightSupportingAccent,
      onTertiary: PregnancyColors.lightPrimaryText,
      tertiaryContainer: PregnancyColors.lightAlertBg,
      onTertiaryContainer: PregnancyColors.lightAlertText,
      error: Color(0xFF9E4438),
      onError: Colors.white,
      surface: PregnancyColors.lightCardBackground,
      onSurface: PregnancyColors.lightPrimaryText,
      surfaceContainerLowest: PregnancyColors.lightCardBackground,
      surfaceContainerLow: PregnancyColors.lightBackground,
      surfaceContainer: PregnancyColors.lightSecondaryBackground,
      surfaceContainerHigh: PregnancyColors.lightChampagneBg,
      surfaceContainerHighest: PregnancyColors.lightBorder,
      onSurfaceVariant: PregnancyColors.lightSecondaryText,
      outline: PregnancyColors.lightBorder,
      outlineVariant: PregnancyColors.lightBorder,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: PregnancyColors.lightBackground,
    );

    return base.copyWith(
      textTheme: _buildTextTheme(
        base.textTheme,
        PregnancyColors.lightPrimaryText,
        PregnancyColors.lightSecondaryText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: PregnancyColors.lightBackground,
        foregroundColor: PregnancyColors.lightPrimaryText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlayStyleFor(Brightness.light),
      ),
      cardTheme: CardThemeData(
        color: PregnancyColors.lightCardBackground,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: PregnancyColors.lightBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: PregnancyColors.lightCardBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: PregnancyColors.lightCardBackground,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: PregnancyColors.lightSecondaryBackground,
        headerForegroundColor: PregnancyColors.lightPrimaryText,
        todayBorder: const BorderSide(
          color: PregnancyColors.lightDarkAccent,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PregnancyColors.lightDarkAccent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PregnancyColors.lightPrimaryText,
          side: const BorderSide(
            color: PregnancyColors.lightPrimaryAccent,
            width: 1.2,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PregnancyColors.lightDarkAccent,
        ),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PregnancyColors.lightDarkAccent;
          }
          return PregnancyColors.lightBackground;
        }),
        checkmarkColor: Colors.white,
        deleteIconColor: PregnancyColors.lightSecondaryText,
        iconTheme: const IconThemeData(
          color: PregnancyColors.lightDarkAccent,
          size: 16,
        ),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return PregnancyColors.lightPrimaryText;
          }),
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const BorderSide(color: PregnancyColors.lightDarkAccent);
          }
          return const BorderSide(color: PregnancyColors.lightBorder);
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return PregnancyColors.lightSecondaryText.withValues(alpha: 0.45);
          }
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return PregnancyColors.lightDarkAccent;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return PregnancyColors.lightSecondaryBackground;
          }
          if (states.contains(WidgetState.selected)) {
            return PregnancyColors.lightDarkAccent;
          }
          return const Color(0xFFCED8CB);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PregnancyColors.lightDarkAccent;
          }
          return PregnancyColors.lightPrimaryAccent;
        }),
        trackOutlineWidth: const WidgetStatePropertyAll<double>(1.8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PregnancyColors.lightBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PregnancyColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PregnancyColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: PregnancyColors.lightDarkAccent,
            width: 1.8,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: PregnancyColors.lightDarkAccent,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: const DividerThemeData(
        color: PregnancyColors.lightBorder,
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: PregnancyColors.lightDarkAccent,
        linearTrackColor: PregnancyColors.lightSecondaryBackground,
      ),
    );
  }

  static ThemeData dark() {
    // Primary interactive accent in dark mode is Muted Sage (#A5BDA2) paired
    // with Deep Forest (#19231D) foreground text for clear readable contrast.
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: PregnancyColors.darkPrimaryAccent,
      onPrimary: PregnancyColors.darkBackground,
      primaryContainer: Color(0xFF33473A),
      onPrimaryContainer: PregnancyColors.darkPrimaryText,
      secondary: PregnancyColors.darkSecondaryAccent,
      onSecondary: PregnancyColors.darkBackground,
      secondaryContainer: PregnancyColors.darkChampagneBg,
      onSecondaryContainer: PregnancyColors.darkPrimaryText,
      tertiary: PregnancyColors.darkSecondaryAccent,
      onTertiary: PregnancyColors.darkBackground,
      tertiaryContainer: PregnancyColors.darkAlertBg,
      onTertiaryContainer: PregnancyColors.darkAlertText,
      error: Color(0xFFE09F93),
      onError: PregnancyColors.darkBackground,
      surface: PregnancyColors.darkSecondaryBackground,
      onSurface: PregnancyColors.darkPrimaryText,
      surfaceContainerLowest: PregnancyColors.darkBackground,
      surfaceContainerLow: PregnancyColors.darkSecondaryBackground,
      surfaceContainer: PregnancyColors.darkCardBackground,
      surfaceContainerHigh: Color(0xFF314437),
      surfaceContainerHighest: PregnancyColors.darkBorder,
      onSurfaceVariant: PregnancyColors.darkSecondaryText,
      outline: PregnancyColors.darkBorder,
      outlineVariant: PregnancyColors.darkBorder,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: PregnancyColors.darkBackground,
    );

    return base.copyWith(
      textTheme: _buildTextTheme(
        base.textTheme,
        PregnancyColors.darkPrimaryText,
        PregnancyColors.darkSecondaryText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: PregnancyColors.darkBackground,
        foregroundColor: PregnancyColors.darkPrimaryText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlayStyleFor(Brightness.dark),
      ),
      cardTheme: CardThemeData(
        color: PregnancyColors.darkCardBackground,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: PregnancyColors.darkBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: PregnancyColors.darkCardBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: PregnancyColors.darkCardBackground,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: PregnancyColors.darkBackground,
        headerForegroundColor: PregnancyColors.darkPrimaryText,
        todayBorder: const BorderSide(
          color: PregnancyColors.darkPrimaryAccent,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PregnancyColors.darkPrimaryAccent,
          foregroundColor: PregnancyColors.darkBackground,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PregnancyColors.darkPrimaryText,
          side: const BorderSide(
            color: PregnancyColors.darkPrimaryAccent,
            width: 1.2,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PregnancyColors.darkPrimaryAccent,
        ),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PregnancyColors.darkPrimaryAccent;
          }
          return PregnancyColors.darkBackground;
        }),
        checkmarkColor: PregnancyColors.darkBackground,
        deleteIconColor: PregnancyColors.darkSecondaryText,
        iconTheme: const IconThemeData(
          color: PregnancyColors.darkPrimaryAccent,
          size: 16,
        ),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return PregnancyColors.darkBackground;
            }
            return PregnancyColors.darkPrimaryText;
          }),
        ),
        secondaryLabelStyle: const TextStyle(
          color: PregnancyColors.darkBackground,
          fontWeight: FontWeight.w600,
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const BorderSide(color: PregnancyColors.darkPrimaryAccent);
          }
          return const BorderSide(color: PregnancyColors.darkBorder);
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return PregnancyColors.darkSecondaryText.withValues(alpha: 0.45);
          }
          if (states.contains(WidgetState.selected)) {
            return PregnancyColors.darkBackground;
          }
          return PregnancyColors.darkPrimaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return PregnancyColors.darkBackground;
          }
          if (states.contains(WidgetState.selected)) {
            return PregnancyColors.darkPrimaryAccent;
          }
          return const Color(0xFF3A4F41);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PregnancyColors.darkPrimaryAccent;
          }
          return PregnancyColors.darkSecondaryText;
        }),
        trackOutlineWidth: const WidgetStatePropertyAll<double>(1.8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PregnancyColors.darkBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PregnancyColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PregnancyColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: PregnancyColors.darkPrimaryAccent,
            width: 1.8,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: PregnancyColors.darkPrimaryAccent,
        contentTextStyle: const TextStyle(
          color: PregnancyColors.darkBackground,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: const DividerThemeData(
        color: PregnancyColors.darkBorder,
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: PregnancyColors.darkPrimaryAccent,
        linearTrackColor: Color(0xFF3A4F41),
      ),
    );
  }

  static ThemeData themeFor(Brightness brightness) {
    return brightness == Brightness.dark ? dark() : light();
  }
}

/// Applies the independent Sage & Ivory theme subtree + system UI overlay styling
/// strictly to the Pregnancy Assessment module without leaking colors elsewhere.
class PregnancyThemeScope extends StatelessWidget {
  const PregnancyThemeScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Theme(
      data: PregnancyThemeConfig.themeFor(brightness),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: PregnancyThemeConfig.overlayStyleFor(brightness),
        sized: false,
        child: child,
      ),
    );
  }
}
