import 'package:material_ui/material_ui.dart';
// ignore: implementation_imports
import 'package:storybook_ds/src/theme/storybook_tool_panel_theme_scope.dart';
import 'package:trama_ui/trama_ui.dart';

/// Largura expandida da sidebar do showroom.
const double kShowroomSidebarWidth = 256;

/// Largura da faixa recolhida (`72px` — mínimo confortável para ícone + padding
/// sem overflow; o rail do painel usa `64px` mas a [TrSidebar] soma padding
/// interno e borda).
const double kShowroomSidebarCollapsedWidth = 72;

/// Estilo da sidebar do showroom: mesmas bases de cor/ícone do painel de
/// componente e opções ([StorybookToolPanelThemeScope]) e tokens [TrTheme].
TrSidebarStyle buildShowroomSidebarStyle(BuildContext context) {
  final ds = TrTheme.of(context);
  final colors = ds.colors;
  final panelScope = StorybookToolPanelThemeScope.maybeOf(context);
  final panelBackground = panelScope.backgroundColor ?? colors.surface;
  final baseIconColor =
      panelScope.iconColor ?? colors.onSurfaceVariant.withValues(alpha: 0.9);
  final primary = colors.primary;

  return TrSidebarStyle.inherit(ds).copyWith(
    backgroundColor: panelBackground,
    borderColor: colors.outlineVariant.withValues(alpha: 0.5),
    itemSelectedBackgroundColor: primary.withValues(alpha: 0.18),
    itemTextStyle: ds.typography.bodySmall.copyWith(
      color: colors.onSurfaceVariant,
    ),
    itemSelectedTextStyle: ds.typography.bodySmall.copyWith(
      color: primary,
      fontWeight: FontWeight.w600,
    ),
    groupLabelStyle: ds.typography.labelSmall.copyWith(
      color: colors.onSurface,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
    iconColor: Color.alphaBlend(
      baseIconColor.withValues(alpha: 0.85),
      panelBackground,
    ),
    selectedIconColor: primary,
    expandedWidth: kShowroomSidebarWidth,
    collapsedWidth: kShowroomSidebarCollapsedWidth,
    padding: EdgeInsets.symmetric(
      horizontal: ds.spacing.xs,
      vertical: ds.spacing.sm,
    ),
    itemPadding: EdgeInsets.symmetric(
      horizontal: ds.spacing.xxs,
      vertical: ds.spacing.xs,
    ),
    borderRadius: ds.borderRadius.sm,
  );
}
