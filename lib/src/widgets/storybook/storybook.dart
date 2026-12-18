// ignore: deprecated_member_use
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:storybook_ds/src/l10n/storybook_strings.dart';
import 'package:storybook_ds/src/device_preview/device_preview.dart';
import 'package:storybook_ds/src/device_preview/model/tools_panel_model.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/left_panel_rail_actions.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/right_panel_rail_actions.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/accessibility.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/device.dart';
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
import '../content_widget.dart';

import 'storybook_component/storybook_component.dart';
import 'storybook_generated_code_view.dart';
import 'storybook_tab_chrome.dart';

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

  /// Cor do canvas do device preview (área atrás do dispositivo).
  ///
  /// Se null, usa [StorybookToolPanelTheme.backgroundColor] quando definido,
  /// senão [ThemeData.scaffoldBackgroundColor] do tema do app.
  Color? get previewBackgroundColor => null;

  /// Flag de inicialização: registra as estratégias padrão do
  /// [AttributeEditorRegistry] apenas uma vez por processo.
  static bool _strategiesRegistered = false;

  /// Barramento de mudanças **desta instância** de `Storybook`.
  /// Usado para que `onUpdateAttributes` saiba se há mudanças
  /// pendentes sem chamar `setState(() {})` cegamente. Cada
  /// `Storybook` possui a sua própria instância — não é singleton.
  final AttributeChangeBus _changeBus = AttributeChangeBus();
  late final _LeftRailRefresh _leftRailRefresh = _LeftRailRefresh();
  bool _splitCodeBesidePreview = false;
  final ValueNotifier<bool> _splitCodeListenable = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    controller.addListener(_syncLeftRailFromController);
    // Garante (uma única vez no processo) que as estratégias padrão
    // estão registradas no [AttributeEditorRegistry].
    if (!_strategiesRegistered) {
      _strategiesRegistered = true;
      registerStandardAttributeStrategies(AttributeEditorRegistry.instance);
    }
  }

  @override
  void dispose() {
    _splitCodeListenable.dispose();
    controller.removeListener(_syncLeftRailFromController);
    _leftRailRefresh.dispose();
    if (_ownsInternalController) {
      internalController?.dispose();
    }
    super.dispose();
  }

  void _syncLeftRailFromController() {
    _leftRailRefresh.maybeNotify(_leftPanelRailInput());
  }

  LeftPanelRailInput _leftPanelRailInput() {
    final props = controller.value;
    return LeftPanelRailInput(
      attributes: props.attributes,
      selectedConstructor: props.selectedConstructor ?? '',
      changeBus: _changeBus,
      onAttributes: (attrs, attr) => onUpdateAttributes(attrs),
      multipleThemeSettings: multipleThemeSettings,
      hasExtra: extraAttributesConfigCustom != null,
    );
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
    final theme = StorybookTheme.resolve(context, override: storybookTheme);
    final panels = panelsConfig ?? const StorybookPanelsConfig();
    return StorybookThemeScope(
      theme: theme,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: StorybookTabChrome(
            splitCodeBesidePreview: _splitCodeBesidePreview,
            onSplitCodeBesidePreviewChanged: (enabled) {
              _splitCodeListenable.value = enabled;
              setState(() => _splitCodeBesidePreview = enabled);
            },
            preview: _StoryPreview(
              splitCodeListenable: _splitCodeListenable,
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
              panelsConfig: panels,
              toolPanelTheme: toolPanelTheme,
              previewBackgroundColor: previewBackgroundColor,
              leftRailRefresh: _leftRailRefresh,
              leftPanelRailInput: _leftPanelRailInput,
            ),
            codeView: _StoryCodeView(
              controller: controller,
              nameObjectInDisplay: nameObjectInDisplay,
              updatePreviewCode: updatePreviewCode,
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
    required this.splitCodeListenable,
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
    required this.previewBackgroundColor,
    required this.leftRailRefresh,
    required this.leftPanelRailInput,
  });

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
  final Color? previewBackgroundColor;
  final _LeftRailRefresh leftRailRefresh;
  final LeftPanelRailInput Function() leftPanelRailInput;
  final ValueListenable<bool> splitCodeListenable;

  @override
  Widget build(BuildContext context) {
    final effectiveToolPanelTheme =
        toolPanelTheme ?? StorybookToolPanelTheme.defaults;
    final leftPanelWidth = panelsConfig?.leftPanelPreferredWidth ?? 360.0;

    final toolsPanelRightDevice = ToolsPanelModel(
      appBarTitle: StorybookStrings.devicePanelTitle(context),
      tools: const [
        DeviceSection(),
        AccessibilitySection(),
      ],
      railActionsBuilder: (ctx) => buildRightPanelRailActions(
        ctx,
        const RightPanelRailSections(),
      ),
    );

    final toolsPanelRightSplitCode = ToolsPanelModel(
      appBarTitle: StorybookStrings.generatedCodePanelTitle(context),
      tools: [
        GeneratedCodeSidePanelSliver(
          controller: controller,
          nameObjectInDisplay: nameObjectInDisplay,
          updatePreviewCode: updatePreviewCode,
        ),
      ],
    );

    Widget preview = StorybookToolPanelThemeScope(
      theme: effectiveToolPanelTheme,
      child: DevicePreview(
        key: const ValueKey('storybook-device-preview'),
        enabled: true,
        isToolbarVisible: true,
        splitCodeListenable: splitCodeListenable,
        panelsConfig: panelsConfig,
        backgroundColor: previewBackgroundColor,
        toolsPanelRight: toolsPanelRightDevice,
        toolsPanelRightSplitCode: toolsPanelRightSplitCode,
        toolsPanelLeft: ToolsPanelModel(
          appBarTitle: StorybookStrings.attributesPanelTitle(context),
          tools: [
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
              extraAttributesConfigCustom: extraAttributesConfigCustom,
              changeBus: changeBus,
            ),
          ],
          panelWidth: leftPanelWidth,
          railListenable: leftRailRefresh,
          railActionsBuilder: (ctx) => buildLeftPanelRailActions(
            ctx,
            leftPanelRailInput(),
          ),
        ),
        builder: (context2) => MaterialApp(
          useInheritedMediaQuery: true,
          builder: DevicePreview.appBuilder,
          theme: Theme.of(context),
          debugShowCheckedModeBanner: false,
          localizationsDelegates: [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('pt', 'BR'),
            Locale('en'),
          ],
          home: ValueListenableBuilder<StoryBookComponentProperties>(
            valueListenable: controller,
            builder: (context3, _, __) => RepaintBoundary(
              child: buildComponentWidget(context3),
            ),
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        return SizedBox(
          height: height,
          child: Center(child: SizedBox(height: height, child: preview)),
        );
      },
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
      asPanelSlivers: true,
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

/// Aba dedicada ao código gerado (tela cheia).
class _StoryCodeView extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: RepaintBoundary(
          child: StorybookGeneratedCodeView(
            key: const ValueKey('story-code-view'),
            controller: controller,
            nameObjectInDisplay: nameObjectInDisplay,
            updatePreviewCode: updatePreviewCode,
          ),
        ),
      ),
    );
  }
}

/// Atualiza o rail colapsado esquerdo apenas quando rótulos/estado visível mudam.
class _LeftRailRefresh extends ChangeNotifier {
  int? _fingerprint;

  void maybeNotify(LeftPanelRailInput input) {
    final next = computeLeftPanelRailFingerprint(input);
    if (next == _fingerprint) return;
    _fingerprint = next;
    notifyListeners();
  }
}
