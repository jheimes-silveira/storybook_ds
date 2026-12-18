import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:storybook_ds/src/device_preview/state/store.dart';

import '../panel_option_icon.dart';
import '../right_panel_icons.dart';
import 'section.dart';
import 'subsections/locale.dart';

/// All the simulated system settings.
class SystemSection extends StatelessWidget {
  /// Create a new menu section with simulated systel properties.
  ///
  /// The items can be hidden with [locale], [theme] parameters.
  const SystemSection({
    super.key,
    this.locale = true,
    this.theme = true,
  });

  /// Allow to select the current device locale.
  final bool locale;

  /// Allow to override the current system theme (dark/light)
  final bool theme;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.select(
      (DevicePreviewStore store) => store.data.isDarkMode,
    );

    final locales = context.select(
      (DevicePreviewStore store) => store.locales,
    );

    final localeCode = context.select(
      (DevicePreviewStore store) => store.data.locale,
    );

    final selectedLocale = locales.firstWhere(
      (element) => element.code == localeCode,
      orElse: () => locales.first,
    );

    return ToolPanelSection(
      title: 'System',
      children: [
        if (locale)
          ListTile(
            key: const Key('locale'),
            title: const Text('Locale'),
            subtitle: Text(selectedLocale.name),
            trailing: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PanelOptionIcon(icon: RightPanelIcons.locale),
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
                    child: const LocalePicker(),
                  ),
                ),
              );
            },
          ),
        if (theme)
          ListTile(
            key: const Key('theme'),
            title: const Text('Theme'),
            subtitle: Text(isDarkMode ? 'Dark' : 'Light'),
            trailing: PanelOptionIcon(
              icon: RightPanelIcons.systemThemeIcon(isDarkMode),
              isActive: isDarkMode,
            ),
            onTap: () {
              final state = context.read<DevicePreviewStore>();
              state.toggleDarkMode();
            },
          ),
      ],
    );
  }
}
