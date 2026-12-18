import 'package:material_ui/material_ui.dart';

/// Rótulos do chrome do Storybook (PT-BR padrão, EN quando `locale.languageCode == 'en'`).
abstract final class StorybookStrings {
  static Locale _locale(BuildContext context) =>
      Localizations.maybeLocaleOf(context) ?? const Locale('pt', 'BR');

  static bool _en(BuildContext context) =>
      _locale(context).languageCode == 'en';

  static String previewTab(BuildContext context) =>
      _en(context) ? 'Preview' : 'Preview';

  static String codeTab(BuildContext context) =>
      _en(context) ? 'Generated code' : 'Código gerado';

  static String splitCodePanelOpen(BuildContext context) => _en(context)
      ? 'Show generated code beside preview'
      : 'Mostrar código ao lado do preview';

  static String splitCodePanelClose(BuildContext context) => _en(context)
      ? 'Hide code beside preview'
      : 'Ocultar código ao lado do preview';

  static String generatedCodePanelTitle(BuildContext context) =>
      _en(context) ? 'Generated code' : 'Código gerado';

  static String attributesPanelTitle(BuildContext context) =>
      _en(context) ? 'Attributes' : 'Atributos';

  static String devicePanelTitle(BuildContext context) =>
      _en(context) ? 'Device & accessibility' : 'Dispositivo e acessibilidade';

  static String bottomBarAttributes(BuildContext context) =>
      _en(context) ? 'Attributes' : 'Atributos';

  static String bottomBarDevice(BuildContext context) =>
      _en(context) ? 'Device' : 'Dispositivo';

  static String accessibilitySection(BuildContext context) =>
      _en(context) ? 'Accessibility' : 'Acessibilidade';

  static String deviceSection(BuildContext context) =>
      _en(context) ? 'Device' : 'Dispositivo';

  static String accessibleNavigation(BuildContext context) =>
      _en(context) ? 'Accessible navigation' : 'Navegação acessível';

  static String invertColors(BuildContext context) =>
      _en(context) ? 'Invert colors' : 'Inverter cores';

  static String boldText(BuildContext context) =>
      _en(context) ? 'Bold text' : 'Texto em negrito';

  static String textScalingFactor(BuildContext context) =>
      _en(context) ? 'Text scaling factor' : 'Fator de escala do texto';

  static String enabled(BuildContext context) =>
      _en(context) ? 'Enabled' : 'Ativado';

  static String disabled(BuildContext context) =>
      _en(context) ? 'Disabled' : 'Desativado';

  static String devicePreviewTile(BuildContext context) =>
      _en(context) ? 'Device preview' : 'Preview do dispositivo';

  static String visible(BuildContext context) =>
      _en(context) ? 'Visible' : 'Visível';

  static String hidden(BuildContext context) =>
      _en(context) ? 'Hidden' : 'Oculto';

  static String model(BuildContext context) =>
      _en(context) ? 'Model' : 'Modelo';

  static String orientation(BuildContext context) =>
      _en(context) ? 'Orientation' : 'Orientação';

  static String landscape(BuildContext context) =>
      _en(context) ? 'Landscape' : 'Paisagem';

  static String portrait(BuildContext context) =>
      _en(context) ? 'Portrait' : 'Retrato';

  static String frameVisibility(BuildContext context) =>
      _en(context) ? 'Frame visibility' : 'Visibilidade do frame';

  static String virtualKeyboard(BuildContext context) =>
      _en(context) ? 'Virtual keyboard preview' : 'Teclado virtual';

  static String railConstructors(BuildContext context) =>
      _en(context) ? 'Constructors' : 'Construtores';

  static String railThemes(BuildContext context) =>
      _en(context) ? 'Themes' : 'Temas';

  static String railExtra(BuildContext context) =>
      _en(context) ? 'Extra' : 'Extra';

  static String themeSectionTitle(BuildContext context) =>
      _en(context) ? 'Theme' : 'Tema';

  static String themeModeLight(BuildContext context) =>
      _en(context) ? 'light' : 'Claro';

  static String themeModeDark(BuildContext context) =>
      _en(context) ? 'dark' : 'Escuro';
}
