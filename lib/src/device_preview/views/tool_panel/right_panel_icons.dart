import 'package:material_ui/material_ui.dart';

/// Ícones compartilhados entre o rail colapsado e o painel expandido (direita).
abstract final class RightPanelIcons {
  static const devicePreview = Icons.devices_rounded;
  static const orientation = Icons.screen_rotation_rounded;
  static const keyboardOn = Icons.keyboard_rounded;
  static const keyboardOff = Icons.keyboard_outlined;
  static const frameOn = Icons.border_outer_rounded;
  static const frameOff = Icons.border_clear_rounded;
  static const accessibleOn = Icons.accessible_forward;
  static const accessibleOff = Icons.accessible_rounded;
  static const invertOn = Icons.invert_colors_rounded;
  static const invertOff = Icons.format_color_reset_outlined;
  static const boldText = Icons.format_bold_rounded;
  static const textScaling = Icons.text_format_rounded;
  static const backgroundTheme = Icons.contrast_rounded;
  static const toolsTheme = Icons.palette_rounded;
  static const locale = Icons.language_rounded;
  static const navigationChevron = Icons.chevron_right_rounded;

  static IconData platformIcon(TargetPlatform platform) {
    switch (platform) {
      case TargetPlatform.android:
        return Icons.android_rounded;
      case TargetPlatform.iOS:
        return Icons.phone_iphone_rounded;
      case TargetPlatform.macOS:
        return Icons.laptop_mac_rounded;
      case TargetPlatform.windows:
        return Icons.desktop_windows_rounded;
      case TargetPlatform.linux:
        return Icons.computer_rounded;
      case TargetPlatform.fuchsia:
        return Icons.device_unknown_rounded;
    }
  }

  static IconData systemThemeIcon(bool isDark) =>
      isDark ? Icons.brightness_3 : Icons.brightness_high;
}
