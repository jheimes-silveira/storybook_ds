// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
// ignore: implementation_imports
import 'package:storybook_ds/src/theme/storybook_tool_panel_theme_scope.dart';
import 'package:trama_ui/trama_ui.dart';

import 'shell/showroom_shell.dart';
import 'stories/showroom_story_registry.dart';
import 'theme/showroom_theme_preset.dart';

void main() {
  runApp(const StorybookDemoApp());
}

/// Aplicação de demonstração do `storybook_ds` apresentando componentes
/// do Trama UI e o exemplo de referência `CustomCard`.
class StorybookDemoApp extends StatefulWidget {
  const StorybookDemoApp({super.key});

  @override
  State<StorybookDemoApp> createState() => _StorybookDemoAppState();
}

class _StorybookDemoAppState extends State<StorybookDemoApp> {
  String _selectedStoryId = showroomStories.first.id;
  ShowroomThemePreset _selectedPreset = ShowroomThemePreset.tramaDefault;
  Brightness _brightness = Brightness.light;
  bool _isSidebarVisible = true;
  late ShowroomThemeBundle _themeBundle;

  @override
  void initState() {
    super.initState();
    _themeBundle = buildShowroomThemeBundle(_selectedPreset, _brightness);
    // Pré-aquece paletas de tema em Isolate (Mobile/Desktop) sem bloquear o 1º frame.
    prewarmShowroomThemePalettes();
  }

  void _updateTheme({
    ShowroomThemePreset? preset,
    Brightness? brightness,
  }) {
    final nextPreset = preset ?? _selectedPreset;
    final nextBrightness = brightness ?? _brightness;
    if (nextPreset == _selectedPreset && nextBrightness == _brightness) {
      return;
    }
    setState(() {
      _selectedPreset = nextPreset;
      _brightness = nextBrightness;
      _themeBundle = buildShowroomThemeBundle(nextPreset, nextBrightness);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Storybook DS — Trama UI Showroom',
      theme: _themeBundle.themeData,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        TrLocalizations.delegate,
        // ignore: deprecated_member_use
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        // ignore: deprecated_member_use
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'BR'),
        Locale('en'),
      ],
      home: StorybookToolPanelThemeScope(
        theme: _themeBundle.toolPanelTheme,
        child: ShowroomShell(
          selectedStoryId: _selectedStoryId,
          selectedPreset: _selectedPreset,
          brightness: _brightness,
          isSidebarVisible: _isSidebarVisible,
          onStorySelected: (storyId) {
            if (storyId == _selectedStoryId) return;
            setState(() => _selectedStoryId = storyId);
          },
          onSidebarVisibilityChanged: (visible) {
            if (visible == _isSidebarVisible) return;
            setState(() => _isSidebarVisible = visible);
          },
          onPresetChanged: (preset) => _updateTheme(preset: preset),
          onBrightnessChanged: (brightness) =>
              _updateTheme(brightness: brightness),
        ),
      ),
    );
  }
}
