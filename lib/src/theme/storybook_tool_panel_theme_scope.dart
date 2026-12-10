// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:storybook_ds/src/theme/storybook_tool_panel_theme.dart';

/// An [InheritedWidget] that provides [StorybookToolPanelTheme] to descendants.
///
/// Use [StorybookToolPanelThemeScope.of] to access the theme from any descendant.
class StorybookToolPanelThemeScope extends InheritedWidget {
  const StorybookToolPanelThemeScope({
    super.key,
    required this.theme,
    required super.child,
  });

  /// The tool panel theme provided to descendants.
  final StorybookToolPanelTheme theme;

  /// Retrieves the nearest [StorybookToolPanelTheme] from [context].
  ///
  /// Returns [StorybookToolPanelTheme.defaults] if no scope is found.
  static StorybookToolPanelTheme of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<StorybookToolPanelThemeScope>();
    return scope?.theme ?? StorybookToolPanelTheme.defaults;
  }

  /// Retrieves the [StorybookToolPanelTheme] from the nearest scope, or
  /// [defaultTheme] if none is found, or [StorybookToolPanelTheme.defaults].
  static StorybookToolPanelTheme maybeOf(
    BuildContext context, {
    StorybookToolPanelTheme? defaultTheme,
  }) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<StorybookToolPanelThemeScope>();
    return scope?.theme ?? defaultTheme ?? StorybookToolPanelTheme.defaults;
  }

  @override
  bool updateShouldNotify(StorybookToolPanelThemeScope oldWidget) {
    return theme != oldWidget.theme;
  }
}
