import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/src/theme/storybook_tool_panel_theme_scope.dart';

/// Cores do rail/toggle alinhadas ao painel lateral e ao tema ativo.
class PanelRailThemeData {
  const PanelRailThemeData({
    required this.panelBackground,
    required this.iconColor,
    required this.mutedIconColor,
    required this.activeIconColor,
    required this.borderColor,
    required this.focusFill,
    required this.activeFill,
  });

  final Color panelBackground;
  final Color iconColor;
  final Color mutedIconColor;
  final Color activeIconColor;
  final Color borderColor;
  final Color focusFill;
  final Color activeFill;

  static PanelRailThemeData of(BuildContext context) {
    final theme = Theme.of(context);
    final panelScope = StorybookToolPanelThemeScope.maybeOf(context);
    final bg = panelScope.backgroundColor ?? theme.scaffoldBackgroundColor;
    final icon = panelScope.iconColor ??
        theme.iconTheme.color ??
        theme.colorScheme.onSurface;
    final onSurface = panelScope.textColor ?? theme.colorScheme.onSurface;
    final primary = theme.colorScheme.primary;

    return PanelRailThemeData(
      panelBackground: bg,
      iconColor: icon,
      mutedIconColor: Color.alphaBlend(
        onSurface.withValues(alpha: 0.45),
        bg,
      ),
      activeIconColor: primary,
      borderColor: theme.dividerColor.withValues(alpha: 0.4),
      focusFill: primary.withValues(alpha: 0.1),
      activeFill: primary.withValues(alpha: 0.18),
    );
  }
}
