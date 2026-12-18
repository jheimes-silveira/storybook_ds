import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/src/models/multiple_theme_settings.dart';
import 'package:storybook_ds/src/theme/storybook_spacing.dart';
import 'package:storybook_ds/src/utils/typedef_storybook.dart';
import 'package:storybook_ds/src/widgets/attributes_variant/attributes_variant_widget.dart';

import '../models/model/attribute_model.dart';
import 'attributes_theme_widget.dart';
import 'attributes_variant/strategies/attribute_change_bus.dart';
import 'custom_chip_selected.dart';

/// Constants for spacing and layout
class _ContentWidgetConstants {
  static const double topMargin = StorybookSpacing.lg;
  static const double horizontalMargin = StorybookSpacing.md;
  static const double titleTopPadding = StorybookSpacing.lg;
  static const double buildersTopPadding = StorybookSpacing.md;
  static const double extraAttributesSpacing = StorybookSpacing.sm;
  static const double descriptionMaxWidth = 560.0;
}

class ContentWidget extends StatefulWidget {
  final String title;
  final String description;
  final String? constructor;
  final String nameObjectInDisplay;
  final List<AttributeModel> attributes;
  final MultipleThemeSettings? multipleThemeSettings;

  final void Function(
    MultipleThemeSettings multipleThemeSettings,
  )? onUpdateTheme;

  final Function(
    List<AttributeModel> attributes,
    AttributeModel currentAtribute,
  )? onAttributes;

  final Function(String constructor) onSelectedConstructor;
  final String Function(List<AttributeModel> attributes) updatePreviewCode;
  final OnBuildExtraAttributesConfigCustom? extraAttributesConfigCustom;

  /// Barramento de mudanças da `Storybook` dona deste widget, usado
  /// para reatividade em tempo real no device preview.
  final AttributeChangeBus changeBus;

  /// Quando true, retorna [SliverMainAxisGroup] para o [CustomScrollView] do painel.
  final bool asPanelSlivers;

  const ContentWidget({
    super.key,
    required this.title,
    required this.description,
    required this.attributes,
    required this.nameObjectInDisplay,
    required this.onSelectedConstructor,
    required this.updatePreviewCode,
    required this.changeBus,
    this.onAttributes,
    this.constructor,
    this.multipleThemeSettings,
    this.onUpdateTheme,
    this.extraAttributesConfigCustom,
    this.asPanelSlivers = false,
  });

  @override
  State<ContentWidget> createState() => _ContentWidgetState();
}

class _ContentWidgetState extends State<ContentWidget> {
  late List<String> _cachedBuilders;
  late int _lastAttributesLength;

  @override
  void initState() {
    super.initState();
    _cachedBuilders = _extractUniqueBuilders(widget.attributes);
    _lastAttributesLength = widget.attributes.length;
  }

  @override
  void didUpdateWidget(ContentWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.attributes, oldWidget.attributes) ||
        widget.attributes.length != _lastAttributesLength) {
      _cachedBuilders = _extractUniqueBuilders(widget.attributes);
      _lastAttributesLength = widget.attributes.length;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.asPanelSlivers) {
      return _buildPanelSlivers(context);
    }

    final hasAncestralScrollable = Scrollable.maybeOf(context) != null;

    final content = Container(
      margin: const EdgeInsets.only(
        left: _ContentWidgetConstants.horizontalMargin,
        right: _ContentWidgetConstants.horizontalMargin,
        top: _ContentWidgetConstants.topMargin,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _buildTitle(context),
          _buildDescription(context),
          _buildBuilders(context, _cachedBuilders, widget.attributes),
          if (widget.extraAttributesConfigCustom != null) ...[
            const SizedBox(
              height: _ContentWidgetConstants.extraAttributesSpacing,
            ),
            KeyedSubtree(
              key: const Key('content-extra'),
              child: widget.extraAttributesConfigCustom!(context),
            ),
          ],
          _buildAttributesTheme(widget.multipleThemeSettings),
          _buildAttributesVariant(widget.attributes),
        ],
      ),
    );

    if (hasAncestralScrollable) {
      return content;
    }

    return SingleChildScrollView(child: content);
  }

  Widget _buildPanelSlivers(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.only(
              left: _ContentWidgetConstants.horizontalMargin,
              right: _ContentWidgetConstants.horizontalMargin,
              top: _ContentWidgetConstants.topMargin,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitle(context),
                _buildDescription(context),
                _buildBuilders(context, _cachedBuilders, widget.attributes),
                if (widget.extraAttributesConfigCustom != null) ...[
                  const SizedBox(
                    height: _ContentWidgetConstants.extraAttributesSpacing,
                  ),
                  KeyedSubtree(
                    key: const Key('content-extra'),
                    child: widget.extraAttributesConfigCustom!(context),
                  ),
                ],
                _buildAttributesTheme(widget.multipleThemeSettings),
              ],
            ),
          ),
        ),
        AttributesVariantSliverList(
          key: const ValueKey('attributes-variant'),
          attributes: widget.attributes,
          onAttributes: widget.onAttributes,
          constructor: widget.constructor,
          title: '',
          changeBus: widget.changeBus,
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }

  /// Builds the description widget.
  Widget _buildDescription(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: _ContentWidgetConstants.titleTopPadding,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: _ContentWidgetConstants.descriptionMaxWidth,
        ),
        child: SelectableText(
          widget.description,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }

  /// Builds the title widget.
  Widget _buildTitle(BuildContext context) {
    return Text(
      widget.title,
      style: Theme.of(context).textTheme.headlineSmall,
    );
  }

  /// Builds the constructors selection widget.
  Widget _buildBuilders(
    BuildContext context,
    List<String> builders,
    List<AttributeModel> attributes,
  ) {
    return Builders(
      builders: builders,
      attributes: attributes,
      initConstructor: widget.constructor,
      onAttributes: widget.onAttributes,
      onSelectedConstructor: widget.onSelectedConstructor,
    );
  }

  /// Extracts unique builders from attributes list.
  /// RN-03: Memoizado em [_cachedBuilders].
  List<String> _extractUniqueBuilders(List<AttributeModel> attributes) {
    final builders = <String>{};

    for (final attribute in attributes) {
      if (attribute.builders.isNotEmpty) {
        builders.addAll(attribute.builders);
      } else {
        builders.add('');
      }
    }

    final result = builders.toList();
    if (result.contains('')) {
      result.remove('');
      result.insert(0, '');
    }

    return result;
  }

  /// Builds the attributes variant widget.
  Widget _buildAttributesVariant(List<AttributeModel> attributes) {
    return AttributesVariantWidget(
      key: const ValueKey('attributes-variant'),
      attributes: attributes,
      onAttributes: widget.onAttributes,
      constructor: widget.constructor,
      title: '',
      changeBus: widget.changeBus,
    );
  }

  /// Builds the attributes theme widget if themes are available.
  Widget _buildAttributesTheme(MultipleThemeSettings? multipleThemeSettings) {
    if (multipleThemeSettings == null ||
        multipleThemeSettings.selectableThemes.isEmpty ||
        widget.onUpdateTheme == null) {
      return const SizedBox.shrink();
    }

    return KeyedSubtree(
      key: const Key('content-themes'),
      child: AttributesThemeWidget(
        themeSettings: multipleThemeSettings,
        onUpdateTheme: widget.onUpdateTheme!,
      ),
    );
  }
}

