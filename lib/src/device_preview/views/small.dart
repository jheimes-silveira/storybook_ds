import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/src/device_preview/device_preview_layout.dart';
import 'package:storybook_ds/src/l10n/storybook_strings.dart';
import 'package:storybook_ds/src/theme/storybook_spacing.dart';
import 'package:provider/provider.dart';
import 'package:storybook_ds/src/device_preview/views/theme.dart';

import '../model/tools_panel_model.dart';
import '../state/store.dart';
import 'tool_panel/tool_panel.dart';

/// The tool layout when the screen is small.
class DevicePreviewSmallLayout extends StatelessWidget {
  const DevicePreviewSmallLayout({
    super.key,
    required this.maxMenuHeight,
    required this.scaffoldKey,
    required this.onMenuVisibleChanged,
    required this.isRight,
    required this.toolsPanelRight,
    required this.toolsPanelLeft,
  });

  /// The maximum modal menu height.
  final double maxMenuHeight;
  final bool isRight;

  /// The key of the [Scaffold] that must be used to show the modal menu.
  final GlobalKey<ScaffoldState> scaffoldKey;

  /// Invoked each time the menu is shown or hidden.
  final ValueChanged<bool> onMenuVisibleChanged;

  final ToolsPanelModel toolsPanelRight;
  final ToolsPanelModel toolsPanelLeft;

  @override
  Widget build(BuildContext context) {
    final toolbarTheme = context.select(
      (DevicePreviewStore store) => store.settings.toolbarTheme,
    );
    return Theme(
      data: toolbarTheme.asThemeData(),
      child: SafeArea(
        top: false,
        child: _BottomToolbar(
          toolsPanelRight: toolsPanelRight,
          toolsPanelLeft: toolsPanelLeft,
          showPanel: (model) async {
            onMenuVisibleChanged(true);
            final sheet = scaffoldKey.currentState?.showBottomSheet(
              (context) => ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(StorybookSpacing.sm),
                  topRight: Radius.circular(StorybookSpacing.sm),
                ),
                child: ToolPanel(
                  isModal: true,
                  isRight: isRight,
                  slivers: model.tools,
                  appBarTitle: model.appBarTitle,
                ),
              ),
              constraints: BoxConstraints(
                maxHeight: maxMenuHeight,
              ),
              backgroundColor: Colors.transparent,
            );
            await sheet?.closed;
            onMenuVisibleChanged(false);
          },
        ),
      ),
    );
  }
}

class _BottomToolbar extends StatelessWidget {
  const _BottomToolbar({
    required this.showPanel,
    required this.toolsPanelRight,
    required this.toolsPanelLeft,
  });

  final Function(ToolsPanelModel model) showPanel;
  final ToolsPanelModel toolsPanelRight;
  final ToolsPanelModel toolsPanelLeft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 0,
      child: SizedBox(
        height: DevicePreviewLayout.bottomToolbarHeight,
        child: Row(
          children: [
            if (toolsPanelLeft.tools.isNotEmpty)
              Expanded(
                child: _BottomToolbarAction(
                  icon: Icons.tune_rounded,
                  label: StorybookStrings.bottomBarAttributes(context),
                  semanticsLabel:
                      StorybookStrings.attributesPanelTitle(context),
                  onPressed: () => showPanel(toolsPanelLeft),
                ),
              ),
            if (toolsPanelLeft.tools.isNotEmpty &&
                toolsPanelRight.tools.isNotEmpty)
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: theme.dividerColor,
              ),
            if (toolsPanelRight.tools.isNotEmpty)
              Expanded(
                child: _BottomToolbarAction(
                  icon: Icons.smartphone_rounded,
                  label: StorybookStrings.bottomBarDevice(context),
                  semanticsLabel: StorybookStrings.devicePanelTitle(context),
                  onPressed: () => showPanel(toolsPanelRight),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BottomToolbarAction extends StatelessWidget {
  const _BottomToolbarAction({
    required this.icon,
    required this.label,
    required this.semanticsLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final String semanticsLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StorybookSpacing.sm,
            vertical: StorybookSpacing.xs,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: theme.colorScheme.onSurface),
              const SizedBox(height: StorybookSpacing.xs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
