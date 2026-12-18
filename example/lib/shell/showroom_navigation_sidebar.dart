import 'package:material_ui/material_ui.dart';
// ignore: implementation_imports
import 'package:storybook_ds/src/theme/storybook_tool_panel_theme_scope.dart';
import 'package:trama_ui/trama_ui.dart';

import '../stories/showroom_story_registry.dart';
import 'showroom_sidebar_style.dart';

/// Barra lateral de navegação do showroom, isolada em rebuilds e com cache de
/// estilo e grupos para reduzir trabalho ao recolher/expandir.
class ShowroomNavigationSidebar extends StatefulWidget {
  const ShowroomNavigationSidebar({
    super.key,
    required this.controller,
    required this.activeStoryId,
    required this.closeDrawerOnSelect,
    required this.onStorySelected,
    required this.onOpenTramaPubDev,
  });

  final TrSidebarController controller;
  final String activeStoryId;
  final bool closeDrawerOnSelect;
  final ValueChanged<String> onStorySelected;
  final VoidCallback onOpenTramaPubDev;

  @override
  State<ShowroomNavigationSidebar> createState() =>
      _ShowroomNavigationSidebarState();
}

class _ShowroomNavigationSidebarState extends State<ShowroomNavigationSidebar> {
  TrSidebarStyle? _cachedStyle;
  Object? _styleCacheKey;
  String? _cachedGroupsStoryId;
  List<TrSidebarGroup>? _cachedGroups;

  (Object, TrSidebarStyle) _resolveStyle(BuildContext context) {
    final theme = Theme.of(context);
    final panel = StorybookToolPanelThemeScope.maybeOf(context);
    final key = (
      theme.brightness,
      panel.backgroundColor,
      panel.iconColor,
      theme.colorScheme.primary,
    );
    if (_styleCacheKey != key || _cachedStyle == null) {
      _styleCacheKey = key;
      _cachedStyle = buildShowroomSidebarStyle(context);
    }
    return (key, _cachedStyle!);
  }

  List<TrSidebarGroup> _resolveGroups(BuildContext context) {
    if (_cachedGroupsStoryId == widget.activeStoryId && _cachedGroups != null) {
      return _cachedGroups!;
    }

    _cachedGroupsStoryId = widget.activeStoryId;
    _cachedGroups = [
      for (final group in ShowroomStoryGroup.values)
        TrSidebarGroup(
          id: group.id,
          label: group.label,
          initiallyExpanded: true,
          children: [
            for (final entry in showroomStories.where((e) => e.group == group))
              TrSidebarItem(
                id: entry.id,
                label: entry.label,
                icon: entry.id == widget.activeStoryId
                    ? (entry.selectedIcon ?? entry.icon)
                    : entry.icon,
                selected: entry.id == widget.activeStoryId,
                semanticsLabel: entry.label,
                onPress: () {
                  widget.onStorySelected(entry.id);
                  if (widget.closeDrawerOnSelect) {
                    Navigator.of(context).pop();
                  }
                },
              ),
          ],
        ),
    ];
    return _cachedGroups!;
  }

  @override
  Widget build(BuildContext context) {
    final (_, style) = _resolveStyle(context);
    final groups = _resolveGroups(context);

    return ClipRect(
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final expanded = widget.controller.expanded;

          return TrSidebar(
            controller: widget.controller,
            // Dentro do `Scaffold.drawer` já há navegação mobile; o rail
            // completo com rótulos evita o modo ícone-only da TrSidebar.
            mobilePresentationEnabled: !widget.closeDrawerOnSelect,
            style: style,
            header: _ShowroomSidebarHeader(
              expanded: expanded,
              onToggleSidebar: widget.controller.toggle,
              onOpenTramaPubDev: widget.onOpenTramaPubDev,
            ),
            groups: groups,
          );
        },
      ),
    );
  }
}

/// Faixa lateral cuja largura acompanha o estado recolhido/expandido da
/// [TrSidebar], para o conteúdo principal preencher o espaço liberado.
class ShowroomSidebarLayoutSlot extends StatelessWidget {
  const ShowroomSidebarLayoutSlot({
    super.key,
    required this.controller,
    required this.dividerColor,
    required this.child,
  });

  final TrSidebarController controller;
  final Color dividerColor;
  final Widget child;

  static const Duration _kSidebarWidthAnimation = Duration(milliseconds: 180);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final sidebarWidth = controller.expanded
            ? kShowroomSidebarWidth
            : kShowroomSidebarCollapsedWidth;

