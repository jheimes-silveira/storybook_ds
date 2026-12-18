import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/panel_rail_theme.dart';

/// Ícone de opção do painel expandido, com as mesmas regras visuais do rail.
class PanelOptionIcon extends StatelessWidget {
  const PanelOptionIcon({
    super.key,
    required this.icon,
    this.selectedIcon,
    this.isActive = true,
    this.size = 24,
    this.rotationRadians,
    this.iconWidget,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final bool isActive;
  final double size;
  final double? rotationRadians;
  final Widget? iconWidget;

  @override
  Widget build(BuildContext context) {
    final rail = PanelRailThemeData.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final duration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 220);
    final iconData = isActive && selectedIcon != null ? selectedIcon! : icon;
    final color = isActive ? rail.iconColor : rail.mutedIconColor;

    Widget child = iconWidget ?? Icon(iconData, size: size, color: color);

    if (rotationRadians != null) {
      child = AnimatedRotation(
        duration: duration,
        curve: Curves.easeInOutCubic,
        turns: rotationRadians! / (2 * 3.1415926535),
        child: Icon(iconData, size: size, color: color),
      );
    } else if (selectedIcon != null) {
      child = AnimatedSwitcher(
        duration: duration,
        child: Icon(
          iconData,
          key: ValueKey<IconData>(iconData),
          size: size,
          color: color,
        ),
      );
    }

    return child;
  }
}

/// Toggle bool com ícones do rail (substitui [Switch] nos atributos e opções).
class PanelBoolIconToggle extends StatelessWidget {
  const PanelBoolIconToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticsLabel,
    this.size = 28,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticsLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final rail = PanelRailThemeData.of(context);
    final enabled = onChanged != null;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final duration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 220);

    final icon = value ? Icons.toggle_on_rounded : Icons.toggle_off_outlined;
    final color = enabled
        ? (value ? rail.activeIconColor : rail.iconColor)
        : rail.mutedIconColor;

    final tooltipMessage =
        semanticsLabel ??
        (enabled
            ? (value ? 'Desativar' : 'Ativar')
            : 'Defina um valor para alternar');

    return Semantics(
      button: true,
      enabled: enabled,
      checked: value,
      label: semanticsLabel ?? tooltipMessage,
      child: Tooltip(
        message: tooltipMessage,
        child: IconButton(
          onPressed: enabled ? () => onChanged!(!value) : null,
          iconSize: size,
          padding: EdgeInsets.zero,
          constraints: BoxConstraints.tightFor(
            width: size + 8,
            height: size + 8,
          ),
          icon: AnimatedSwitcher(
            duration: duration,
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Icon(
              icon,
              key: ValueKey<bool>(value),
              size: size,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

/// Ativa/desativa valor nullable (substitui switch do trailing).
class PanelNullableIconToggle extends StatelessWidget {
  const PanelNullableIconToggle({
    super.key,
    required this.isActive,
    required this.onChanged,
    this.size = 28,
  });

  final bool isActive;
  final ValueChanged<bool> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return PanelBoolIconToggle(
      value: isActive,
      onChanged: onChanged,
      semanticsLabel: isActive ? 'Definir como null' : 'Ativar',
      size: size,
    );
  }
}
