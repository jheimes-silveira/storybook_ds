import 'package:material_ui/material_ui.dart';

/// Tipo de interação de um item do rail colapsado.
enum PanelRailActionKind {
  toggle,
  navigation,
  editor,
}

/// Ação declarativa exibida no rail colapsado de um painel lateral.
class PanelRailAction {
  const PanelRailAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.kind,
    required this.stateLabel,
    this.selectedIcon,
    this.isActive = false,
    this.isSelected = false,
    this.onPressed,
    this.navigationRoute,
    this.editorTarget,
    this.group = 0,
    this.iconWidget,
    this.rotationRadians,
  });

  final String id;
  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final PanelRailActionKind kind;
  final bool isActive;
  final bool isSelected;
  final String stateLabel;
  final VoidCallback? onPressed;
  final String? navigationRoute;
  final String? editorTarget;
  final int group;
  final Widget? iconWidget;
  final double? rotationRadians;

  String get tooltip => '$label: $stateLabel';

  Key railKeyForSide(bool isRight) =>
      Key('panel-rail-${isRight ? 'right' : 'left'}-$id');
}

/// Rotas internas do [Navigator] do painel direito.
abstract final class PanelRailNavigationRoutes {
  static const deviceModel = 'device_model';
  static const locale = 'locale';
}

/// Alvos de foco do editor no painel esquerdo / direito.
abstract final class PanelRailEditorTargets {
  static const constructors = 'constructors';
  static const themes = 'themes';
  static const extra = 'extra';
  static const textScalingFactor = 'text-scaling-factor';
}

typedef PanelRailActionsBuilder = List<PanelRailAction> Function(
  BuildContext context,
);