class Builders extends StatefulWidget {
  const Builders({
    super.key,
    required this.builders,
    required this.initConstructor,
    required this.onAttributes,
    required this.attributes,
    required this.onSelectedConstructor,
  });

  final List<String> builders;
  final String? initConstructor;
  final Function(
          List<AttributeModel> attributes, AttributeModel currentAtribute)?
      onAttributes;
  final List<AttributeModel> attributes;
  final Function(String constructor) onSelectedConstructor;

  @override
  State<Builders> createState() => _BuildersState();
}

class _BuildersState extends State<Builders> {
  late String? _constructor;
  bool _defaultConstructorScheduled = false;

  @override
  void initState() {
    super.initState();
    _constructor = widget.initConstructor;
    _scheduleDefaultConstructorIfNeeded();
  }

  @override
  void didUpdateWidget(Builders oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initConstructor != oldWidget.initConstructor) {
      _constructor = widget.initConstructor;
    }
    if (oldWidget.builders.isEmpty &&
        widget.builders.isNotEmpty &&
        widget.initConstructor == null) {
      _defaultConstructorScheduled = false;
    }
    _scheduleDefaultConstructorIfNeeded();
  }

  /// Evita agendar em todo [build]: uma vez por ciclo de vida (ou quando surgem builders).
  void _scheduleDefaultConstructorIfNeeded() {
    if (_defaultConstructorScheduled) return;
    if (widget.builders.isEmpty || widget.initConstructor != null) return;

    _defaultConstructorScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.initConstructor != null) return;
      widget.onSelectedConstructor(widget.builders.first);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const Key('content-constructors'),
      padding: const EdgeInsets.only(
        top: _ContentWidgetConstants.buildersTopPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Construtores',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: _ContentWidgetConstants.buildersTopPadding),
          Wrap(
            alignment: WrapAlignment.start,
            crossAxisAlignment: WrapCrossAlignment.start,
            spacing: 8,
            runAlignment: WrapAlignment.start,
            runSpacing: 8,
            children: widget.builders
                .map(
                  (e2) => CustomChipSelected(
                    key: ValueKey('ctor-$e2'),
                    label: e2.isEmpty ? 'default' : e2,
                    selected: _constructor == e2,
                    onTap: () => _handleConstructorTap(e2),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  /// Handles constructor chip tap.
  ///
  /// Atualiza o estado local e propaga a seleção para o `Storybook`
  /// via [onSelectedConstructor]. A reconstrução do device preview
  /// decorrente da troca de construtor é responsabilidade do
  /// `Storybook.onUpdateSelectedConstructor` (não usamos o bus aqui
  /// porque uma troca de construtor **não** é uma mudança de valor
  /// de atributo — apenas uma reconfiguração de quais atributos
  /// são editáveis).
  void _handleConstructorTap(String constructor) {
    if (_constructor == constructor) return;
    setState(() {
      _constructor = constructor;
    });
    widget.onSelectedConstructor(constructor);
  }
}
