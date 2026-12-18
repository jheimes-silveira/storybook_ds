import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:storybook_ds/src/device_preview/state/store.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/section.dart';

import '../../../state/state.dart';
import '../panel_option_icon.dart';
import '../right_panel_icons.dart';

/// All the settings for customizing the preview.
class SettingsSection extends StatelessWidget {
  /// Create a new menu section with settings for customizing the preview.
  ///
  /// The items can be hidden with [backgroundTheme], [toolsTheme] parameters.
  const SettingsSection({
    super.key,
    this.backgroundTheme = false,
    this.toolsTheme = false,
  });

  /// Allow to edit the current background theme.
  final bool backgroundTheme;

  /// Allow to edit the current toolbar theme.
  final bool toolsTheme;

  @override
  Widget build(BuildContext context) {
    if (!this.backgroundTheme && !this.toolsTheme) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    final backgroundTheme = context.select(
      (DevicePreviewStore store) => store.settings.backgroundTheme,
    );
    final toolbarTheme = context.select(
      (DevicePreviewStore store) => store.settings.toolbarTheme,
    );
    final backgroundIsDark =
        backgroundTheme == DevicePreviewBackgroundThemeData.dark;
    final toolbarIsDark = toolbarTheme == DevicePreviewToolBarThemeData.dark;
    return ToolPanelSection(
      title: 'Preview settings',
      children: [
        if (this.backgroundTheme)
          ListTile(
            key: const Key('background-theme'),
            title: const Text('Background color'),
            subtitle: Text(backgroundIsDark ? 'Dark' : 'Light'),
            trailing: PanelOptionIcon(
              icon: RightPanelIcons.backgroundTheme,
              isActive: backgroundIsDark,
            ),
            onTap: () {
              final state = context.read<DevicePreviewStore>();
              state.settings = state.settings.copyWith(
                backgroundTheme: backgroundIsDark
                    ? DevicePreviewBackgroundThemeData.light
                    : DevicePreviewBackgroundThemeData.dark,
              );
            },
          ),
        if (toolsTheme)
          ListTile(
            key: const Key('toolbar-theme'),
            title: const Text('Tools theme'),
            subtitle: Text(toolbarIsDark ? 'Dark' : 'Light'),
            trailing: PanelOptionIcon(
              icon: RightPanelIcons.toolsTheme,
              isActive: toolbarIsDark,
            ),
            onTap: () {
              final state = context.read<DevicePreviewStore>();
              state.settings = state.settings.copyWith(
                toolbarTheme: toolbarIsDark
                    ? DevicePreviewToolBarThemeData.light
                    : DevicePreviewToolBarThemeData.dark,
              );
            },
          ),
      ],
    );
  }
}
