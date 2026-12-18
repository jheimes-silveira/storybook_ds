import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:storybook_ds/src/l10n/storybook_strings.dart';

import '../../../state/store.dart';
import '../panel_option_icon.dart';
import '../right_panel_icons.dart';
import 'section.dart';
import 'subsections/device_model.dart';

/// All the simulated properties for the device.
class DeviceSection extends StatelessWidget {
  /// Create a new menu section with simulated device properties.
  ///
  /// The items can be hidden with [model], [orientation], [frameVisibility],
  /// [virtualKeyboard] parameters.
  const DeviceSection({
    super.key,
    this.model = true,
    this.orientation = true,
    this.frameVisibility = true,
    this.virtualKeyboard = true,
    this.devicePreview = true,
  });

  /// Allow to edit the current simulated model.
  final bool model;

  /// Allow to edit the current simulated device orientation.
  final bool orientation;

  /// Allow to hide or show the device frame.
  final bool frameVisibility;

  /// Allow to show or hide a software keyboard mockup.
  final bool virtualKeyboard;

  /// Allow to show or hide the device preview.
  final bool devicePreview;

  @override
  Widget build(BuildContext context) {
    final deviceName = context.select(
      (DevicePreviewStore store) => store.deviceInfo.name,
    );
    final deviceIdentifier = context.select(
      (DevicePreviewStore store) => store.deviceInfo.identifier,
    );

    final canRotate = context.select(
      (DevicePreviewStore store) => store.deviceInfo.rotatedSafeAreas != null,
    );

    final orientation = context.select(
      (DevicePreviewStore store) => store.data.orientation,
    );

    final isVirtualKeyboardVisible = context.select(
      (DevicePreviewStore store) => store.data.isVirtualKeyboardVisible,
    );

    final isFrameVisible = context.select(
      (DevicePreviewStore store) => store.data.isFrameVisible,
    );

    final isEnabled = context.select(
      (DevicePreviewStore store) => store.data.isEnabled,
    );

    const landscapeRadians = 2.35;
    const portraitRadians = 0.75;
    final rotationRadians = orientation == Orientation.landscape
        ? landscapeRadians
        : portraitRadians;

    return ToolPanelSection(
      title: StorybookStrings.deviceSection(context),
      children: [
        if (devicePreview)
          ListTile(
            key: const Key('devicePreview'),
            title: Text(StorybookStrings.devicePreviewTile(context)),
            subtitle: Text(
              isEnabled
                  ? StorybookStrings.visible(context)
                  : StorybookStrings.hidden(context),
            ),
            trailing: PanelOptionIcon(
              icon: RightPanelIcons.devicePreview,
              isActive: isEnabled,
            ),
            onTap: () {
              final state = context.read<DevicePreviewStore>();
              state.data = state.data.copyWith(
                isEnabled: !isEnabled,
              );
            },
          ),
        if (model)
          ListTile(
            key: const Key('model'),
            title: Text(StorybookStrings.model(context)),
            subtitle: Text(deviceName),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PanelOptionIcon(
                  icon: RightPanelIcons.platformIcon(deviceIdentifier.platform),
                ),
                PanelOptionIcon(icon: RightPanelIcons.navigationChevron),
              ],
            ),
            onTap: () {
              final theme = Theme.of(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Theme(
                    data: theme,
                    child: const DeviceModelPicker(),
                  ),
                ),
              );
            },
          ),
        if (this.orientation && canRotate)
          ListTile(
            key: const Key('orientation'),
            title: Text(StorybookStrings.orientation(context)),
            subtitle: Text(
              orientation == Orientation.landscape
                  ? StorybookStrings.landscape(context)
                  : StorybookStrings.portrait(context),
            ),
            trailing: PanelOptionIcon(
              icon: RightPanelIcons.orientation,
              isActive: orientation == Orientation.landscape,
              rotationRadians: rotationRadians,
            ),
            onTap: () {
              final state = context.read<DevicePreviewStore>();
              state.rotate();
            },
          ),
        if (frameVisibility)
          ListTile(
            key: const Key('frame'),
            title: Text(StorybookStrings.frameVisibility(context)),
            subtitle: Text(
              isFrameVisible
                  ? StorybookStrings.visible(context)
                  : StorybookStrings.hidden(context),
            ),
            trailing: PanelOptionIcon(
              icon: RightPanelIcons.frameOff,
              selectedIcon: RightPanelIcons.frameOn,
              isActive: isFrameVisible,
            ),
            onTap: () {
              final state = context.read<DevicePreviewStore>();
              state.toggleFrame();
            },
          ),
        if (virtualKeyboard)
          ListTile(
            key: const Key('keyboard'),
            title: Text(StorybookStrings.virtualKeyboard(context)),
            subtitle: Text(
              isVirtualKeyboardVisible
                  ? StorybookStrings.visible(context)
                  : StorybookStrings.hidden(context),
            ),
            trailing: PanelOptionIcon(
              icon: RightPanelIcons.keyboardOff,
              selectedIcon: RightPanelIcons.keyboardOn,
              isActive: isVirtualKeyboardVisible,
            ),
            onTap: () {
              final state = context.read<DevicePreviewStore>();
              state.toggleVirtualKeyboard();
            },
          ),
      ],
    );
  }
}
