import 'package:material_ui/material_ui.dart';

import 'app_constants.dart';

/// Flora brand colour palette.
/// Purple is dominant, pink is used for subtle highlights, and blue is used sparingly.
abstract final class FloraColors {
  // Primary purple shades
  static const Color deepViolet = Color(0xFF54247A);
  static const Color royalPurple = Color(0xFF7040A1);
  static const Color orchidPurple = Color(0xFF9162C3);
  static const Color lavender = Color(0xFFB69AD9);
  static const Color lightLavender = Color(0xFFDCCCF0);
  static const Color paleLilac = Color(0xFFF1EAF8);
  static const Color warmLavender = Color(0xFFE3D1FF);

  // Pink shades
  static const Color dustyRose = Color(0xFFC982A8);
  static const Color softPink = Color(0xFFE6B6D0);
  static const Color blush = Color(0xFFF7E5EF);

  // Blue accents (used sparingly)
  static const Color periwinkle = Color(0xFF8798D4);
  static const Color powderBlue = Color(0xFFC8D6F0);

  // Neutral colours
  static const Color warmWhite = Color(0xFFFFFCFE);
  static const Color offWhite = Color(0xFFF8F5FA);
  static const Color lightGrey = Color(0xFFEAE6EF);
  static const Color darkText = Color(0xFF30263A);
  static const Color secondaryText = Color(0xFF81758C);

  // Dark/Evening theme complementary neutrals (staying true to Flora's calm plum palette)
  static const Color eveningBackground = Color(0xFF1B1423);
  static const Color eveningSurface = Color(0xFF251C30);
  static const Color eveningCard = Color(0xFF2E233B);
  static const Color eveningBorder = Color(0xFF423454);
  static const Color eveningText = Color(0xFFF5EFFA);
  static const Color eveningSecondaryText = Color(0xFFB8A9C7);

  // Gradients
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      paleLilac,
      blush,
    ],
  );

  static const LinearGradient deepFloralGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      deepViolet,
      royalPurple,
      orchidPurple,
    ],
  );

  static const LinearGradient softLavenderGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      warmLavender,
      Color(0xFFECDFFF),
      paleLilac,
    ],
  );

  /// Representative visual swatch colour for each selectable [BloodColor].
  static Color bloodColorSwatch(BloodColor color) {
    return switch (color) {
      BloodColor.brightRed => const Color(0xFFD32F2F),
      BloodColor.darkRed => const Color(0xFF7B1622),
      BloodColor.pink => const Color(0xFFF08CAE),
      BloodColor.brown => const Color(0xFF8B5233),
      BloodColor.darkBrown => const Color(0xFF4A281A),
      BloodColor.orange => const Color(0xFFE86F28),
      BloodColor.grey => const Color(0xFF8C8C94),
      BloodColor.other || BloodColor.notSure => const Color(0xFFC5BDD0),
    };
  }
}
