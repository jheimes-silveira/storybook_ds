import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
// ignore: implementation_imports
import 'package:storybook_ds/src/theme/storybook_tool_panel_theme_scope.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

/// Identidades visuais disponíveis no showroom do Trama UI.
enum ShowroomThemePreset {
  tramaDefault(
    label: 'Trama Padrão',
    description: 'Paleta oficial índigo e violeta do Trama UI',
    lightSwatch: Color(0xFF6366F1),
    darkSwatch: Color(0xFF818CF8),
  ),
  ocean(
    label: 'Oceano',
    description: 'Tons azuis profundos com contraste frio',
    lightSwatch: Color(0xFF0284C7),
    darkSwatch: Color(0xFF38BDF8),
  ),
  terracotta(
    label: 'Terracota',
    description: 'Paleta quente terrosa com acentos âmbar',
    lightSwatch: Color(0xFFC2410C),
    darkSwatch: Color(0xFFFB923C),
  );

  const ShowroomThemePreset({
    required this.label,
    required this.description,
    required this.lightSwatch,
    required this.darkSwatch,
  });

  final String label;
  final String description;
  final Color lightSwatch;
  final Color darkSwatch;

  /// Cor representativa do preset para o [brightness] informado.
  Color swatchFor(Brightness brightness) {
    return brightness == Brightness.dark ? darkSwatch : lightSwatch;
  }
}

/// Pacote sincronizado de temas para o showroom: [ThemeData] (contendo
/// [TrTheme] e [StorybookTheme] em `extensions`) e [StorybookToolPanelTheme].
@immutable
class ShowroomThemeBundle {
  const ShowroomThemeBundle({
    required this.preset,
    required this.brightness,
    required this.themeData,
    required this.toolPanelTheme,
  });

  final ShowroomThemePreset preset;
  final Brightness brightness;
  final ThemeData themeData;
  final StorybookToolPanelTheme toolPanelTheme;
}

final Map<(ShowroomThemePreset, Brightness), ShowroomThemeBundle>
_showroomThemeBundleCache = {};

/// Pré-aquece o cálculo puro de paletas [ColorScheme.fromSeed] em um Isolate
/// secundário (via [compute] em Mobile/Desktop; fallback seguro na Web) para
/// reduzir latência na primeira troca de tema.
Future<void> prewarmShowroomThemePalettes() async {
  if (kIsWeb) return;
  try {
    await compute<int, int>(_computeSeedPalettesInIsolate, 0);
  } catch (_) {
    // Pré-aquecimento é best-effort; nunca bloqueia o app em caso de falha.
  }
}

int _computeSeedPalettesInIsolate(int _) {
  var count = 0;
  for (final preset in ShowroomThemePreset.values) {
    for (final brightness in Brightness.values) {
      ColorScheme.fromSeed(
        seedColor: preset.swatchFor(brightness),
        brightness: brightness,
      );
      count++;
    }
  }
  return count;
}

/// Constrói (com cache por combinação [preset] × [brightness]) o conjunto
/// sincronizado de temas para o showroom, evitando recalcular [ThemeData] e
/// [ColorScheme.fromSeed] a cada troca de componente ou toggle da sidebar.
ShowroomThemeBundle buildShowroomThemeBundle(
  ShowroomThemePreset preset,
  Brightness brightness,
) {
  final cacheKey = (preset, brightness);
  final cached = _showroomThemeBundleCache[cacheKey];
  if (cached != null) return cached;

  final isDark = brightness == Brightness.dark;
  final baseTheme = isDark ? TrTheme.dark() : TrTheme.light();
  final baseTrTheme =
      baseTheme.extension<TrTheme>() ??
      TrTheme(
        colors: isDark ? TrColors.dark() : TrColors.light(),
        typography: TrTypography.regular(),
        spacing: TrSpacing.regular(),
        borderRadius: TrBorderRadius.regular(),
        shadows: TrShadows.regular(),
      );

  final customizedColors = _customizeColors(
    base: baseTrTheme.colors,
    preset: preset,
    isDark: isDark,
  );
  final trTheme = baseTrTheme.copyWith(colors: customizedColors);

  final colorScheme = _buildColorScheme(
    colors: customizedColors,
    brightness: brightness,
  );

  final storybookTheme = _buildStorybookTheme(
    colors: customizedColors,
    isDark: isDark,
  );

  final toolPanelTheme = _buildToolPanelTheme(
    colors: customizedColors,
    isDark: isDark,
  );

  final themeData = baseTheme.copyWith(
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: customizedColors.background,
    extensions: [trTheme, storybookTheme],
  );

  final bundle = ShowroomThemeBundle(
    preset: preset,
    brightness: brightness,
    themeData: themeData,
    toolPanelTheme: toolPanelTheme,
  );
  _showroomThemeBundleCache[cacheKey] = bundle;
  return bundle;
}

