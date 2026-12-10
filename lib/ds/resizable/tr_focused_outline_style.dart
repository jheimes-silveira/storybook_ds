import 'dart:ui' show lerpDouble;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Visual styling for [TrFocusedOutline].
@immutable
final class TrFocusedOutlineStyle {
  /// Creates a [TrFocusedOutlineStyle].
  const TrFocusedOutlineStyle({
    required this.color,
    required this.borderRadius,
    this.width = 2.0,
    this.spacing = 2.0,
  }) : assert(width >= 0.0, 'width must not be negative'),
       assert(spacing >= 0.0, 'spacing must not be negative');

  /// Derives a [TrFocusedOutlineStyle] from [theme].
  factory TrFocusedOutlineStyle.inherit(ThemeData theme) {
    return TrFocusedOutlineStyle(
      color: theme.colorScheme.primary,
      borderRadius: const BorderRadius.all(Radius.circular(6)),
    );
  }

  /// Stroke color of the focus ring.
  final Color color;

  /// Border radius of the wrapped control; expanded concentrically by [spacing].
  final BorderRadiusGeometry borderRadius;

  /// Stroke width of the focus ring.
  final double width;

  /// Outset spacing between the wrapped control and the focus ring.
  final double spacing;

  /// Returns a copy of this style with the provided fields replaced.
  TrFocusedOutlineStyle copyWith({
    Color? color,
    BorderRadiusGeometry? borderRadius,
    double? width,
    double? spacing,
  }) {
    return TrFocusedOutlineStyle(
      color: color ?? this.color,
      borderRadius: borderRadius ?? this.borderRadius,
      width: width ?? this.width,
      spacing: spacing ?? this.spacing,
    );
  }

  /// Linearly interpolates between two [TrFocusedOutlineStyle] instances.
  static TrFocusedOutlineStyle lerp(
    TrFocusedOutlineStyle a,
    TrFocusedOutlineStyle b,
    double t,
  ) {
    return TrFocusedOutlineStyle(
      color: Color.lerp(a.color, b.color, t) ?? a.color,
      borderRadius:
          BorderRadiusGeometry.lerp(a.borderRadius, b.borderRadius, t) ??
          a.borderRadius,
      width: lerpDouble(a.width, b.width, t) ?? a.width,
      spacing: lerpDouble(a.spacing, b.spacing, t) ?? a.spacing,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is TrFocusedOutlineStyle &&
            other.color == color &&
            other.borderRadius == borderRadius &&
            other.width == width &&
            other.spacing == spacing);
  }

  @override
  int get hashCode => Object.hash(color, borderRadius, width, spacing);
}
