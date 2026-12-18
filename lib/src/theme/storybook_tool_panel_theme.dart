import 'package:material_ui/material_ui.dart';

/// Immutable theme model for the DevicePreview tool panels (left attributes panel
/// and right settings panel).
///
/// Only non-null fields override the base [ThemeData] derived from the active
/// toolbar theme. Null fields preserve the base.
///
/// See also:
/// - [StorybookToolPanelThemeScope], which provides this theme to descendants.
@immutable
class StorybookToolPanelTheme {
  const StorybookToolPanelTheme({
    this.backgroundColor,
    this.textColor,
    this.iconColor,
    this.borderColor,
    this.borderWidth = 0.0,
    this.borderRadius = BorderRadius.zero,
    this.textStyle,
    this.titleStyle,
    this.appBarTitle,
    this.showDivider = false,
    this.dividerColor,
    this.dividerThickness = 1.0,
  });

  /// Default theme with no overrides.
  ///
  /// All color/style/title fields are null and non-null defaults are:
  /// [borderWidth] = 0.0, [borderRadius] = [BorderRadius.zero],
  /// [showDivider] = false, [dividerThickness] = 1.0.
  static const StorybookToolPanelTheme defaults = StorybookToolPanelTheme();

  /// Panel background color (Scaffold/AppBar). Null preserves the base.
  ///
  /// Quando definido, também define o canvas do device preview (atrás do
  /// frame), a menos que [DevicePreview.backgroundColor] seja passado.
  final Color? backgroundColor;

  /// Base text color for panel content. Null preserves the base.
  final Color? textColor;

  /// Icon color for panel content. Null preserves the base.
  final Color? iconColor;

  /// External border color. Null means no border override.
  final Color? borderColor;

  /// External border width. 0.0 means no border.
  final double borderWidth;

  /// External border radius.
  final BorderRadius borderRadius;

  /// Base text style merged into the panel text theme. Null preserves the base.
  final TextStyle? textStyle;

  /// AppBar title text style. Null falls back to `StorybookTheme`.
  final TextStyle? titleStyle;

  /// AppBar title text. Null falls back to `StorybookTheme`.
  final String? appBarTitle;

  /// Whether internal dividers are shown.
  final bool showDivider;

  /// Divider color. Null preserves the base.
  final Color? dividerColor;

  /// Divider thickness.
  final double dividerThickness;

  /// Creates a copy with the given fields replaced.
  StorybookToolPanelTheme copyWith({
    Color? backgroundColor,
    Color? textColor,
    Color? iconColor,
    Color? borderColor,
    double? borderWidth,
    BorderRadius? borderRadius,
    TextStyle? textStyle,
    TextStyle? titleStyle,
    String? appBarTitle,
    bool? showDivider,
    Color? dividerColor,
    double? dividerThickness,
  }) {
    return StorybookToolPanelTheme(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      textColor: textColor ?? this.textColor,
      iconColor: iconColor ?? this.iconColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      borderRadius: borderRadius ?? this.borderRadius,
      textStyle: textStyle ?? this.textStyle,
      titleStyle: titleStyle ?? this.titleStyle,
      appBarTitle: appBarTitle ?? this.appBarTitle,
      showDivider: showDivider ?? this.showDivider,
      dividerColor: dividerColor ?? this.dividerColor,
      dividerThickness: dividerThickness ?? this.dividerThickness,
    );
  }

  /// Applies non-null overrides to [base], preserving unspecified base values.
  ///
  /// - [backgroundColor] is applied to `scaffoldBackgroundColor` and
  ///   `appBarTheme.backgroundColor`.
  /// - [textColor] is applied to the text theme colors.
  /// - [iconColor] is applied to `iconTheme.color`.
  /// - [textStyle] is merged as a base into the text theme.
  ///
  /// Border and divider fields are intentionally not applied here; they are
  /// composed by the panel widget.
  ThemeData applyTo(ThemeData base) {
    var result = base;

    if (backgroundColor != null) {
      result = result.copyWith(
        scaffoldBackgroundColor: backgroundColor,
        appBarTheme: result.appBarTheme.copyWith(
          backgroundColor: backgroundColor,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          foregroundColor: textColor ?? iconColor,
          iconTheme: iconColor != null
              ? IconThemeData(color: iconColor)
              : result.appBarTheme.iconTheme,
        ),
      );
    }

    if (textStyle != null || textColor != null) {
      var textTheme = result.textTheme;
      final baseStyle = textStyle;
      if (baseStyle != null) {
        textTheme = textTheme.copyWith(
          displayLarge: textTheme.displayLarge?.merge(baseStyle) ?? baseStyle,
          displayMedium: textTheme.displayMedium?.merge(baseStyle) ?? baseStyle,
          displaySmall: textTheme.displaySmall?.merge(baseStyle) ?? baseStyle,
          headlineLarge: textTheme.headlineLarge?.merge(baseStyle) ?? baseStyle,
          headlineMedium:
              textTheme.headlineMedium?.merge(baseStyle) ?? baseStyle,
          headlineSmall: textTheme.headlineSmall?.merge(baseStyle) ?? baseStyle,
          titleLarge: textTheme.titleLarge?.merge(baseStyle) ?? baseStyle,
          titleMedium: textTheme.titleMedium?.merge(baseStyle) ?? baseStyle,
          titleSmall: textTheme.titleSmall?.merge(baseStyle) ?? baseStyle,
          bodyLarge: textTheme.bodyLarge?.merge(baseStyle) ?? baseStyle,
          bodyMedium: textTheme.bodyMedium?.merge(baseStyle) ?? baseStyle,
          bodySmall: textTheme.bodySmall?.merge(baseStyle) ?? baseStyle,
          labelLarge: textTheme.labelLarge?.merge(baseStyle) ?? baseStyle,
          labelMedium: textTheme.labelMedium?.merge(baseStyle) ?? baseStyle,
          labelSmall: textTheme.labelSmall?.merge(baseStyle) ?? baseStyle,
        );
      }
      if (textColor != null) {
        textTheme = textTheme.apply(
          bodyColor: textColor,
          displayColor: textColor,
        );
      }
      result = result.copyWith(textTheme: textTheme);
    }

    if (iconColor != null) {
      result = result.copyWith(
        iconTheme: result.iconTheme.copyWith(color: iconColor),
      );
    }

    return result;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StorybookToolPanelTheme &&
        other.backgroundColor == backgroundColor &&
        other.textColor == textColor &&
        other.iconColor == iconColor &&
        other.borderColor == borderColor &&
        other.borderWidth == borderWidth &&
        other.borderRadius == borderRadius &&
        other.textStyle == textStyle &&
        other.titleStyle == titleStyle &&
        other.appBarTitle == appBarTitle &&
        other.showDivider == showDivider &&
        other.dividerColor == dividerColor &&
        other.dividerThickness == dividerThickness;
  }

  @override
  int get hashCode {
    return Object.hash(
      backgroundColor,
      textColor,
      iconColor,
      borderColor,
      borderWidth,
      borderRadius,
      textStyle,
      titleStyle,
      appBarTitle,
      showDivider,
      dividerColor,
      dividerThickness,
    );
  }
}
