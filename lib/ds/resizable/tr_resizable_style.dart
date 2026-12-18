import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/ds/resizable/tr_focused_outline_style.dart';

/// Visual and interaction configuration for [TrResizable].
@immutable
final class TrResizableStyle {
  /// Creates a [TrResizableStyle].
  const TrResizableStyle({
    required this.dividerColor,
    required this.activeDividerColor,
    required this.handleColor,
    required this.handleBackgroundColor,
    required this.borderRadius,
    required this.focusedOutlineStyle,
    this.dividerThickness = 2.0,
    this.handleWidth = 4.0,
    this.handleLength = 32.0,
    this.handleHitExtent = 32.0,
    this.keyboardStep = 16.0,
  })  : assert(
            dividerThickness >= 0.0, 'dividerThickness must not be negative'),
        assert(handleWidth >= 0.0, 'handleWidth must not be negative'),
        assert(handleLength >= 0.0, 'handleLength must not be negative'),
        assert(handleHitExtent > 0.0, 'handleHitExtent must be positive'),
        assert(keyboardStep > 0.0, 'keyboardStep must be positive');

  /// Derives a [TrResizableStyle] from [theme].
  factory TrResizableStyle.inherit(ThemeData theme) {
    final colors = theme.colorScheme;
    return TrResizableStyle(
      dividerColor: colors.outlineVariant,
      activeDividerColor: colors.primary,
      handleColor: colors.onSurfaceVariant,
      handleBackgroundColor: colors.surfaceContainerHighest,
      borderRadius: const BorderRadius.all(Radius.circular(999)),
      focusedOutlineStyle: TrFocusedOutlineStyle.inherit(theme),
    );
  }

  /// Idle color of the divider line separating panels.
  final Color dividerColor;

  /// Highlight color of the divider line when hovered, focused, or dragged.
  final Color activeDividerColor;

  /// Color of the centered drag grip pill.
  final Color handleColor;

  /// Background color behind the drag grip pill.
  final Color handleBackgroundColor;

  /// Corner radius of the drag grip pill.
  final BorderRadiusGeometry borderRadius;

  /// Focus outline configuration applied when a handle is keyboard-focused.
  final TrFocusedOutlineStyle focusedOutlineStyle;

  /// Visual stroke thickness of the divider line.
  final double dividerThickness;

  /// Thickness of the centered grip pill along the split axis.
  final double handleWidth;

  /// Length of the centered grip pill along the cross axis.
  final double handleLength;

  /// Interactive hit-test extent of the drag handle along the split axis.
  final double handleHitExtent;

  /// Resize step in logical pixels applied per arrow key press.
  final double keyboardStep;

  /// Returns a copy of this style with the provided fields replaced.
  TrResizableStyle copyWith({
    Color? dividerColor,
    Color? activeDividerColor,
    Color? handleColor,
    Color? handleBackgroundColor,
    BorderRadiusGeometry? borderRadius,
    TrFocusedOutlineStyle? focusedOutlineStyle,
    double? dividerThickness,
    double? handleWidth,
    double? handleLength,
    double? handleHitExtent,
    double? keyboardStep,
  }) {
    return TrResizableStyle(
      dividerColor: dividerColor ?? this.dividerColor,
      activeDividerColor: activeDividerColor ?? this.activeDividerColor,
      handleColor: handleColor ?? this.handleColor,
      handleBackgroundColor:
          handleBackgroundColor ?? this.handleBackgroundColor,
      borderRadius: borderRadius ?? this.borderRadius,
      focusedOutlineStyle: focusedOutlineStyle ?? this.focusedOutlineStyle,
      dividerThickness: dividerThickness ?? this.dividerThickness,
      handleWidth: handleWidth ?? this.handleWidth,
      handleLength: handleLength ?? this.handleLength,
      handleHitExtent: handleHitExtent ?? this.handleHitExtent,
      keyboardStep: keyboardStep ?? this.keyboardStep,
    );
  }

  /// Linearly interpolates between two [TrResizableStyle] instances.
  static TrResizableStyle lerp(
    TrResizableStyle a,
    TrResizableStyle b,
    double t,
  ) {
    return TrResizableStyle(
      dividerColor:
          Color.lerp(a.dividerColor, b.dividerColor, t) ?? a.dividerColor,
      activeDividerColor:
          Color.lerp(a.activeDividerColor, b.activeDividerColor, t) ??
              a.activeDividerColor,
      handleColor: Color.lerp(a.handleColor, b.handleColor, t) ?? a.handleColor,
      handleBackgroundColor:
          Color.lerp(a.handleBackgroundColor, b.handleBackgroundColor, t) ??
              a.handleBackgroundColor,
      borderRadius:
          BorderRadiusGeometry.lerp(a.borderRadius, b.borderRadius, t) ??
              a.borderRadius,
      focusedOutlineStyle: TrFocusedOutlineStyle.lerp(
        a.focusedOutlineStyle,
        b.focusedOutlineStyle,
        t,
      ),
      dividerThickness: lerpDouble(a.dividerThickness, b.dividerThickness, t) ??
          a.dividerThickness,
      handleWidth: lerpDouble(a.handleWidth, b.handleWidth, t) ?? a.handleWidth,
      handleLength:
          lerpDouble(a.handleLength, b.handleLength, t) ?? a.handleLength,
      handleHitExtent: lerpDouble(a.handleHitExtent, b.handleHitExtent, t) ??
          a.handleHitExtent,
      keyboardStep:
          lerpDouble(a.keyboardStep, b.keyboardStep, t) ?? a.keyboardStep,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is TrResizableStyle &&
            other.dividerColor == dividerColor &&
            other.activeDividerColor == activeDividerColor &&
            other.handleColor == handleColor &&
            other.handleBackgroundColor == handleBackgroundColor &&
            other.borderRadius == borderRadius &&
            other.focusedOutlineStyle == focusedOutlineStyle &&
            other.dividerThickness == dividerThickness &&
            other.handleWidth == handleWidth &&
            other.handleLength == handleLength &&
            other.handleHitExtent == handleHitExtent &&
            other.keyboardStep == keyboardStep);
  }

  @override
  int get hashCode => Object.hash(
        dividerColor,
        activeDividerColor,
        handleColor,
        handleBackgroundColor,
        borderRadius,
        focusedOutlineStyle,
        dividerThickness,
        handleWidth,
        handleLength,
        handleHitExtent,
        keyboardStep,
      );
}
