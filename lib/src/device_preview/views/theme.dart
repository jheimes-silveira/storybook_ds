// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:storybook_ds/src/device_preview/state/state.dart';
import 'package:storybook_ds/src/theme/storybook_toolbar_colors.dart';

extension ThemeBackgroundExtension on DevicePreviewBackgroundThemeData {
  static final _dark = ThemeData.dark();
  static final _light = ThemeData.light();

  /// Converts a [DevicePreviewBackgroundThemeData] to a [ThemeData].
  ThemeData asThemeData() {
    switch (this) {
      case DevicePreviewBackgroundThemeData.dark:
        return _dark;
      case DevicePreviewBackgroundThemeData.light:
        return _light;
    }
  }
}

extension ThemeToolbarExtension on DevicePreviewToolBarThemeData {
  static final _dark = _buildDark();
  static final _light = _buildLight();

  /// Converts a [DevicePreviewToolBarThemeData] to a [ThemeData].
  ///
  /// Uses [StorybookToolbarColors] when available, otherwise falls back to defaults.
  ThemeData asThemeData() {
    switch (this) {
      case DevicePreviewToolBarThemeData.dark:
        return _dark;
      case DevicePreviewToolBarThemeData.light:
        return _light;
    }
  }

  static ThemeData _buildDark() {
    final base = ThemeData.dark();
    const colors = StorybookToolbarColors(
      color: Colors.white,
      onColor: Colors.black,
      surface: Color(0xFF303030),
      onSurface: Colors.white,
    );
    return base.copyWith(
      colorScheme: ColorScheme.dark(
        primary: colors.color,
        secondary: colors.color,
      ),
      primaryColor: colors.color,
      primaryColorDark: colors.color,
      highlightColor: colors.color.withValues(alpha: 0.1),
      sliderTheme: base.sliderTheme.copyWith(
        thumbColor: colors.color,
        activeTrackColor: colors.color.withValues(alpha: 0.7),
        inactiveTrackColor: colors.color.withValues(alpha: 0.12),
        activeTickMarkColor: colors.color,
        inactiveTickMarkColor: colors.color,
        overlayColor: colors.color.withValues(alpha: 0.12),
      ),
    );
  }

  static ThemeData _buildLight() {
    final base = ThemeData.light();
    const colors = StorybookToolbarColors(
      color: Colors.black,
      onColor: Colors.white,
      surface: Color(0xFFF5F5F5),
      onSurface: Color(0xFF212121),
    );
    return base.copyWith(
      colorScheme: ColorScheme.light(
        primary: colors.color,
        secondary: colors.color,
      ),
      primaryColor: colors.color,
      primaryColorDark: colors.color,
      highlightColor: colors.color,
      sliderTheme: base.sliderTheme.copyWith(
        thumbColor: colors.color,
        activeTrackColor: colors.color.withValues(alpha: 0.7),
        inactiveTrackColor: colors.color.withValues(alpha: 0.12),
        activeTickMarkColor: colors.color,
        inactiveTickMarkColor: colors.color,
        overlayColor: colors.color.withValues(alpha: 0.12),
      ),
    );
  }
}
