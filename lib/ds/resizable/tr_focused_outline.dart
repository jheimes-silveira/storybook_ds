// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:storybook_ds/ds/resizable/tr_focused_outline_style.dart';

/// Draws an accessible focus outline ring around [child] without shifting its
/// layout bounds.
class TrFocusedOutline extends StatefulWidget {
  /// Creates a [TrFocusedOutline].
  const TrFocusedOutline({
    required this.focused,
    required this.child,
    this.style,
    this.borderRadius,
    this.respectHighlightMode = false,
    super.key,
  });

  /// Whether the wrapped control is currently focused.
  final bool focused;

  /// The widget around which the focus ring is drawn.
  final Widget child;

  /// Optional style override. Defaults to [TrFocusedOutlineStyle.inherit].
  final TrFocusedOutlineStyle? style;

  /// Optional border radius override applied instead of [TrFocusedOutlineStyle.borderRadius].
  final BorderRadiusGeometry? borderRadius;

  /// When `true`, displays the ring only under keyboard/traditional focus
  /// (`FocusHighlightMode.traditional`). Defaults to `false`, drawing whenever
  /// [focused] is `true`.
  final bool respectHighlightMode;

  @override
  State<TrFocusedOutline> createState() => _TrFocusedOutlineState();
}

class _TrFocusedOutlineState extends State<TrFocusedOutline> {
  late FocusHighlightMode _highlightMode;

  @override
  void initState() {
    super.initState();
    _highlightMode = FocusManager.instance.highlightMode;
    FocusManager.instance.addHighlightModeListener(_handleHighlightModeChanged);
  }

  void _handleHighlightModeChanged(FocusHighlightMode mode) {
    if (mounted && mode != _highlightMode) {
      setState(() {
        _highlightMode = mode;
      });
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(
      _handleHighlightModeChanged,
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveStyle =
        widget.style ?? TrFocusedOutlineStyle.inherit(theme);
    final shouldShow =
        widget.focused &&
        (!widget.respectHighlightMode ||
            _highlightMode == FocusHighlightMode.traditional);
    final showOutline = effectiveStyle.width > 0 && shouldShow;

    if (!showOutline) {
      return Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: <Widget>[widget.child],
      );
    }

    final textDirection =
        Directionality.maybeOf(context) ?? TextDirection.ltr;
    final outset = effectiveStyle.spacing;
    final effectiveRadius = _expandBorderRadius(
      widget.borderRadius ?? effectiveStyle.borderRadius,
      outset,
      textDirection,
    );

    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: <Widget>[
        widget.child,
        Positioned(
          left: -outset,
          top: -outset,
          right: -outset,
          bottom: -outset,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: effectiveRadius,
                border: Border.all(
                  color: effectiveStyle.color,
                  width: effectiveStyle.width,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  BorderRadius _expandBorderRadius(
    BorderRadiusGeometry geometry,
    double delta,
    TextDirection textDirection,
  ) {
    final resolved = geometry.resolve(textDirection);
    if (delta <= 0) {
      return resolved;
    }

    Radius expandCorner(Radius corner) {
      if (corner == Radius.zero) {
        return Radius.zero;
      }
      return Radius.elliptical(
        (corner.x + delta).clamp(0.0, double.infinity),
        (corner.y + delta).clamp(0.0, double.infinity),
      );
    }

    return BorderRadius.only(
      topLeft: expandCorner(resolved.topLeft),
      topRight: expandCorner(resolved.topRight),
      bottomLeft: expandCorner(resolved.bottomLeft),
      bottomRight: expandCorner(resolved.bottomRight),
    );
  }
}
