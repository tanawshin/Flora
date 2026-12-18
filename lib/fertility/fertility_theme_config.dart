import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Independent Peach & Terracotta colour palette scoped exclusively to the
/// Ovulation & Fertility module and its calendar event indicators.
/// Never leaks into Flora's lavender/purple UI, PMOS pink, or Pregnancy Sage & Ivory.
abstract final class FertilityColors {
  // Light Mode Palette
  static const Color lightBackground = Color(0xFFFFF7F0);
  static const Color lightSecondaryBackground = Color(0xFFFCEBDD);
  static const Color lightPrimaryAccent = Color(0xFFC76F50);
  static const Color lightSecondaryAccent = Color(0xFFE9A58A);
  static const Color lightActiveSelection = Color(0xFFB95F43);
  static const Color lightHighlightBackground = Color(0xFFF5D5C5);
  static const Color lightPrimaryText = Color(0xFF49352F);
  static const Color lightSecondaryText = Color(0xFF896F65);
  static const Color lightBorder = Color(0xFFEBD5C8);
  static const Color lightCardBackground = Color(0xFFFFFFFF);

  // Dark Mode Palette
  static const Color darkBackground = Color(0xFF211A19);
  static const Color darkSecondaryBackground = Color(0xFF302321);
  static const Color darkPrimaryAccent = Color(0xFFE5A087);
  static const Color darkSecondaryAccent = Color(0xFFBC755E);
  static const Color darkActiveSelection = Color(0xFFF0B49B);
  static const Color darkHighlightBackground = Color(0xFF49312B);
  static const Color darkPrimaryText = Color(0xFFF9EDE7);
  static const Color darkSecondaryText = Color(0xFFC5AAA0);
  static const Color darkBorder = Color(0xFF59413A);
}

