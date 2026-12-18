// ignore_for_file: deprecated_member_use

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:storybook_ds/src/device_preview/state/store.dart';
import 'package:storybook_ds/src/l10n/storybook_strings.dart';

import '../panel_option_icon.dart';
import '../panel_rail_theme.dart';
import '../right_panel_icons.dart';
import 'section.dart';

/// All the simulated accessibility settings.
class AccessibilitySection extends StatelessWidget {
  /// Create a new menu section with simulated accessibility settings.
  ///
  /// The items can be hidden with [accessibleNavigation], [invertColors],
  /// [textScalingFactor] parameters.
  const AccessibilitySection({
    this.accessibleNavigation = true,
    this.invertColors = true,
    this.textScalingFactor = true,
    this.boldText = true,
  }) : super(key: null);

  /// Allow to enable accessible navigation mode.
  final bool accessibleNavigation;

  /// Allow to enable invert color mode.
  final bool invertColors;

  /// Allow to edit the current text scaling factor.
  final bool textScalingFactor;

  /// Allow to edit the current text weight.
  final bool boldText;

  @override
  Widget build(BuildContext context) {
    final textScalingFactor = context.select(
      (DevicePreviewStore store) => store.data.textScaleFactor,
    );
    final boldText = context.select(
      (DevicePreviewStore store) => store.data.boldText,
    );
    final accessibleNavigation = context.select(
      (DevicePreviewStore store) => store.data.accessibleNavigation,
    );
    final invertColors = context.select(
      (DevicePreviewStore store) => store.data.invertColors,
    );
    final rail = PanelRailThemeData.of(context);
    return ToolPanelSection(
      title: StorybookStrings.accessibilitySection(context),
      children: [
        if (this.accessibleNavigation)
          ListTile(
            key: const Key('accessible-navigation'),
            title: Text(StorybookStrings.accessibleNavigation(context)),
            subtitle: Text(
              accessibleNavigation
                  ? StorybookStrings.enabled(context)
                  : StorybookStrings.disabled(context),
            ),
            trailing: PanelOptionIcon(
              icon: RightPanelIcons.accessibleOff,
              selectedIcon: RightPanelIcons.accessibleOn,
              isActive: accessibleNavigation,
            ),
            onTap: () {
              final state = context.read<DevicePreviewStore>();
              state.data = state.data.copyWith(
                accessibleNavigation: !accessibleNavigation,
              );
            },
          ),
        if (this.invertColors)
          ListTile(
            key: const Key('invert-colors'),
            title: Text(StorybookStrings.invertColors(context)),
            subtitle: Text(
              invertColors
                  ? StorybookStrings.enabled(context)
                  : StorybookStrings.disabled(context),
            ),
            trailing: PanelOptionIcon(
              icon: RightPanelIcons.invertOff,
              selectedIcon: RightPanelIcons.invertOn,
              isActive: invertColors,
            ),
            onTap: () {
              final state = context.read<DevicePreviewStore>();
              state.data = state.data.copyWith(
                invertColors: !invertColors,
              );
            },
          ),
        if (this.boldText)
          ListTile(
            key: const Key('bold-text'),
            title: Text(StorybookStrings.boldText(context)),
            subtitle: Text(
              boldText
                  ? StorybookStrings.enabled(context)
                  : StorybookStrings.disabled(context),
            ),
            trailing: PanelOptionIcon(
              icon: RightPanelIcons.boldText,
              isActive: boldText,
            ),
            onTap: () {
              final state = context.read<DevicePreviewStore>();
              state.data = state.data.copyWith(
                boldText: !boldText,
              );
            },
          ),
        if (this.textScalingFactor) ...[
          ListTile(
            key: const Key('text-scaling-factor'),
            title: Text(StorybookStrings.textScalingFactor(context)),
            subtitle: Text(textScalingFactor.toString()),
            trailing: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..scale(
                  textScalingFactor >= 2
                      ? 1.0
                      : (textScalingFactor < 1 ? 0.25 : 0.6),
                ),
              child: Icon(
                RightPanelIcons.textScaling,
                color: rail.iconColor,
              ),
            ),
          ),
          ListTile(
            key: const Key('text-scaling-slider'),
            title: Slider(
              value: textScalingFactor,
              onChanged: (v) {
                final state = context.read<DevicePreviewStore>();
                state.data = state.data.copyWith(textScaleFactor: v);
              },
              min: 0.25,
              max: 3,
              divisions: 11,
            ),
          ),
        ],
      ],
    );
  }
}
