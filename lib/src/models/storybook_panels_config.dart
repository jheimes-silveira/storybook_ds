import 'package:flutter/foundation.dart';

/// Immutable configuration for the resizable panels and preview layout in
/// `DevicePreview`.
@immutable
class StorybookPanelsConfig {
  /// Creates a configuration for the storybook shell panels.
  const StorybookPanelsConfig({
    this.fullScreen = true,
    this.leftPanelInitialRatio,
    this.rightPanelInitialRatio,
    this.leftPanelMinWidth = 200.0,
    this.centerPreviewMinWidth = 240.0,
    this.rightPanelMinWidth = 200.0,
    this.leftPanelMaxWidth,
    this.rightPanelMaxWidth,
    this.leftPanelPreferredWidth = 360.0,
    this.autoCollapseRightBelowWidth = 900.0,
  })  : assert(
          leftPanelMinWidth >= 0.0 && leftPanelMinWidth != double.infinity,
          'leftPanelMinWidth must be finite and >= 0.0',
        ),
        assert(
          centerPreviewMinWidth >= 0.0 &&
              centerPreviewMinWidth != double.infinity,
          'centerPreviewMinWidth must be finite and >= 0.0',
        ),
        assert(
          rightPanelMinWidth >= 0.0 && rightPanelMinWidth != double.infinity,
          'rightPanelMinWidth must be finite and >= 0.0',
        ),
        assert(
          leftPanelMaxWidth == null ||
              (leftPanelMaxWidth >= leftPanelMinWidth &&
                  leftPanelMaxWidth != double.infinity),
          'leftPanelMaxWidth must be finite and >= leftPanelMinWidth',
        ),
        assert(
          rightPanelMaxWidth == null ||
              (rightPanelMaxWidth >= rightPanelMinWidth &&
                  rightPanelMaxWidth != double.infinity),
          'rightPanelMaxWidth must be finite and >= rightPanelMinWidth',
        ),
        assert(
          leftPanelInitialRatio == null ||
              (leftPanelInitialRatio > 0.0 && leftPanelInitialRatio < 1.0),
          'leftPanelInitialRatio must be finite and strictly within (0.0, 1.0)',
        ),
        assert(
          rightPanelInitialRatio == null ||
              (rightPanelInitialRatio > 0.0 && rightPanelInitialRatio < 1.0),
          'rightPanelInitialRatio must be finite and strictly within (0.0, 1.0)',
        ),
        assert(
          (leftPanelInitialRatio ?? 0.0) + (rightPanelInitialRatio ?? 0.0) <
              1.0,
          'Sum of leftPanelInitialRatio and rightPanelInitialRatio must be < 1.0',
        ),
        assert(
          leftPanelPreferredWidth >= leftPanelMinWidth &&
              leftPanelPreferredWidth != double.infinity,
          'leftPanelPreferredWidth must be finite and >= leftPanelMinWidth',
        ),
        assert(
          autoCollapseRightBelowWidth == null ||
              (autoCollapseRightBelowWidth > 0.0 &&
                  autoCollapseRightBelowWidth != double.infinity),
          'autoCollapseRightBelowWidth must be null or finite and > 0',
        );

  /// Whether the preview starts in full-screen mode without a device frame.
  final bool fullScreen;

  /// Optional initial width ratio for the left panel, strictly within `(0, 1)`.
  final double? leftPanelInitialRatio;

  /// Optional initial width ratio for the right panel, strictly within `(0, 1)`.
  final double? rightPanelInitialRatio;

  /// Minimum width in logical pixels for the left panel.
  final double leftPanelMinWidth;

  /// Minimum width in logical pixels for the center preview area.
  final double centerPreviewMinWidth;

  /// Minimum width in logical pixels for the right panel.
  final double rightPanelMinWidth;

  /// Optional maximum width in logical pixels for the left panel.
  final double? leftPanelMaxWidth;

  /// Optional maximum width in logical pixels for the right panel.
  final double? rightPanelMaxWidth;

  /// Largura preferida do painel esquerdo quando não modal ([ToolsPanelModel.panelWidth]).
  final double leftPanelPreferredWidth;

  /// Recolhe automaticamente o painel direito em layouts largos abaixo desta largura.
  /// `null` desativa o comportamento.
  final double? autoCollapseRightBelowWidth;

  /// Creates a copy of this configuration with the given fields replaced.
  StorybookPanelsConfig copyWith({
    bool? fullScreen,
    double? leftPanelInitialRatio,
    double? rightPanelInitialRatio,
    double? leftPanelMinWidth,
    double? centerPreviewMinWidth,
    double? rightPanelMinWidth,
    double? leftPanelMaxWidth,
    double? rightPanelMaxWidth,
    double? leftPanelPreferredWidth,
    double? autoCollapseRightBelowWidth,
  }) {
    return StorybookPanelsConfig(
      fullScreen: fullScreen ?? this.fullScreen,
      leftPanelInitialRatio:
          leftPanelInitialRatio ?? this.leftPanelInitialRatio,
      rightPanelInitialRatio:
          rightPanelInitialRatio ?? this.rightPanelInitialRatio,
      leftPanelMinWidth: leftPanelMinWidth ?? this.leftPanelMinWidth,
      centerPreviewMinWidth:
          centerPreviewMinWidth ?? this.centerPreviewMinWidth,
      rightPanelMinWidth: rightPanelMinWidth ?? this.rightPanelMinWidth,
      leftPanelMaxWidth: leftPanelMaxWidth ?? this.leftPanelMaxWidth,
      rightPanelMaxWidth: rightPanelMaxWidth ?? this.rightPanelMaxWidth,
      leftPanelPreferredWidth:
          leftPanelPreferredWidth ?? this.leftPanelPreferredWidth,
      autoCollapseRightBelowWidth:
          autoCollapseRightBelowWidth ?? this.autoCollapseRightBelowWidth,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StorybookPanelsConfig &&
        other.fullScreen == fullScreen &&
        other.leftPanelInitialRatio == leftPanelInitialRatio &&
        other.rightPanelInitialRatio == rightPanelInitialRatio &&
        other.leftPanelMinWidth == leftPanelMinWidth &&
        other.centerPreviewMinWidth == centerPreviewMinWidth &&
        other.rightPanelMinWidth == rightPanelMinWidth &&
        other.leftPanelMaxWidth == leftPanelMaxWidth &&
        other.rightPanelMaxWidth == rightPanelMaxWidth &&
        other.leftPanelPreferredWidth == leftPanelPreferredWidth &&
        other.autoCollapseRightBelowWidth == autoCollapseRightBelowWidth;
  }

  @override
  int get hashCode => Object.hash(
        fullScreen,
        leftPanelInitialRatio,
        rightPanelInitialRatio,
        leftPanelMinWidth,
        centerPreviewMinWidth,
        rightPanelMinWidth,
        leftPanelMaxWidth,
        rightPanelMaxWidth,
        leftPanelPreferredWidth,
        autoCollapseRightBelowWidth,
      );
}
