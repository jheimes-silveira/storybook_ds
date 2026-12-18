import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:provider/provider.dart';
import 'package:storybook_ds/src/device_preview/views/theme.dart';
import 'package:storybook_ds/src/theme/storybook_tool_panel_theme_scope.dart';

import '../model/tools_panel_model.dart';
import '../state/store.dart';
import 'tool_panel/panel_rail_coordinator.dart';
import 'tool_panel/tool_panel.dart';

/// The tool layout when the screen is large.
class DevicePreviewLargeLayout extends StatelessWidget {
  const DevicePreviewLargeLayout({
    super.key,
    required this.tools,
    required this.isRight,
    this.coordinator,
  });

  final ToolsPanelModel tools;
  final bool isRight;
  final PanelSideCoordinator? coordinator;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final toolbarTheme = context.select(
      (DevicePreviewStore store) => store.settings.toolbarTheme,
    );
    var themeData = toolbarTheme.asThemeData();
    if (!isRight) {
      themeData = StorybookToolPanelThemeScope.maybeOf(context)
          .applyTo(themeData);
    }
    return Theme(
      data: themeData,
      child: Localizations(
        locale: const Locale('en', 'US'),
        delegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        child: SizedBox.expand(
          child: MediaQuery(
            data: mediaQuery.copyWith(
              padding: mediaQuery.padding.copyWith(left: 0, right: 0),
            ),
            child: ToolPanel(
              slivers: tools.tools,
              isRight: isRight,
              coordinator: coordinator,
              appBarTitle: tools.appBarTitle,
            ),
          ),
        ),
      ),
    );
  }
}
