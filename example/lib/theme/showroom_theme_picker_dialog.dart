// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:trama_ui/trama_ui.dart';

import 'showroom_theme_preset.dart';

/// Diálogo para escolha do tema (preset visual) e do modo Claro/Escuro
/// no showroom do Trama UI.
class ShowroomThemePickerDialog extends StatefulWidget {
  const ShowroomThemePickerDialog({
    super.key,
    required this.initialPreset,
    required this.initialBrightness,
    required this.onPresetChanged,
    required this.onBrightnessChanged,
  });

  final ShowroomThemePreset initialPreset;
  final Brightness initialBrightness;
  final ValueChanged<ShowroomThemePreset> onPresetChanged;
  final ValueChanged<Brightness> onBrightnessChanged;

  @override
  State<ShowroomThemePickerDialog> createState() =>
      _ShowroomThemePickerDialogState();
}

class _ShowroomThemePickerDialogState extends State<ShowroomThemePickerDialog> {
  late ShowroomThemePreset _selectedPreset;
  late Brightness _selectedBrightness;

  @override
  void initState() {
    super.initState();
    _selectedPreset = widget.initialPreset;
    _selectedBrightness = widget.initialBrightness;
  }

  void _selectPreset(ShowroomThemePreset preset) {
    if (_selectedPreset == preset) return;
    setState(() => _selectedPreset = preset);
    widget.onPresetChanged(preset);
  }

  void _selectBrightness(Brightness brightness) {
    if (_selectedBrightness == brightness) return;
    setState(() => _selectedBrightness = brightness);
    widget.onBrightnessChanged(brightness);
  }

  @override
  Widget build(BuildContext context) {
    final trTheme = TrTheme.of(context);
    final colors = trTheme.colors;

    return AlertDialog(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      titlePadding: const EdgeInsets.fromLTRB(24, 20, 12, 8),
      contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      title: Row(
        children: [
          Expanded(
            child: Text(
              'Aparência do Showroom',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Fechar',
            icon: Icon(Icons.close, color: colors.onSurfaceVariant),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Modo de cor',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _BrightnessOption(
                      label: 'Claro',
                      icon: Icons.light_mode_outlined,
                      selected: _selectedBrightness == Brightness.light,
                      colors: colors,
                      onTap: () => _selectBrightness(Brightness.light),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _BrightnessOption(
                      label: 'Escuro',
                      icon: Icons.dark_mode_outlined,
                      selected: _selectedBrightness == Brightness.dark,
                      colors: colors,
                      onTap: () => _selectBrightness(Brightness.dark),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Tema',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              for (final preset in ShowroomThemePreset.values) ...[
                _PresetOptionTile(
                  preset: preset,
                  brightness: _selectedBrightness,
                  selected: _selectedPreset == preset,
                  colors: colors,
                  onTap: () => _selectPreset(preset),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Fechar', style: TextStyle(color: colors.primary)),
        ),
      ],
    );
  }
}

class _BrightnessOption extends StatelessWidget {
  const _BrightnessOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final TrColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? colors.primaryContainer : colors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? colors.onPrimaryContainer : colors.onSurface,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? colors.onPrimaryContainer : colors.onSurface,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetOptionTile extends StatelessWidget {
  const _PresetOptionTile({
    required this.preset,
    required this.brightness,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final ShowroomThemePreset preset;
  final Brightness brightness;
  final bool selected;
  final TrColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final swatch = preset.swatchFor(brightness);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? colors.primaryContainer : colors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: swatch,
                shape: BoxShape.circle,
                border: Border.all(color: colors.outline, width: 1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    preset.label,
                    style: TextStyle(
                      color: selected
                          ? colors.onPrimaryContainer
                          : colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    preset.description,
                    style: TextStyle(
                      color: selected
                          ? colors.onPrimaryContainer
                          : colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Icon(
                Icons.check_circle,
                size: 20,
                color: colors.onPrimaryContainer,
              ),
          ],
        ),
      ),
    );
  }
}
