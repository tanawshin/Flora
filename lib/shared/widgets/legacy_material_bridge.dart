// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy_material;
import 'package:material_ui/material_ui.dart';

/// Bridges `package:material_ui` to `package:flutter/material.dart` for
/// third-party widgets (such as `table_calendar`) that still look up a legacy
/// `Material` and `Theme` ancestor internally.
class LegacyMaterialBridge extends StatelessWidget {
  const LegacyMaterialBridge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return legacy_material.Theme(
      data: isDark
          ? legacy_material.ThemeData.dark(useMaterial3: true)
          : legacy_material.ThemeData.light(useMaterial3: true),
      child: legacy_material.Material(
        type: legacy_material.MaterialType.transparency,
        child: child,
      ),
    );
  }
}
