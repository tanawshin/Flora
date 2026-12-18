import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Independent Pink colour palette and Material 3 theme strictly scoped to
/// Flora's PMOS Assessment module. Never leaks into Flora purple or Pregnancy Sage & Ivory.
abstract final class PmosColors {
  // Light Mode Palette
  static const Color lightPrimaryAccent = Color(0xFFD85F91);
  static const Color lightAccessibleButtonPink = Color(0xFFB53D6E);
  static const Color lightSecondaryAccent = Color(0xFFE88EAF);
  static const Color lightBackground = Color(0xFFFFF1F5);
  static const Color lightCardBackground = Color(0xFFFFFFFF);
  static const Color lightSoftPinkSurface = Color(0xFFFCE5ED);
  static const Color lightPrimaryText = Color(0xFF30232B);
  static const Color lightSecondaryText = Color(0xFF796773);
  static const Color lightBorder = Color(0xFFEBD1DC);
  static const Color lightSelectedState = Color(0xFFD85F91);
  static const Color lightUnselectedState = Color(0xFFF4E4EA);

  // Dark Mode Palette
  static const Color darkPrimaryAccent = Color(0xFFE58AB0);
  static const Color darkSecondaryAccent = Color(0xFFC66C94);
  static const Color darkBackground = Color(0xFF1D171D);
  static const Color darkCardBackground = Color(0xFF292029);
  static const Color darkSoftPinkSurface = Color(0xFF382630);
  static const Color darkPrimaryText = Color(0xFFF8EDF2);
  static const Color darkSecondaryText = Color(0xFFC8B2BD);
  static const Color darkBorder = Color(0xFF59404D);
  static const Color darkSelectedState = Color(0xFFE58AB0);
  static const Color darkUnselectedState = Color(0xFF493640);
}

