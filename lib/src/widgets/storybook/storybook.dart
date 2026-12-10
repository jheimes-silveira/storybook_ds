// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:storybook_ds/src/device_preview/device_preview.dart';
import 'package:storybook_ds/src/device_preview/model/tools_panel_model.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/accessibility.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/device.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/section.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/settings.dart';
import 'package:storybook_ds/src/models/multiple_theme_settings.dart';
import 'package:storybook_ds/src/models/storybook_panels_config.dart';
import 'package:storybook_ds/src/theme/storybook_theme.dart';
import 'package:storybook_ds/src/theme/storybook_theme_scope.dart';
import 'package:storybook_ds/src/theme/storybook_tool_panel_theme.dart';
import 'package:storybook_ds/src/theme/storybook_tool_panel_theme_scope.dart';
import 'package:storybook_ds/src/utils/typedef_storybook.dart';
import 'package:storybook_ds/src/widgets/attributes_variant/strategies/attribute_change_bus.dart';
import 'package:storybook_ds/src/widgets/attributes_variant/strategies/attribute_editor_registry.dart';
import 'package:storybook_ds/src/widgets/attributes_variant/strategies/attribute_editor_strategies.dart';

import '../../models/model/attribute_model.dart';
import '../../utils/utils.dart';
import '../content_widget.dart';

import 'storybook_component/storybook_component.dart';

abstract class Storybook<T extends StatefulWidget> extends State<T> {
  StoryBookComponentController? internalController;
  bool _ownsInternalController = false;

  StoryBookComponentController get controller {
    if (internalController == null) {
      internalController = StoryBookComponentController(
        StoryBookComponentProperties(
          attributes: attributes,
          selectedConstructor: '',
        ),
      );
      _ownsInternalController = true;
    }
    return internalController!;
  }

  String get selectedConstructor => controller.selectedConstructor ?? '';
  set selectedConstructor(String value) {
    controller.selectedConstructor = value;
  }

  /// Título do Storybook.
  String get title;

  /// Descrição do Storybook.
  String get description => '';

  /// Multiplos themas
  MultipleThemeSettings? multipleThemeSettings;

  /// Lista de atributos do Storybook.
  List<AttributeModel> get attributes;

  /// Nome do objeto em exibição.
  String get nameObjectInDisplay;

  /// Constrói o widget do componente.
  Widget buildComponentWidget(BuildContext context);

  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom;

  /// Tema customizável do storybook.
  /// Se null, usa [StorybookTheme.defaults].
  StorybookTheme? get storybookTheme => null;

  /// Configuração dos painéis redimensionáveis do device preview.
  /// Se null, usa o padrão de [StorybookPanelsConfig] (`fullScreen: true`).
  StorybookPanelsConfig? get panelsConfig => null;

  /// Tema dos painéis laterais (atributos e configurações).
  ///
  /// Se null, usa [StorybookToolPanelTheme.defaults].
  /// Sobrescreva para customizar fundo, cores, título, borda e divisórias.
  StorybookToolPanelTheme? get toolPanelTheme => null;

  /// Flag de inicialização: registra as estratégias padrão do
  /// [AttributeEditorRegistry] apenas uma vez por processo.
  static bool _strategiesRegistered = false;

  /// Barramento de mudanças **desta instância** de `Storybook`.
  /// Usado para que `onUpdateAttributes` saiba se há mudanças
  /// pendentes sem chamar `setState(() {})` cegamente. Cada
  /// `Storybook` possui a sua própria instância — não é singleton.
  final AttributeChangeBus _changeBus = AttributeChangeBus();

  @override
  void initState() {
    super.initState();
    // Garante (uma única vez no processo) que as estratégias padrão
    // estão registradas no [AttributeEditorRegistry].
    if (!_strategiesRegistered) {
      _strategiesRegistered = true;
      registerStandardAttributeStrategies(AttributeEditorRegistry.instance);
    }
  }

  @override
  void dispose() {
    if (_ownsInternalController) {
      internalController?.dispose();
    }
    super.dispose();
  }

  @protected
  @mustCallSuper
  void onUpdateAttributes(List<AttributeModel> attributes) {
    _changeBus.clear();
    controller.onUpdateAttributes(attributes);
  }

  void onUpdateTheme(MultipleThemeSettings multipleThemeSettings) {}

  void onUpdateSelectedConstructor(String constructor) {
    controller.selectedConstructor = constructor;
  }

  dynamic getWhereAttribut(String name) {
    final attribute = attributes.firstWhere(
      (e) => e.name == name,
      orElse: () => AttributeModel(type: '', name: ''),
    );
    return attribute.selectedValue?.value;
  }

