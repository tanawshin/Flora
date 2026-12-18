import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/flora_colors.dart';

/// Material 3 theme configuration for Flora.
abstract final class FloraTheme {
  static SystemUiOverlayStyle overlayStyleFor(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: FloraColors.eveningSurface,
        systemNavigationBarIconBrightness: Brightness.light,
      );
    }
    return SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: FloraColors.warmLavender,
      systemNavigationBarIconBrightness: Brightness.dark,
    );
  }
  static TextTheme _buildTextTheme(TextTheme base, Color primary, Color muted) {
    // Use Nunito for gentle, rounded, readable typography.
    // Disable runtime HTTP fetching if offline so fonts degrade gracefully.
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
      bodyLarge: nunito.bodyLarge?.copyWith(
        color: primary,
        height: 1.45,
      ),
      bodyMedium: nunito.bodyMedium?.copyWith(
        color: primary,
        height: 1.45,
      ),
      bodySmall: nunito.bodySmall?.copyWith(
        color: muted,
        height: 1.4,
      ),
      labelLarge: nunito.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );
  }

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: FloraColors.deepViolet,
      onPrimary: FloraColors.warmWhite,
      primaryContainer: FloraColors.lightLavender,
      onPrimaryContainer: FloraColors.deepViolet,
      secondary: FloraColors.dustyRose,
      onSecondary: FloraColors.warmWhite,
      secondaryContainer: FloraColors.blush,
      onSecondaryContainer: FloraColors.deepViolet,
      tertiary: FloraColors.periwinkle,
      onTertiary: FloraColors.warmWhite,
      tertiaryContainer: FloraColors.powderBlue,
      onTertiaryContainer: FloraColors.darkText,
      error: Color(0xFFB33A5B),
      onError: FloraColors.warmWhite,
      surface: FloraColors.paleLilac,
      onSurface: FloraColors.darkText,
      surfaceContainerLowest: FloraColors.warmWhite,
      surfaceContainerLow: FloraColors.offWhite,
      surfaceContainer: FloraColors.paleLilac,
      surfaceContainerHigh: FloraColors.lightLavender,
      surfaceContainerHighest: FloraColors.lightGrey,
      onSurfaceVariant: FloraColors.secondaryText,
      outline: FloraColors.lightGrey,
      outlineVariant: FloraColors.lightLavender,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: FloraColors.warmLavender,
    );

    return base.copyWith(
      textTheme: _buildTextTheme(
        base.textTheme,
        FloraColors.darkText,
        FloraColors.secondaryText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: FloraColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlayStyleFor(Brightness.light),
      ),
      cardTheme: CardThemeData(
        color: FloraColors.paleLilac,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: FloraColors.lightLavender, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: FloraColors.offWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return FloraColors.secondaryText.withValues(alpha: 0.45);
          }
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return const Color(0xFF5D4D70);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return FloraColors.lightGrey;
          }
          if (states.contains(WidgetState.selected)) {
            return FloraColors.deepViolet;
          }
          return const Color(0xFFD5CAE4);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return FloraColors.secondaryText.withValues(alpha: 0.35);
          }
          if (states.contains(WidgetState.selected)) {
            return FloraColors.deepViolet;
          }
          return const Color(0xFF7B6B8E);
        }),
        trackOutlineWidth: const WidgetStatePropertyAll<double>(1.8),
        overlayColor: WidgetStatePropertyAll(
          FloraColors.orchidPurple.withValues(alpha: 0.16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: FloraColors.deepViolet,
          foregroundColor: FloraColors.warmWhite,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: FloraColors.deepViolet,
          side: const BorderSide(color: FloraColors.lavender, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: FloraColors.royalPurple,
        ),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return FloraColors.deepViolet;
          }
          return FloraColors.warmWhite;
        }),
        checkmarkColor: Colors.white,
        deleteIconColor: FloraColors.secondaryText,
        iconTheme: const IconThemeData(color: FloraColors.deepViolet, size: 16),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return FloraColors.darkText;
          }),
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const BorderSide(color: FloraColors.deepViolet);
          }
          return const BorderSide(color: FloraColors.lightLavender);
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return FloraColors.deepViolet;
            }
            return FloraColors.warmWhite;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return FloraColors.darkText;
          }),
          iconColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return FloraColors.deepViolet;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const BorderSide(color: FloraColors.deepViolet);
            }
            return const BorderSide(color: FloraColors.lightLavender);
          }),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FloraColors.warmWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: FloraColors.lightLavender),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: FloraColors.lightLavender),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: FloraColors.royalPurple,
            width: 1.8,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 62,
        labelPadding: const EdgeInsets.only(top: 1),
        backgroundColor: FloraColors.warmLavender,
        indicatorColor: FloraColors.deepViolet,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: FloraColors.warmWhite, size: 20);
          }
          return IconThemeData(
            color: FloraColors.darkText.withValues(alpha: 0.64),
            size: 20,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: FloraColors.deepViolet,
              fontWeight: FontWeight.w700,
              fontSize: 10.5,
              letterSpacing: -0.2,
            );
          }
          return TextStyle(
            color: FloraColors.darkText.withValues(alpha: 0.64),
            fontWeight: FontWeight.w500,
            fontSize: 10.5,
            letterSpacing: -0.2,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: FloraColors.warmLavender,
        indicatorColor: FloraColors.warmWhite,
        selectedIconTheme: const IconThemeData(color: FloraColors.deepViolet),
        unselectedIconTheme: IconThemeData(
          color: FloraColors.darkText.withValues(alpha: 0.72),
        ),
        selectedLabelTextStyle: const TextStyle(
          color: FloraColors.deepViolet,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: FloraColors.darkText.withValues(alpha: 0.72),
          fontWeight: FontWeight.w500,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: FloraColors.lightGrey,
        thickness: 1,
      ),
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: FloraColors.lavender,
      onPrimary: FloraColors.eveningBackground,
      primaryContainer: FloraColors.deepViolet,
      onPrimaryContainer: FloraColors.paleLilac,
      secondary: FloraColors.softPink,
      onSecondary: FloraColors.eveningBackground,
      secondaryContainer: Color(0xFF4B2B44),
      onSecondaryContainer: FloraColors.blush,
      tertiary: FloraColors.powderBlue,
      onTertiary: FloraColors.eveningBackground,
      tertiaryContainer: Color(0xFF2D3656),
      onTertiaryContainer: FloraColors.powderBlue,
      error: Color(0xFFF08AA4),
      onError: FloraColors.eveningBackground,
      surface: FloraColors.eveningSurface,
      onSurface: FloraColors.eveningText,
      surfaceContainerLowest: FloraColors.eveningBackground,
      surfaceContainerLow: FloraColors.eveningSurface,
      surfaceContainer: FloraColors.eveningCard,
      surfaceContainerHigh: Color(0xFF392C4A),
      surfaceContainerHighest: FloraColors.eveningBorder,
      onSurfaceVariant: FloraColors.eveningSecondaryText,
      outline: FloraColors.eveningBorder,
      outlineVariant: FloraColors.eveningCard,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: FloraColors.eveningBackground,
    );

    return base.copyWith(
      textTheme: _buildTextTheme(
        base.textTheme,
        FloraColors.eveningText,
        FloraColors.eveningSecondaryText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: FloraColors.eveningText,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: overlayStyleFor(Brightness.dark),
      ),
      cardTheme: CardThemeData(
        color: FloraColors.eveningCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: FloraColors.eveningBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: FloraColors.eveningCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return FloraColors.eveningSecondaryText.withValues(alpha: 0.45);
          }
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return FloraColors.paleLilac;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return FloraColors.eveningSurface;
          }
          if (states.contains(WidgetState.selected)) {
            return FloraColors.royalPurple;
          }
          return const Color(0xFF473A5B);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return FloraColors.eveningBorder;
          }
          if (states.contains(WidgetState.selected)) {
            return FloraColors.lavender;
          }
          return FloraColors.eveningSecondaryText;
        }),
        trackOutlineWidth: const WidgetStatePropertyAll<double>(1.8),
        overlayColor: WidgetStatePropertyAll(
          FloraColors.lavender.withValues(alpha: 0.18),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: FloraColors.paleLilac,
          side: const BorderSide(color: FloraColors.lavender, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: FloraColors.lavender,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: FloraColors.royalPurple,
          foregroundColor: FloraColors.warmWhite,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FloraColors.eveningSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: FloraColors.eveningBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: FloraColors.eveningBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: FloraColors.lavender,
            width: 1.8,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return FloraColors.royalPurple;
          }
          return FloraColors.eveningSurface;
        }),
        checkmarkColor: Colors.white,
        deleteIconColor: FloraColors.eveningSecondaryText,
        iconTheme: const IconThemeData(color: FloraColors.lavender, size: 16),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return FloraColors.eveningText;
          }),
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const BorderSide(color: FloraColors.lavender);
          }
          return const BorderSide(color: FloraColors.eveningBorder);
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return FloraColors.royalPurple;
            }
            return FloraColors.eveningSurface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return FloraColors.eveningText;
          }),
          iconColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return FloraColors.lavender;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const BorderSide(color: FloraColors.lavender);
            }
            return const BorderSide(color: FloraColors.eveningBorder);
          }),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 62,
        labelPadding: const EdgeInsets.only(top: 1),
        backgroundColor: FloraColors.eveningSurface,
        indicatorColor: FloraColors.deepViolet,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: FloraColors.paleLilac, size: 20);
          }
          return const IconThemeData(
            color: FloraColors.eveningSecondaryText,
            size: 20,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: FloraColors.paleLilac,
              fontWeight: FontWeight.w700,
              fontSize: 10.5,
              letterSpacing: -0.25,
            );
          }
          return const TextStyle(
            color: FloraColors.eveningSecondaryText,
            fontWeight: FontWeight.w500,
            fontSize: 10.5,
            letterSpacing: -0.25,
          );
        }),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: FloraColors.eveningSurface,
        indicatorColor: FloraColors.deepViolet,
        selectedIconTheme: IconThemeData(color: FloraColors.paleLilac),
        unselectedIconTheme:
            IconThemeData(color: FloraColors.eveningSecondaryText),
        selectedLabelTextStyle: TextStyle(
          color: FloraColors.paleLilac,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: FloraColors.eveningSecondaryText,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