abstract final class FertilityThemeConfig {
  static SystemUiOverlayStyle overlayStyleFor(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: FertilityColors.darkSecondaryBackground,
        systemNavigationBarIconBrightness: Brightness.light,
      );
    }
    return SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: FertilityColors.lightSecondaryBackground,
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
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: FertilityColors.lightActiveSelection,
      onPrimary: Colors.white,
      primaryContainer: FertilityColors.lightHighlightBackground,
      onPrimaryContainer: FertilityColors.lightPrimaryText,
      secondary: FertilityColors.lightPrimaryAccent,
      onSecondary: Colors.white,
      secondaryContainer: FertilityColors.lightSecondaryBackground,
      onSecondaryContainer: FertilityColors.lightPrimaryText,
      tertiary: FertilityColors.lightSecondaryAccent,
      onTertiary: FertilityColors.lightPrimaryText,
      tertiaryContainer: FertilityColors.lightHighlightBackground,
      onTertiaryContainer: FertilityColors.lightPrimaryText,
      error: Color(0xFFA63A2E),
      onError: Colors.white,
      surface: FertilityColors.lightCardBackground,
      onSurface: FertilityColors.lightPrimaryText,
      surfaceContainerLowest: FertilityColors.lightCardBackground,
      surfaceContainerLow: FertilityColors.lightBackground,
      surfaceContainer: FertilityColors.lightSecondaryBackground,
      surfaceContainerHigh: FertilityColors.lightHighlightBackground,
      surfaceContainerHighest: FertilityColors.lightBorder,
      onSurfaceVariant: FertilityColors.lightSecondaryText,
      outline: FertilityColors.lightBorder,
      outlineVariant: FertilityColors.lightBorder,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: FertilityColors.lightBackground,
    );

    return base.copyWith(
      textTheme: _buildTextTheme(
        base.textTheme,
        FertilityColors.lightPrimaryText,
        FertilityColors.lightSecondaryText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: FertilityColors.lightBackground,
        foregroundColor: FertilityColors.lightPrimaryText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlayStyleFor(Brightness.light),
      ),
      cardTheme: CardThemeData(
        color: FertilityColors.lightCardBackground,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: FertilityColors.lightBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: FertilityColors.lightCardBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: FertilityColors.lightCardBackground,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: FertilityColors.lightSecondaryBackground,
        headerForegroundColor: FertilityColors.lightPrimaryText,
        todayBorder: const BorderSide(
          color: FertilityColors.lightActiveSelection,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: FertilityColors.lightCardBackground,
        dialBackgroundColor: FertilityColors.lightSecondaryBackground,
        dialHandColor: FertilityColors.lightActiveSelection,
        hourMinuteColor: FertilityColors.lightHighlightBackground,
        hourMinuteTextColor: FertilityColors.lightPrimaryText,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: FertilityColors.lightPrimaryText,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: const TextStyle(color: FertilityColors.lightBackground),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: FertilityColors.lightActiveSelection,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: FertilityColors.lightPrimaryText,
          side: const BorderSide(
            color: FertilityColors.lightPrimaryAccent,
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
          foregroundColor: FertilityColors.lightActiveSelection,
        ),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return FertilityColors.lightActiveSelection;
          }
          return FertilityColors.lightSecondaryBackground;
        }),
        checkmarkColor: Colors.white,
        deleteIconColor: FertilityColors.lightSecondaryText,
        iconTheme: const IconThemeData(
          color: FertilityColors.lightActiveSelection,
          size: 16,
        ),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return FertilityColors.lightPrimaryText;
          }),
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const BorderSide(color: FertilityColors.lightActiveSelection);
          }
          return const BorderSide(color: FertilityColors.lightBorder);
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return FertilityColors.lightSecondaryText.withValues(alpha: 0.45);
          }
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return FertilityColors.lightActiveSelection;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return FertilityColors.lightSecondaryBackground;
          }
          if (states.contains(WidgetState.selected)) {
            return FertilityColors.lightActiveSelection;
          }
          return const Color(0xFFE7CFC1);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return FertilityColors.lightActiveSelection;
          }
          return FertilityColors.lightPrimaryAccent;
        }),
        trackOutlineWidth: const WidgetStatePropertyAll<double>(1.8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FertilityColors.lightBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: FertilityColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: FertilityColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: FertilityColors.lightActiveSelection,
            width: 1.8,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: FertilityColors.lightActiveSelection,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: const DividerThemeData(
        color: FertilityColors.lightBorder,
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: FertilityColors.lightActiveSelection,
        linearTrackColor: FertilityColors.lightHighlightBackground,
      ),
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: FertilityColors.darkActiveSelection,
      onPrimary: FertilityColors.darkBackground,
      primaryContainer: FertilityColors.darkHighlightBackground,
      onPrimaryContainer: FertilityColors.darkPrimaryText,
      secondary: FertilityColors.darkPrimaryAccent,
      onSecondary: FertilityColors.darkBackground,
      secondaryContainer: FertilityColors.darkSecondaryBackground,
      onSecondaryContainer: FertilityColors.darkPrimaryText,
      tertiary: FertilityColors.darkSecondaryAccent,
      onTertiary: FertilityColors.darkBackground,
      tertiaryContainer: FertilityColors.darkHighlightBackground,
      onTertiaryContainer: FertilityColors.darkPrimaryText,
      error: Color(0xFFEFA89B),
      onError: FertilityColors.darkBackground,
      surface: FertilityColors.darkSecondaryBackground,
      onSurface: FertilityColors.darkPrimaryText,
      surfaceContainerLowest: FertilityColors.darkBackground,
      surfaceContainerLow: FertilityColors.darkSecondaryBackground,
      surfaceContainer: FertilityColors.darkSecondaryBackground,
      surfaceContainerHigh: FertilityColors.darkHighlightBackground,
      surfaceContainerHighest: FertilityColors.darkBorder,
      onSurfaceVariant: FertilityColors.darkSecondaryText,
      outline: FertilityColors.darkBorder,
      outlineVariant: FertilityColors.darkBorder,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: FertilityColors.darkBackground,
    );

    return base.copyWith(
      textTheme: _buildTextTheme(
        base.textTheme,
        FertilityColors.darkPrimaryText,
        FertilityColors.darkSecondaryText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: FertilityColors.darkBackground,
        foregroundColor: FertilityColors.darkPrimaryText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlayStyleFor(Brightness.dark),
      ),
      cardTheme: CardThemeData(
        color: FertilityColors.darkSecondaryBackground,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: FertilityColors.darkBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: FertilityColors.darkSecondaryBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: FertilityColors.darkSecondaryBackground,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: FertilityColors.darkHighlightBackground,
        headerForegroundColor: FertilityColors.darkPrimaryText,
        todayBorder: const BorderSide(
          color: FertilityColors.darkActiveSelection,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: FertilityColors.darkSecondaryBackground,
        dialBackgroundColor: FertilityColors.darkBackground,
        dialHandColor: FertilityColors.darkActiveSelection,
        hourMinuteColor: FertilityColors.darkHighlightBackground,
        hourMinuteTextColor: FertilityColors.darkPrimaryText,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: FertilityColors.darkHighlightBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: FertilityColors.darkBorder),
        ),
        textStyle: const TextStyle(color: FertilityColors.darkPrimaryText),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: FertilityColors.darkActiveSelection,
          foregroundColor: FertilityColors.darkBackground,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: FertilityColors.darkPrimaryText,
          side: const BorderSide(
            color: FertilityColors.darkPrimaryAccent,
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
          foregroundColor: FertilityColors.darkActiveSelection,
        ),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return FertilityColors.darkActiveSelection;
          }
          return FertilityColors.darkBackground;
        }),
        checkmarkColor: FertilityColors.darkBackground,
        deleteIconColor: FertilityColors.darkSecondaryText,
        iconTheme: const IconThemeData(
          color: FertilityColors.darkPrimaryAccent,
          size: 16,
        ),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return FertilityColors.darkBackground;
            }
            return FertilityColors.darkPrimaryText;
          }),
        ),
        secondaryLabelStyle: const TextStyle(
          color: FertilityColors.darkBackground,
          fontWeight: FontWeight.w600,
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const BorderSide(color: FertilityColors.darkActiveSelection);
          }
          return const BorderSide(color: FertilityColors.darkBorder);
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return FertilityColors.darkSecondaryText.withValues(alpha: 0.45);
          }
          if (states.contains(WidgetState.selected)) {
            return FertilityColors.darkBackground;
          }
          return FertilityColors.darkPrimaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return FertilityColors.darkBackground;
          }
          if (states.contains(WidgetState.selected)) {
            return FertilityColors.darkActiveSelection;
          }
          return FertilityColors.darkHighlightBackground;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return FertilityColors.darkActiveSelection;
          }
          return FertilityColors.darkSecondaryText;
        }),
        trackOutlineWidth: const WidgetStatePropertyAll<double>(1.8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FertilityColors.darkBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: FertilityColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: FertilityColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: FertilityColors.darkActiveSelection,
            width: 1.8,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: FertilityColors.darkActiveSelection,
        contentTextStyle: const TextStyle(
          color: FertilityColors.darkBackground,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: const DividerThemeData(
        color: FertilityColors.darkBorder,
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: FertilityColors.darkActiveSelection,
        linearTrackColor: FertilityColors.darkHighlightBackground,
      ),
    );
  }

  static ThemeData themeFor(Brightness brightness) {
    return brightness == Brightness.dark ? dark() : light();
  }
}

/// Applies the independent Peach & Terracotta theme subtree + system overlay
/// styling strictly inside the Ovulation & Fertility module.
class FertilityThemeScope extends StatelessWidget {
  const FertilityThemeScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Theme(
      data: FertilityThemeConfig.themeFor(brightness),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: FertilityThemeConfig.overlayStyleFor(brightness),
        sized: false,
        child: child,
      ),
    );
  }
}