  @override
  Widget build(BuildContext context) {
    final theme = storybookTheme ?? StorybookTheme.defaults();
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final availableHeight =
        (MediaQuery.sizeOf(context).height - viewInsets.bottom) * 0.97;

    return StorybookThemeScope(
      theme: theme,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                _StoryPreview(
                  height: availableHeight,
                  controller: controller,
                  buildComponentWidget: buildComponentWidget,
                  multipleThemeSettings: multipleThemeSettings,
                  onUpdateTheme: onUpdateTheme,
                  onUpdateAttributes: onUpdateAttributes,
                  description: description,
                  title: title,
                  nameObjectInDisplay: nameObjectInDisplay,
                  onSelectedConstructor: onUpdateSelectedConstructor,
                  updatePreviewCode: updatePreviewCode,
                  extraAttributesConfigCustom: extraAttributesConfigCustom,
                  changeBus: _changeBus,
                  panelsConfig: panelsConfig,
                  toolPanelTheme: toolPanelTheme,
                ),
                _StoryCodeView(
                  controller: controller,
                  nameObjectInDisplay: nameObjectInDisplay,
                  updatePreviewCode: updatePreviewCode,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @protected
  @mustCallSuper
  String updatePreviewCode(
    List<AttributeModel> attributes, {
    required String selectedConstructor,
    String? newNameClass,
    int level = 0,
  }) {
    final attributesString = attributes
        .where((e) {
          final constructor =
              e.builders.isEmpty || e.builders.contains(selectedConstructor);
          final ignoreInDisplay = e.selectedValue?.ignoreInDisplay ?? true;
          return constructor && !ignoreInDisplay;
        })
        .map((e) =>
            "\n${breakSpaceLevel(level + 1)}${e.name}: ${toStringValue(e, level)},")
        .join();
    final constructorSuffix =
        selectedConstructor.isEmpty ? '' : '.$selectedConstructor';
    final nameClass = newNameClass ?? nameObjectInDisplay;

    final att = "$attributesString${attributesString.isNotEmpty ? '\n' : ''}";
    final codeBreak = attributesString.isNotEmpty ? breakSpaceLevel(level) : '';
    return "$nameClass$constructorSuffix($att$codeBreak)";
  }

  String toStringValue(AttributeModel attribute, int level) {
    if (attribute.type.contains('String') &&
        attribute.selectedValue?.value != null) {
      return '\'${attribute.selectedValue?.textInDisplay ?? attribute.selectedValue?.value}\'';
    }
    if (attribute.variableOptionType is ObjectInObjectType) {
      return updatePreviewCode(
        (attribute.variableOptionType as ObjectInObjectType).children,
        newNameClass: attribute.selectedValue?.value.runtimeType.toString(),
        level: level + 1,
        selectedConstructor: '',
      );
    }
    return '${attribute.selectedValue?.textInDisplay ?? attribute.selectedValue?.value}';
  }

  String breakSpaceLevel(int level) {
    if (level <= 0) return '';
    return '    ' * level;
  }
}

/// Preview subtree - renders DevicePreview + buildComponentWidget
class _StoryPreview extends StatelessWidget {
  const _StoryPreview({
    required this.height,
    required this.controller,
    required this.buildComponentWidget,
    required this.multipleThemeSettings,
    required this.onUpdateTheme,
    required this.onUpdateAttributes,
    required this.description,
    required this.title,
    required this.nameObjectInDisplay,
    required this.onSelectedConstructor,
    required this.updatePreviewCode,
    required this.extraAttributesConfigCustom,
    required this.changeBus,
    required this.panelsConfig,
    required this.toolPanelTheme,
  });

  final double height;
  final StoryBookComponentController controller;
  final Widget Function(BuildContext) buildComponentWidget;
  final MultipleThemeSettings? multipleThemeSettings;
  final void Function(MultipleThemeSettings) onUpdateTheme;
  final void Function(List<AttributeModel>) onUpdateAttributes;
  final String description;
  final String title;
  final String nameObjectInDisplay;
  final void Function(String) onSelectedConstructor;
  final String Function(List<AttributeModel>,
      {required String selectedConstructor,
      String? newNameClass,
      int level}) updatePreviewCode;
  final OnBuildExtraAttributesConfigCustom? extraAttributesConfigCustom;
  final AttributeChangeBus changeBus;
  final StorybookPanelsConfig? panelsConfig;
  final StorybookToolPanelTheme? toolPanelTheme;

  @override
  Widget build(BuildContext context) {
    final effectiveToolPanelTheme =
        toolPanelTheme ?? StorybookToolPanelTheme.defaults;
    return SizedBox(
      height: height,
      child: Center(
        child: SizedBox(
          height: height,
          child: StorybookToolPanelThemeScope(
            theme: effectiveToolPanelTheme,
            child: DevicePreview(
              enabled: true,
              isToolbarVisible: true,
              panelsConfig: panelsConfig,
              toolsPanelRight: ToolsPanelModel(
                tools: const [
                  DeviceSection(),
                  AccessibilitySection(),
                  SettingsSection(),
                ],
              ),
              toolsPanelLeft: ToolsPanelModel(
                tools: [
                  ToolPanelSection(
                    title: '',
                    children: [
                      _ContentPanelBuilder(
                        controller: controller,
                        multipleThemeSettings: multipleThemeSettings,
                        onUpdateTheme: onUpdateTheme,
                        onUpdateAttributes: onUpdateAttributes,
                        description: description,
                        title: title,
                        nameObjectInDisplay: nameObjectInDisplay,
                        onSelectedConstructor: onSelectedConstructor,
                        updatePreviewCode: updatePreviewCode,
                        extraAttributesConfigCustom:
                            extraAttributesConfigCustom,
                        changeBus: changeBus,
                      ),
                    ],
                  ),
                ],
                panelWidth: 400,
              ),
              builder: (context2) => MaterialApp(
                builder: DevicePreview.appBuilder,
                theme: Theme.of(context),
                debugShowCheckedModeBanner: false,
                home: ValueListenableBuilder<StoryBookComponentProperties>(
                  valueListenable: controller,
                  builder: (context3, _, __) => buildComponentWidget(context3),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reconstrói [ContentWidget] apenas quando o construtor selecionado ou a
/// identidade/tamanho da lista de atributos mudar, evitando rebuilds do painel
/// lateral a cada edição de valor de atributo.
class _ContentPanelBuilder extends StatefulWidget {
  const _ContentPanelBuilder({
    required this.controller,
    required this.multipleThemeSettings,
    required this.onUpdateTheme,
    required this.onUpdateAttributes,
    required this.description,
    required this.title,
    required this.nameObjectInDisplay,
    required this.onSelectedConstructor,
    required this.updatePreviewCode,
    required this.extraAttributesConfigCustom,
    required this.changeBus,
  });

  final StoryBookComponentController controller;
  final MultipleThemeSettings? multipleThemeSettings;
  final void Function(MultipleThemeSettings) onUpdateTheme;
  final void Function(List<AttributeModel>) onUpdateAttributes;
  final String description;
  final String title;
  final String nameObjectInDisplay;
  final void Function(String) onSelectedConstructor;
  final String Function(List<AttributeModel>,
      {required String selectedConstructor,
      String? newNameClass,
      int level}) updatePreviewCode;
  final OnBuildExtraAttributesConfigCustom? extraAttributesConfigCustom;
  final AttributeChangeBus changeBus;

  @override
  State<_ContentPanelBuilder> createState() => _ContentPanelBuilderState();
}

class _ContentPanelBuilderState extends State<_ContentPanelBuilder> {
  late String _selectedConstructor;
  late List<AttributeModel> _attributes;
  late int _attributesLength;

  @override
  void initState() {
    super.initState();
    _syncFromController();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(_ContentPanelBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      _syncFromController();
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _syncFromController() {
    _selectedConstructor = widget.controller.selectedConstructor ?? '';
    _attributes = widget.controller.attributes;
    _attributesLength = _attributes.length;
  }

  void _onControllerChanged() {
    final nextConstructor = widget.controller.selectedConstructor ?? '';
    final nextAttributes = widget.controller.attributes;
    if (nextConstructor != _selectedConstructor ||
        !identical(nextAttributes, _attributes) ||
        nextAttributes.length != _attributesLength) {
      setState(_syncFromController);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContentWidget(
      multipleThemeSettings: widget.multipleThemeSettings,
      onUpdateTheme: widget.onUpdateTheme,
      attributes: _attributes,
      onAttributes: (attrs, attr) => widget.onUpdateAttributes(attrs),
      description: widget.description,
      title: widget.title,
      constructor: _selectedConstructor,
      nameObjectInDisplay: widget.nameObjectInDisplay,
      onSelectedConstructor: widget.onSelectedConstructor,
      updatePreviewCode: (att) => widget.updatePreviewCode(
        att,
        selectedConstructor: _selectedConstructor,
      ),
      extraAttributesConfigCustom: widget.extraAttributesConfigCustom,
      changeBus: widget.changeBus,
    );
  }
}

/// Code view subtree - renders the generated code snippet with memoization
class _StoryCodeView extends StatefulWidget {
  const _StoryCodeView({
    required this.controller,
    required this.nameObjectInDisplay,
    required this.updatePreviewCode,
  });

  final StoryBookComponentController controller;
  final String nameObjectInDisplay;
  final String Function(List<AttributeModel>,
      {required String selectedConstructor,
      String? newNameClass,
      int level}) updatePreviewCode;

  @override
  State<_StoryCodeView> createState() => _StoryCodeViewState();
}

class _StoryCodeViewState extends State<_StoryCodeView> {
  late String _cachedCode;

  @override
  void initState() {
    super.initState();
    _cachedCode = _generateCode();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(_StoryCodeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
      _cachedCode = _generateCode();
    } else if (widget.nameObjectInDisplay != oldWidget.nameObjectInDisplay) {
      _cachedCode = _generateCode();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    final nextCode = _generateCode();
    if (nextCode != _cachedCode) {
      setState(() {
        _cachedCode = nextCode;
      });
    }
  }

  String _generateCode() {
    return widget.updatePreviewCode(
      widget.controller.attributes,
      selectedConstructor: widget.controller.selectedConstructor ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final code = _cachedCode;
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Stack(
        children: [
          Card(
            elevation: 0,
            color: Colors.grey.shade900,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Expanded(
                          child: SelectableText(
                            code,
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton(
              color: Colors.white,
              onPressed: () => Utils.copyClipboard(code),
              icon: const Icon(Icons.copy, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