TrColors _customizeColors({
  required TrColors base,
  required ShowroomThemePreset preset,
  required bool isDark,
}) {
  switch (preset) {
    case ShowroomThemePreset.tramaDefault:
      return base;
    case ShowroomThemePreset.ocean:
      if (isDark) {
        return base.copyWith(
          primary: const Color(0xFF38BDF8),
          primaryContainer: const Color(0xFF0C4A6E),
          onPrimary: const Color(0xFF082F49),
          onPrimaryContainer: const Color(0xFFE0F2FE),
          secondary: const Color(0xFF2DD4BF),
          secondaryContainer: const Color(0xFF134E4A),
          onSecondary: const Color(0xFF042F2E),
          onSecondaryContainer: const Color(0xFFCCFBF1),
          inversePrimary: const Color(0xFF0284C7),
          background: const Color(0xFF0B1520),
          surface: const Color(0xFF0F1D2C),
          surfaceVariant: const Color(0xFF16283B),
          surfaceContainerHighest: const Color(0xFF1E344B),
          backgroundColor: const Color(0xFF0F1D2C),
          outline: const Color(0xFF335270),
          outlineVariant: const Color(0xFF1E344B),
          splashColor: const Color(0x3338BDF8),
          highlightColor: const Color(0x1F38BDF8),
        );
      }
      return base.copyWith(
        primary: const Color(0xFF0284C7),
        primaryContainer: const Color(0xFFE0F2FE),
        onPrimary: const Color(0xFFFFFFFF),
        onPrimaryContainer: const Color(0xFF0C4A6E),
        secondary: const Color(0xFF0D9488),
        secondaryContainer: const Color(0xFFCCFBF1),
        onSecondary: const Color(0xFFFFFFFF),
        onSecondaryContainer: const Color(0xFF134E4A),
        inversePrimary: const Color(0xFF38BDF8),
        background: const Color(0xFFF0F9FF),
        surface: const Color(0xFFFFFFFF),
        surfaceVariant: const Color(0xFFE6F4FE),
        surfaceContainerHighest: const Color(0xFFBAE6FD),
        backgroundColor: const Color(0xFFFFFFFF),
        outline: const Color(0xFF93C5FD),
        outlineVariant: const Color(0xFFDBEAFE),
        splashColor: const Color(0x330284C7),
        highlightColor: const Color(0x1F0284C7),
      );
    case ShowroomThemePreset.terracotta:
      if (isDark) {
        return base.copyWith(
          primary: const Color(0xFFFB923C),
          primaryContainer: const Color(0xFF7C2D12),
          onPrimary: const Color(0xFF431407),
          onPrimaryContainer: const Color(0xFFFFEDD5),
          secondary: const Color(0xFFFBBF24),
          secondaryContainer: const Color(0xFF78350F),
          onSecondary: const Color(0xFF451A03),
          onSecondaryContainer: const Color(0xFFFEF3C7),
          inversePrimary: const Color(0xFFC2410C),
          background: const Color(0xFF1A120E),
          surface: const Color(0xFF241914),
          surfaceVariant: const Color(0xFF31221B),
          surfaceContainerHighest: const Color(0xFF422D24),
          backgroundColor: const Color(0xFF241914),
          outline: const Color(0xFF6B4C3E),
          outlineVariant: const Color(0xFF422D24),
          splashColor: const Color(0x33FB923C),
          highlightColor: const Color(0x1FFB923C),
        );
      }
      return base.copyWith(
        primary: const Color(0xFFC2410C),
        primaryContainer: const Color(0xFFFFEDD5),
        onPrimary: const Color(0xFFFFFFFF),
        onPrimaryContainer: const Color(0xFF7C2D12),
        secondary: const Color(0xFFD97706),
        secondaryContainer: const Color(0xFFFEF3C7),
        onSecondary: const Color(0xFFFFFFFF),
        onSecondaryContainer: const Color(0xFF78350F),
        inversePrimary: const Color(0xFFFB923C),
        background: const Color(0xFFFFF7ED),
        surface: const Color(0xFFFFFFFF),
        surfaceVariant: const Color(0xFFFFEFE0),
        surfaceContainerHighest: const Color(0xFFFED7AA),
        backgroundColor: const Color(0xFFFFFFFF),
        outline: const Color(0xFFFDBA74),
        outlineVariant: const Color(0xFFFFEDD5),
        splashColor: const Color(0x33C2410C),
        highlightColor: const Color(0x1FC2410C),
      );
  }
}

