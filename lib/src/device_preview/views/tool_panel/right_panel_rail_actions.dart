import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:storybook_ds/src/device_preview/state/state.dart';
import 'package:storybook_ds/src/device_preview/state/store.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/panel_rail_actions.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/accessibility.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/device.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/settings.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/right_panel_icons.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/system.dart';

/// Flags espelhando as sections do painel direito para declarar ações do rail.
class RightPanelRailSections {
  const RightPanelRailSections({
    this.device = const DeviceSection(),
    this.accessibility = const AccessibilitySection(),
    this.settings = const SettingsSection(),
    this.system,
  });

  final DeviceSection device;
  final AccessibilitySection accessibility;
  final SettingsSection settings;
  final SystemSection? system;
}

List<PanelRailAction> buildRightPanelRailActions(
  BuildContext context,
  RightPanelRailSections sections,
) {
  final store = context.read<DevicePreviewStore>();
  final actions = <PanelRailAction>[];

  void add(PanelRailAction action) => actions.add(action);

  if (sections.device.devicePreview) {
    final isEnabled = context.select(
      (DevicePreviewStore s) => s.data.isEnabled,
    );
    add(
      PanelRailAction(
        id: 'device-preview',
        label: 'Device preview',
        icon: RightPanelIcons.devicePreview,
        kind: PanelRailActionKind.toggle,
        isActive: isEnabled,
        stateLabel: isEnabled ? 'Visible' : 'Hidden',
        group: 0,
        onPressed: () {
          final s = context.read<DevicePreviewStore>();
          s.data = s.data.copyWith(isEnabled: !s.data.isEnabled);
        },
      ),
    );
  }

  if (sections.device.model) {
    final deviceName =
        context.select((DevicePreviewStore s) => s.deviceInfo.name);
    final platform = context.select(
      (DevicePreviewStore s) => s.deviceInfo.identifier.platform,
    );
    add(
      PanelRailAction(
        id: 'model',
        label: 'Model',
        icon: RightPanelIcons.platformIcon(platform),
        kind: PanelRailActionKind.navigation,
        stateLabel: deviceName,
        navigationRoute: PanelRailNavigationRoutes.deviceModel,
        group: 0,
      ),
    );
  }

  if (sections.device.orientation) {
    final canRotate = context.select(
      (DevicePreviewStore s) => s.deviceInfo.rotatedSafeAreas != null,
    );
    if (canRotate) {
      final orientation = context.select(
        (DevicePreviewStore s) => s.data.orientation,
      );
      final isLandscape = orientation == Orientation.landscape;
      add(
        PanelRailAction(
          id: 'orientation',
          label: 'Orientation',
          icon: RightPanelIcons.orientation,
          kind: PanelRailActionKind.toggle,
          isActive: isLandscape,
          stateLabel: isLandscape ? 'Landscape' : 'Portrait',
          rotationRadians: isLandscape ? 2.35 : 0.75,
          group: 0,
          onPressed: () => context.read<DevicePreviewStore>().rotate(),
        ),
      );
    }
  }

  if (sections.device.frameVisibility) {
    final isFrameVisible = context.select(
      (DevicePreviewStore s) => s.data.isFrameVisible,
    );
    add(
      PanelRailAction(
        id: 'frame',
        label: 'Frame visibility',
        icon: RightPanelIcons.frameOff,
        selectedIcon: RightPanelIcons.frameOn,
        kind: PanelRailActionKind.toggle,
        isActive: isFrameVisible,
        stateLabel: isFrameVisible ? 'Visible' : 'Hidden',
        group: 0,
        onPressed: () => context.read<DevicePreviewStore>().toggleFrame(),
      ),
    );
  }

  if (sections.device.virtualKeyboard) {
    final visible = context.select(
      (DevicePreviewStore s) => s.data.isVirtualKeyboardVisible,
    );
    add(
      PanelRailAction(
        id: 'keyboard',
        label: 'Virtual keyboard preview',
        icon: RightPanelIcons.keyboardOff,
        selectedIcon: RightPanelIcons.keyboardOn,
        kind: PanelRailActionKind.toggle,
        isActive: visible,
        stateLabel: visible ? 'Visible' : 'Hidden',
        group: 0,
        onPressed: () =>
            context.read<DevicePreviewStore>().toggleVirtualKeyboard(),
      ),
    );
  }

  if (sections.accessibility.accessibleNavigation) {
    final enabled = context.select(
      (DevicePreviewStore s) => s.data.accessibleNavigation,
    );
    add(
      PanelRailAction(
        id: 'accessible-navigation',
        label: 'Accessible navigation',
        icon: RightPanelIcons.accessibleOff,
        selectedIcon: RightPanelIcons.accessibleOn,
        kind: PanelRailActionKind.toggle,
        isActive: enabled,
        stateLabel: enabled ? 'Enabled' : 'Disabled',
        group: 1,
        onPressed: () {
          final s = context.read<DevicePreviewStore>();
          s.data = s.data.copyWith(
            accessibleNavigation: !s.data.accessibleNavigation,
          );
        },
      ),
    );
  }

  if (sections.accessibility.invertColors) {
    final enabled = context.select(
      (DevicePreviewStore s) => s.data.invertColors,
    );
    add(
      PanelRailAction(
        id: 'invert-colors',
        label: 'Invert colors',
        icon: RightPanelIcons.invertOff,
        selectedIcon: RightPanelIcons.invertOn,
        kind: PanelRailActionKind.toggle,
        isActive: enabled,
        stateLabel: enabled ? 'Enabled' : 'Disabled',
        group: 1,
        onPressed: () {
          final s = context.read<DevicePreviewStore>();
          s.data = s.data.copyWith(invertColors: !s.data.invertColors);
        },
      ),
    );
  }

  if (sections.accessibility.boldText) {
    final enabled = context.select(
      (DevicePreviewStore s) => s.data.boldText,
    );
    add(
      PanelRailAction(
        id: 'bold-text',
        label: 'Bold text',
        icon: RightPanelIcons.boldText,
        kind: PanelRailActionKind.toggle,
        isActive: enabled,
        stateLabel: enabled ? 'Enabled' : 'Disabled',
        group: 1,
        onPressed: () {
          final s = context.read<DevicePreviewStore>();
          s.data = s.data.copyWith(boldText: !s.data.boldText);
        },
      ),
    );
  }

  if (sections.accessibility.textScalingFactor) {
    final factor = context.select(
      (DevicePreviewStore s) => s.data.textScaleFactor,
    );
    add(
      PanelRailAction(
        id: 'text-scaling',
        label: 'Text scaling factor',
        icon: RightPanelIcons.textScaling,
        kind: PanelRailActionKind.editor,
        stateLabel: factor.toString(),
        editorTarget: PanelRailEditorTargets.textScalingFactor,
        group: 1,
      ),
    );
  }

  if (sections.settings.backgroundTheme) {
    final backgroundTheme = context.select(
      (DevicePreviewStore s) => s.settings.backgroundTheme,
    );
    final isDark = backgroundTheme == DevicePreviewBackgroundThemeData.dark;
    add(
      PanelRailAction(
        id: 'background-theme',
        label: 'Background color',
        icon: RightPanelIcons.backgroundTheme,
        kind: PanelRailActionKind.toggle,
        isActive: isDark,
        stateLabel: isDark ? 'Dark' : 'Light',
        group: 2,
        onPressed: () {
          final s = context.read<DevicePreviewStore>();
          final current = s.settings.backgroundTheme;
          s.settings = s.settings.copyWith(
            backgroundTheme: current == DevicePreviewBackgroundThemeData.dark
                ? DevicePreviewBackgroundThemeData.light
                : DevicePreviewBackgroundThemeData.dark,
          );
        },
      ),
    );
  }

  if (sections.settings.toolsTheme) {
    final toolbarTheme = context.select(
      (DevicePreviewStore s) => s.settings.toolbarTheme,
    );
    final isDark = toolbarTheme == DevicePreviewToolBarThemeData.dark;
    add(
      PanelRailAction(
        id: 'tools-theme',
        label: 'Tools theme',
        icon: RightPanelIcons.toolsTheme,
        kind: PanelRailActionKind.toggle,
        isActive: isDark,
        stateLabel: isDark ? 'Dark' : 'Light',
        group: 2,
        onPressed: () {
          final s = context.read<DevicePreviewStore>();
          final current = s.settings.toolbarTheme;
          s.settings = s.settings.copyWith(
            toolbarTheme: current == DevicePreviewToolBarThemeData.dark
                ? DevicePreviewToolBarThemeData.light
                : DevicePreviewToolBarThemeData.dark,
          );
        },
      ),
    );
  }

  final system = sections.system;
  if (system != null) {
    if (system.locale) {
      final localeCode =
          context.select((DevicePreviewStore s) => s.data.locale);
      final locales = store.locales;
      final selected = locales.firstWhere(
        (e) => e.code == localeCode,
        orElse: () => locales.first,
      );
      add(
        PanelRailAction(
          id: 'locale',
          label: 'Locale',
          icon: RightPanelIcons.locale,
          kind: PanelRailActionKind.navigation,
          stateLabel: selected.name,
          navigationRoute: PanelRailNavigationRoutes.locale,
          group: 3,
        ),
      );
    }
    if (system.theme) {
      final isDarkMode = context.select(
        (DevicePreviewStore s) => s.data.isDarkMode,
      );
      add(
        PanelRailAction(
          id: 'system-theme',
          label: 'Theme',
          icon: RightPanelIcons.systemThemeIcon(isDarkMode),
          kind: PanelRailActionKind.toggle,
          isActive: isDarkMode,
          stateLabel: isDarkMode ? 'Dark' : 'Light',
          group: 3,
          onPressed: () => context.read<DevicePreviewStore>().toggleDarkMode(),
        ),
      );
    }
  }

  return actions;
}
