import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/panel_rail_actions.dart';

class ToolsPanelModel {
  /// List of tools on the side.
  final List<Widget> tools;

  /// The panel width when not modal.
  final double panelWidth;

  /// Título da AppBar quando o painel está expandido.
  final String? appBarTitle;

  /// Ações declarativas do rail colapsado (uso interno do pacote).
  final PanelRailActionsBuilder? railActionsBuilder;

  /// Quando definido, o rail colapsado reage a mudanças sem reconstruir o painel.
  final Listenable? railListenable;

  ToolsPanelModel({
    required this.tools,
    this.panelWidth = 320,
    this.appBarTitle,
    this.railActionsBuilder,
    this.railListenable,
  });
}