ColorScheme _buildColorScheme({
  required TrColors colors,
  required Brightness brightness,
}) {
  return ColorScheme.fromSeed(
    seedColor: colors.primary,
    brightness: brightness,
    primary: colors.primary,
    onPrimary: colors.onPrimary,
    primaryContainer: colors.primaryContainer,
    onPrimaryContainer: colors.onPrimaryContainer,
    secondary: colors.secondary,
    onSecondary: colors.onSecondary,
    secondaryContainer: colors.secondaryContainer,
    onSecondaryContainer: colors.onSecondaryContainer,
    tertiary: colors.tertiary,
    onTertiary: colors.onTertiary,
    tertiaryContainer: colors.tertiaryContainer,
    onTertiaryContainer: colors.onTertiaryContainer,
    surface: colors.surface,
    onSurface: colors.onSurface,
    surfaceContainerHighest: colors.surfaceContainerHighest,
    inverseSurface: colors.inverseSurface,
    onInverseSurface: colors.onInverseSurface,
    inversePrimary: colors.inversePrimary,
    error: colors.error,
    onError: colors.onError,
    errorContainer: colors.errorContainer,
    onErrorContainer: colors.onErrorContainer,
    outline: colors.outline,
    outlineVariant: colors.outlineVariant,
    scrim: colors.scrim,
  );
}

StorybookTheme _buildStorybookTheme({
  required TrColors colors,
  required bool isDark,
}) {
  final base = isDark
      ? StorybookThemePresets.dark
      : StorybookThemePresets.light;
  final toolbarColors = StorybookToolbarColors(
    color: colors.primary,
    onColor: colors.onPrimary,
    surface: colors.surface,
    onSurface: colors.onSurface,
  );

  return base.copyWith(
    panelBorderColor: colors.outlineVariant,
    chipBorderColor: colors.outline,
    chipSelectedBackgroundColor: colors.primaryContainer,
    chipUnselectedBackgroundColor: colors.surface,
    chipSelectedTextColor: colors.onPrimaryContainer,
    chipUnselectedTextColor: colors.onSurface,
    checkColor: colors.onPrimary,
    checkBackgroundColor: colors.primary,
    toolbarLightColors: toolbarColors,
    toolbarDarkColors: toolbarColors,
    appBarTitleStyle: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: colors.onSurface,
    ),
    expansionTileIconColor: colors.primary,
    expansionTileTextColor: colors.onSurface,
    expansionTileBackgroundColor: colors.surface,
    requiredAsteriskColor: colors.error,
  );
}

StorybookToolPanelTheme _buildToolPanelTheme({
  required TrColors colors,
  required bool isDark,
}) {
  final panelBackground = isDark ? colors.surface : colors.background;

  return StorybookToolPanelTheme(
    backgroundColor: panelBackground,
    textColor: colors.onSurface,
    iconColor: colors.primary,
    borderColor: colors.outlineVariant,
    borderWidth: 1.0,
    textStyle: TextStyle(color: colors.onSurface),
    titleStyle: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: colors.onSurface,
    ),
    showDivider: true,
    dividerColor: colors.outlineVariant,
  );
}

/// Mixin que sincroniza automaticamente [Storybook.storybookTheme] e
/// [Storybook.toolPanelTheme] com o tema ativo do showroom (3 presets ×
/// Claro/Escuro), mantendo a mesma identidade visual nos painéis do Storybook.
mixin ShowroomStorybookThemeMixin<T extends StatefulWidget> on Storybook<T> {
  @override
  StorybookTheme? get storybookTheme =>
      Theme.of(context).extension<StorybookTheme>();

  @override
  StorybookToolPanelTheme? get toolPanelTheme =>
      StorybookToolPanelThemeScope.of(context);
}