        return ClipRect(
          child: AnimatedContainer(
            duration: _kSidebarWidthAnimation,
            curve: Curves.easeInOut,
            width: sidebarWidth + 1,
            child: Row(
              children: [
                SizedBox(
                  width: sidebarWidth,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: child,
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: dividerColor,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ShowroomSidebarHeader extends StatelessWidget {
  const _ShowroomSidebarHeader({
    required this.expanded,
    required this.onToggleSidebar,
    required this.onOpenTramaPubDev,
  });

  final bool expanded;
  final VoidCallback onToggleSidebar;
  final VoidCallback onOpenTramaPubDev;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    final colors = ds.colors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = !expanded || constraints.maxWidth < 120;

        if (isCompact) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.center,
                child: _ShowroomSidebarRailToggle(
                  expanded: expanded,
                  onPressed: onToggleSidebar,
                ),
              ),
              SizedBox(height: ds.spacing.xs),
              _ShowroomSidebarBrandBadge(ds: ds),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _ShowroomSidebarBrandBadge(ds: ds),
                SizedBox(width: ds.spacing.sm),
                Expanded(
                  child: Text(
                    'Componentes',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ds.typography.titleSmall.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                _ShowroomSidebarRailToggle(
                  expanded: expanded,
                  onPressed: onToggleSidebar,
                ),
              ],
            ),
            SizedBox(height: ds.spacing.sm),
            _TramaUiShowroomLink(onOpenPubDev: onOpenTramaPubDev),
          ],
        );
      },
    );
  }
}

class _ShowroomSidebarBrandBadge extends StatelessWidget {
  const _ShowroomSidebarBrandBadge({required this.ds});

  final TrTheme ds;

  @override
  Widget build(BuildContext context) {
    final colors = ds.colors;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.12),
        borderRadius: ds.borderRadius.sm,
        border: Border.all(color: colors.primary.withValues(alpha: 0.24)),
      ),
      alignment: Alignment.center,
      child: TrIcon(TrIcons.cube, size: 14, color: colors.primary),
    );
  }
}

class _ShowroomSidebarRailToggle extends StatelessWidget {
  const _ShowroomSidebarRailToggle({
    required this.expanded,
    required this.onPressed,
  });

  final bool expanded;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final panelScope = StorybookToolPanelThemeScope.maybeOf(context);
    final panelBackground =
        panelScope.backgroundColor ?? theme.colorScheme.surface;
    final iconColor = panelScope.iconColor ??
        theme.iconTheme.color ??
        theme.colorScheme.onSurface;
    final primary = theme.colorScheme.primary;
    final borderColor = theme.dividerColor.withValues(alpha: 0.4);

    final label = expanded ? 'Recolher menu lateral' : 'Expandir menu lateral';

    return Semantics(
      button: true,
      expanded: expanded,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: panelBackground,
          shape: StadiumBorder(
            side: BorderSide(
              color: expanded ? borderColor : Colors.transparent,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            splashColor: primary.withValues(alpha: 0.18),
            highlightColor: primary.withValues(alpha: 0.1),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: AnimatedRotation(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOutCubic,
                  turns: expanded ? -0.25 : 0.25,
                  child: Icon(
                    Icons.view_sidebar_outlined,
                    size: 22,
                    color: iconColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TramaUiShowroomLink extends StatelessWidget {
  const _TramaUiShowroomLink({required this.onOpenPubDev});

  final VoidCallback onOpenPubDev;

  @override
  Widget build(BuildContext context) {
    final trTheme = TrTheme.of(context);
    final colors = trTheme.colors;

    return Semantics(
      button: true,
      label: 'Abrir Trama UI no pub.dev',
      link: true,
      child: Material(
        color: colors.primaryContainer.withValues(alpha: 0.55),
        borderRadius: trTheme.borderRadius.md,
        child: InkWell(
          borderRadius: trTheme.borderRadius.md,
          onTap: onOpenPubDev,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: trTheme.borderRadius.md,
              border: Border.all(color: colors.primary.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Trama UI',
                        style: TextStyle(
                          color: colors.onPrimaryContainer,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Design System · pub.dev',
                        style: TextStyle(
                          color: colors.onPrimaryContainer.withValues(
                            alpha: 0.85,
                          ),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.open_in_new_rounded,
                  size: 18,
                  color: colors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