abstract final class PmosThemeConfig {
  static SystemUiOverlayStyle overlayStyleFor(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: PmosColors.darkCardBackground,
        systemNavigationBarIconBrightness: Brightness.light,
      );
    }
    return SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: PmosColors.lightSoftPinkSurface,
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
    // Use accessible darker rose (#B53D6E) for solid filled buttons/selected chips
    // with white text (~5.1:1 contrast), while keeping soft rose accents (#D85F91 / #FCE5ED).
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: PmosColors.lightAccessibleButtonPink,
      onPrimary: Colors.white,
      primaryContainer: PmosColors.lightSoftPinkSurface,
      onPrimaryContainer: PmosColors.lightPrimaryText,
      secondary: PmosColors.lightSecondaryAccent,
      onSecondary: PmosColors.lightPrimaryText,
      secondaryContainer: PmosColors.lightUnselectedState,
      onSecondaryContainer: PmosColors.lightPrimaryText,
      tertiary: PmosColors.lightPrimaryAccent,
      onTertiary: Colors.white,
      tertiaryContainer: PmosColors.lightSoftPinkSurface,
      onTertiaryContainer: PmosColors.lightPrimaryText,
      error: Color(0xFFA63455),
      onError: Colors.white,
      surface: PmosColors.lightCardBackground,
      onSurface: PmosColors.lightPrimaryText,
      surfaceContainerLowest: PmosColors.lightCardBackground,
      surfaceContainerLow: PmosColors.lightBackground,
      surfaceContainer: PmosColors.lightSoftPinkSurface,
      surfaceContainerHigh: PmosColors.lightUnselectedState,
      surfaceContainerHighest: PmosColors.lightBorder,
      onSurfaceVariant: PmosColors.lightSecondaryText,
      outline: PmosColors.lightBorder,
      outlineVariant: PmosColors.lightBorder,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: PmosColors.lightBackground,
    );

    return base.copyWith(
      textTheme: _buildTextTheme(
        base.textTheme,
        PmosColors.lightPrimaryText,
        PmosColors.lightSecondaryText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: PmosColors.lightBackground,
        foregroundColor: PmosColors.lightPrimaryText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlayStyleFor(Brightness.light),
      ),
      cardTheme: CardThemeData(
        color: PmosColors.lightCardBackground,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: PmosColors.lightBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: PmosColors.lightCardBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: PmosColors.lightCardBackground,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: PmosColors.lightSoftPinkSurface,
        headerForegroundColor: PmosColors.lightPrimaryText,
        todayBorder: const BorderSide(
          color: PmosColors.lightPrimaryAccent,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PmosColors.lightAccessibleButtonPink,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PmosColors.lightPrimaryText,
          side: const BorderSide(
            color: PmosColors.lightPrimaryAccent,
            width: 1.3,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PmosColors.lightAccessibleButtonPink,
        ),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PmosColors.lightAccessibleButtonPink;
          }
          return PmosColors.lightUnselectedState;
        }),
        checkmarkColor: Colors.white,
        deleteIconColor: PmosColors.lightSecondaryText,
        iconTheme: const IconThemeData(
          color: PmosColors.lightAccessibleButtonPink,
          size: 16,
        ),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return PmosColors.lightPrimaryText;
          }),
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const BorderSide(
              color: PmosColors.lightAccessibleButtonPink,
            );
          }
          return const BorderSide(color: PmosColors.lightBorder);
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return PmosColors.lightSecondaryText.withValues(alpha: 0.45);
          }
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return const Color(0xFF5A3D4B);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return PmosColors.lightUnselectedState;
          }
          if (states.contains(WidgetState.selected)) {
            return PmosColors.lightPrimaryAccent;
          }
          return const Color(0xFFE7CFD9);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PmosColors.lightAccessibleButtonPink;
          }
          return const Color(0xFF936D7D);
        }),
        trackOutlineWidth: const WidgetStatePropertyAll<double>(1.8),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PmosColors.lightAccessibleButtonPink;
          }
          return Colors.transparent;
        }),
        checkColor: const WidgetStatePropertyAll(Colors.white),
        side: const BorderSide(color: Color(0xFF8C6677), width: 1.6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PmosColors.lightCardBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PmosColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PmosColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: PmosColors.lightPrimaryAccent,
            width: 1.8,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: PmosColors.lightAccessibleButtonPink,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: const DividerThemeData(
        color: PmosColors.lightBorder,
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: PmosColors.lightPrimaryAccent,
        linearTrackColor: PmosColors.lightSoftPinkSurface,
      ),
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: PmosColors.darkPrimaryAccent,
      onPrimary: PmosColors.darkBackground,
      primaryContainer: PmosColors.darkSoftPinkSurface,
      onPrimaryContainer: PmosColors.darkPrimaryText,
      secondary: PmosColors.darkSecondaryAccent,
      onSecondary: PmosColors.darkBackground,
      secondaryContainer: PmosColors.darkUnselectedState,
      onSecondaryContainer: PmosColors.darkPrimaryText,
      tertiary: PmosColors.darkSecondaryAccent,
      onTertiary: PmosColors.darkBackground,
      tertiaryContainer: PmosColors.darkSoftPinkSurface,
      onTertiaryContainer: PmosColors.darkPrimaryText,
      error: Color(0xFFF099B0),
      onError: PmosColors.darkBackground,
      surface: PmosColors.darkCardBackground,
      onSurface: PmosColors.darkPrimaryText,
      surfaceContainerLowest: PmosColors.darkBackground,
      surfaceContainerLow: PmosColors.darkCardBackground,
      surfaceContainer: PmosColors.darkSoftPinkSurface,
      surfaceContainerHigh: PmosColors.darkUnselectedState,
      surfaceContainerHighest: PmosColors.darkBorder,
      onSurfaceVariant: PmosColors.darkSecondaryText,
      outline: PmosColors.darkBorder,
      outlineVariant: PmosColors.darkBorder,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: PmosColors.darkBackground,
    );

    return base.copyWith(
      textTheme: _buildTextTheme(
        base.textTheme,
        PmosColors.darkPrimaryText,
        PmosColors.darkSecondaryText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: PmosColors.darkBackground,
        foregroundColor: PmosColors.darkPrimaryText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlayStyleFor(Brightness.dark),
      ),
      cardTheme: CardThemeData(
        color: PmosColors.darkCardBackground,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: PmosColors.darkBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: PmosColors.darkCardBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: PmosColors.darkCardBackground,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: PmosColors.darkSoftPinkSurface,
        headerForegroundColor: PmosColors.darkPrimaryText,
        todayBorder: const BorderSide(
          color: PmosColors.darkPrimaryAccent,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PmosColors.darkPrimaryAccent,
          foregroundColor: PmosColors.darkBackground,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PmosColors.darkPrimaryText,
          side: const BorderSide(
            color: PmosColors.darkPrimaryAccent,
            width: 1.3,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PmosColors.darkPrimaryAccent,
        ),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PmosColors.darkSelectedState;
          }
          return PmosColors.darkUnselectedState;
        }),
        checkmarkColor: PmosColors.darkBackground,
        deleteIconColor: PmosColors.darkSecondaryText,
        iconTheme: const IconThemeData(
          color: PmosColors.darkPrimaryAccent,
          size: 16,
        ),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return PmosColors.darkBackground;
            }
            return PmosColors.darkPrimaryText;
          }),
        ),
        secondaryLabelStyle: const TextStyle(
          color: PmosColors.darkBackground,
          fontWeight: FontWeight.w600,
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const BorderSide(color: PmosColors.darkPrimaryAccent);
          }
          return const BorderSide(color: PmosColors.darkBorder);
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return PmosColors.darkSecondaryText.withValues(alpha: 0.45);
          }
          if (states.contains(WidgetState.selected)) {
            return PmosColors.darkBackground;
          }
          return PmosColors.darkPrimaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return PmosColors.darkCardBackground;
          }
          if (states.contains(WidgetState.selected)) {
            return PmosColors.darkPrimaryAccent;
          }
          return PmosColors.darkUnselectedState;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PmosColors.darkPrimaryAccent;
          }
          return PmosColors.darkSecondaryText;
        }),
        trackOutlineWidth: const WidgetStatePropertyAll<double>(1.8),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PmosColors.darkPrimaryAccent;
          }
          return Colors.transparent;
        }),
        checkColor: const WidgetStatePropertyAll(PmosColors.darkBackground),
        side: const BorderSide(color: PmosColors.darkSecondaryText, width: 1.6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PmosColors.darkCardBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PmosColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PmosColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: PmosColors.darkPrimaryAccent,
            width: 1.8,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: PmosColors.darkPrimaryAccent,
        contentTextStyle: const TextStyle(
          color: PmosColors.darkBackground,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: const DividerThemeData(
        color: PmosColors.darkBorder,
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: PmosColors.darkPrimaryAccent,
        linearTrackColor: PmosColors.darkSoftPinkSurface,
      ),
    );
  }

  static ThemeData themeFor(Brightness brightness) {
    return brightness == Brightness.dark ? dark() : light();
  }
}

/// Applies the PMOS Pink theme subtree exclusively inside PMOS Assessment pages
/// and internal dialogs without changing Flora's global purple theme.
class PmosThemeScope extends StatelessWidget {
  const PmosThemeScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Theme(
      data: PmosThemeConfig.themeFor(brightness),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: PmosThemeConfig.overlayStyleFor(brightness),
        sized: false,
        child: child,
      ),
    );
  }
}
