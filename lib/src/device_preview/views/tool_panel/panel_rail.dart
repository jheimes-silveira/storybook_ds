import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:storybook_ds/src/device_preview/state/store.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/panel_rail_actions.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/panel_rail_coordinator.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/panel_rail_theme.dart';

const double kPanelRailWidth = 64.0;

/// Botão animado de recolher/expandir painel lateral.
class PanelRailToggleButton extends StatefulWidget {
  const PanelRailToggleButton({
    super.key,
    required this.isRight,
    required this.isExpanded,
    required this.onPressed,
  });

  final bool isRight;
  final bool isExpanded;
  final VoidCallback onPressed;

  @override
  State<PanelRailToggleButton> createState() => _PanelRailToggleButtonState();
}

class _PanelRailToggleButtonState extends State<PanelRailToggleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final railTheme = PanelRailThemeData.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final duration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 220);

    final collapseToOuterEdge = widget.isExpanded;
    final double targetTurns;
    if (!widget.isRight) {
      targetTurns = collapseToOuterEdge ? -0.25 : 0.25;
    } else {
      targetTurns = collapseToOuterEdge ? 0.25 : -0.25;
    }

    final label = switch ((widget.isRight, widget.isExpanded)) {
      (false, true) => 'Recolher painel esquerdo',
      (false, false) => 'Expandir painel esquerdo',
      (true, true) => 'Recolher painel direito',
      (true, false) => 'Expandir painel direito',
    };

    return Semantics(
      button: true,
      expanded: widget.isExpanded,
      label: label,
      child: Tooltip(
        message: label,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: AnimatedScale(
              scale: _pressed ? 0.92 : 1,
              duration: duration,
              curve: Curves.easeInOutCubic,
              child: Material(
                color: railTheme.panelBackground,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: _pressed || widget.isExpanded
                        ? railTheme.borderColor
                        : Colors.transparent,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: widget.onPressed,
                  onHighlightChanged: (v) => setState(() => _pressed = v),
                  splashColor: railTheme.activeFill,
                  highlightColor: railTheme.focusFill,
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(
                      child: AnimatedRotation(
                        duration: duration,
                        curve: Curves.easeInOutCubic,
                        turns: targetTurns,
                        child: Icon(
                          Icons.view_sidebar_outlined,
                          size: 22,
                          color: railTheme.iconColor,
                        ),
                      ),
                    ),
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

/// Faixa colapsada de 64px com toggle e ações do rail.
class PanelCollapsedRail extends StatelessWidget {
  const PanelCollapsedRail({
    super.key,
    required this.isRight,
    required this.actions,
    required this.coordinator,
    required this.topPadding,
  });

  final bool isRight;
  final List<PanelRailAction> actions;
  final PanelSideCoordinator coordinator;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final railTheme = PanelRailThemeData.of(context);
    final toggleKey = Key(isRight ? 'panel-toggle-right' : 'panel-toggle-left');

    return ColoredBox(
      color: railTheme.panelBackground,
      child: SizedBox(
        width: kPanelRailWidth,
        child: Padding(
          padding: EdgeInsets.only(top: topPadding + 8),
          child: Column(
            children: [
              KeyedSubtree(
                key: toggleKey,
                child: PanelRailToggleButton(
                  isRight: isRight,
                  isExpanded: false,
                  onPressed: () {
                    final store = context.read<DevicePreviewStore>();
                    store.data = isRight
                        ? store.data.copyWith(isToolbarVisibleRight: true)
                        : store.data.copyWith(isToolbarVisibleLeft: true);
                  },
                ),
              ),
              const SizedBox(height: 8),
              if (actions.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 12),
                    itemCount: _railEntryCount(actions),
                    itemBuilder: (context, index) =>
                        _buildRailEntryAt(context, railTheme, index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static int _railEntryCount(List<PanelRailAction> actions) {
    if (actions.isEmpty) return 0;
    var count = actions.length;
    for (var i = 1; i < actions.length; i++) {
      if (actions[i].group != actions[i - 1].group) {
        count++;
      }
    }
    return count;
  }

  Widget _buildRailEntryAt(
    BuildContext context,
    PanelRailThemeData railTheme,
    int index,
  ) {
    var cursor = 0;
    int? lastGroup;
    for (final action in actions) {
      if (lastGroup != null && action.group != lastGroup) {
        if (cursor == index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            child: Divider(
              height: 1,
              color: railTheme.borderColor.withValues(alpha: 0.6),
            ),
          );
        }
        cursor++;
      }
      lastGroup = action.group;
      if (cursor == index) {
        return _PanelRailIconButton(
          action: action,
          isRight: isRight,
          railTheme: railTheme,
          onActivate: () => _handleAction(context, action),
        );
      }
      cursor++;
    }
    return const SizedBox.shrink();
  }

  void _handleAction(BuildContext context, PanelRailAction action) {
    switch (action.kind) {
      case PanelRailActionKind.toggle:
        action.onPressed?.call();
      case PanelRailActionKind.navigation:
        final route = action.navigationRoute;
        if (route == null) return;
        coordinator.requestNavigation(route);
        final store = context.read<DevicePreviewStore>();
        store.data = isRight
            ? store.data.copyWith(isToolbarVisibleRight: true)
            : store.data.copyWith(isToolbarVisibleLeft: true);
      case PanelRailActionKind.editor:
        final target = action.editorTarget;
        if (target == null) return;
        coordinator.requestEditorFocus(target);
        final store = context.read<DevicePreviewStore>();
        store.data = isRight
            ? store.data.copyWith(isToolbarVisibleRight: true)
            : store.data.copyWith(isToolbarVisibleLeft: true);
    }
  }
}

class _PanelRailIconButton extends StatefulWidget {
  const _PanelRailIconButton({
    required this.action,
    required this.isRight,
    required this.railTheme,
    required this.onActivate,
  });

  final PanelRailAction action;
  final bool isRight;
  final PanelRailThemeData railTheme;
  final VoidCallback onActivate;

  @override
  State<_PanelRailIconButton> createState() => _PanelRailIconButtonState();
}

class _PanelRailIconButtonState extends State<_PanelRailIconButton> {
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final action = widget.action;
    final railTheme = widget.railTheme;
    final active = action.isActive || action.isSelected;
    final iconData = active && action.selectedIcon != null
        ? action.selectedIcon!
        : action.icon;
    final iconColor = active ? railTheme.activeIconColor : railTheme.iconColor;

    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final duration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 220);

    Widget buildIcon(IconData data) {
      return Icon(data, size: 22, color: iconColor);
    }

    Widget iconChild =
        action.iconWidget ??
        (action.rotationRadians != null
            ? AnimatedRotation(
                duration: duration,
                curve: Curves.easeInOutCubic,
                turns: (action.rotationRadians ?? 0) / (2 * 3.1415926535),
                child: buildIcon(iconData),
              )
            : AnimatedSwitcher(
                duration: duration,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.88, end: 1).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey<IconData>(iconData),
                  child: buildIcon(iconData),
                ),
              ));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Semantics(
        button: true,
        selected: active,
        label: '${action.label}: ${action.stateLabel}',
        child: Tooltip(
          message: action.tooltip,
          child: FocusableActionDetector(
            onShowFocusHighlight: (v) => setState(() => _focused = v),
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) {
                  widget.onActivate();
                  return null;
                },
              ),
            },
            child: Material(
              key: action.railKeyForSide(widget.isRight),
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onActivate,
                onHighlightChanged: (v) => setState(() => _pressed = v),
                customBorder: const StadiumBorder(),
                splashColor: railTheme.activeFill,
                highlightColor: railTheme.focusFill,
                child: AnimatedScale(
                  scale: _pressed ? 0.9 : 1,
                  duration: duration,
                  curve: Curves.easeInOutCubic,
                  child: SizedBox(
                    width: kPanelRailWidth,
                    height: 44,
                    child: Center(
                      child: AnimatedContainer(
                        duration: duration,
                        curve: Curves.easeInOutCubic,
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: active
                              ? railTheme.activeFill
                              : (_focused
                                    ? railTheme.focusFill
                                    : Colors.transparent),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: active
                                ? railTheme.activeIconColor.withValues(
                                    alpha: 0.55,
                                  )
                                : (_focused
                                      ? railTheme.borderColor
                                      : Colors.transparent),
                            width: active ? 1.5 : 1,
                          ),
                        ),
                        child: Center(child: iconChild),
                      ),
                    ),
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
