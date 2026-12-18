import 'package:material_ui/material_ui.dart';

import '../../../storybook_ds.dart';
import 'attribute_variant.dart';

/// Filtra atributos visíveis para o construtor ativo.
List<AttributeModel> filterAttributesForConstructor(
  List<AttributeModel> attributes,
  String? constructor,
) {
  final activeConstructor = constructor ?? '';
  return attributes
      .where(
        (e) => e.builders.isEmpty || e.builders.contains(activeConstructor),
      )
      .toList();
}

class AttributesVariantWidget extends StatefulWidget {
  final List<AttributeModel> attributes;
  final bool enabledBorder;
  final String? title;
  final Function(
    List<AttributeModel> attributes,
    AttributeModel attribute,
  )? onAttributes;
  final String? constructor;

  /// Barramento de mudanças da `Storybook` dona deste widget, propagado
  /// para cada [AttributeVariant] para reatividade em tempo real.
  final AttributeChangeBus changeBus;

  const AttributesVariantWidget({
    super.key,
    required this.attributes,
    required this.onAttributes,
    required this.changeBus,
    this.enabledBorder = true,
    this.title,
    this.constructor,
  });

  @override
  State<AttributesVariantWidget> createState() =>
      _AttributesVariantWidgetState();
}

class _AttributesVariantWidgetState extends State<AttributesVariantWidget> {
  late List<AttributeModel> _filteredAttributes;
  late int _lastAttributesLength;

  @override
  void initState() {
    super.initState();
    _rebuildFilteredAttributes();
  }

  @override
  void didUpdateWidget(AttributesVariantWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.constructor != oldWidget.constructor ||
        !identical(widget.attributes, oldWidget.attributes) ||
        widget.attributes.length != _lastAttributesLength) {
      _rebuildFilteredAttributes();
    }
  }

  void _rebuildFilteredAttributes() {
    _filteredAttributes = filterAttributesForConstructor(
      widget.attributes,
      widget.constructor,
    );
    _lastAttributesLength = widget.attributes.length;
  }

  Widget _buildAttributeTile(
    AttributeModel attribute,
    BoxDecoration? borderDecoration,
  ) {
    return Padding(
      key: ValueKey(attribute.name),
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        decoration: borderDecoration,
        child: AttributeVariant(
          key: Key('attribute-variant-${attribute.name}'),
          attribute: attribute,
          attributes: widget.attributes,
          onAttributes: widget.onAttributes,
          constructor: widget.constructor,
          changeBus: widget.changeBus,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = StorybookThemeScope.of(context);
    final borderDecoration = widget.enabledBorder
        ? BoxDecoration(
            borderRadius: theme.panelBorderRadius,
            border: Border.all(
              width: theme.panelBorderWidth,
              color: theme.panelBorderColor,
            ),
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.title != null) _buildTitle(context, widget.title!),
        for (final attribute in _filteredAttributes)
          _buildAttributeTile(attribute, borderDecoration),
        const SizedBox(height: 16),
      ],
    );
  }

  /// Builds the title widget.
  Widget _buildTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }
}

/// Lista de atributos como [SliverList] no [CustomScrollView] do painel.
class AttributesVariantSliverList extends StatefulWidget {
  const AttributesVariantSliverList({
    super.key,
    required this.attributes,
    required this.onAttributes,
    required this.changeBus,
    this.enabledBorder = true,
    this.title,
    this.constructor,
  });

  final List<AttributeModel> attributes;
  final bool enabledBorder;
  final String? title;
  final Function(
    List<AttributeModel> attributes,
    AttributeModel attribute,
  )? onAttributes;
  final String? constructor;
  final AttributeChangeBus changeBus;

  @override
  State<AttributesVariantSliverList> createState() =>
      _AttributesVariantSliverListState();
}

class _AttributesVariantSliverListState
    extends State<AttributesVariantSliverList> {
  late List<AttributeModel> _filteredAttributes;
  late int _lastAttributesLength;

  @override
  void initState() {
    super.initState();
    _rebuildFilteredAttributes();
  }

  @override
  void didUpdateWidget(AttributesVariantSliverList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.constructor != oldWidget.constructor ||
        !identical(widget.attributes, oldWidget.attributes) ||
        widget.attributes.length != _lastAttributesLength) {
      _rebuildFilteredAttributes();
    }
  }

  void _rebuildFilteredAttributes() {
    _filteredAttributes = filterAttributesForConstructor(
      widget.attributes,
      widget.constructor,
    );
    _lastAttributesLength = widget.attributes.length;
  }

  BoxDecoration? _borderDecoration(BuildContext context) {
    if (!widget.enabledBorder) return null;
    final theme = StorybookThemeScope.of(context);
    return BoxDecoration(
      borderRadius: theme.panelBorderRadius,
      border: Border.all(
        width: theme.panelBorderWidth,
        color: theme.panelBorderColor,
      ),
    );
  }

  Widget _buildAttributeTile(
    AttributeModel attribute,
    BoxDecoration? borderDecoration,
  ) {
    return Padding(
      key: ValueKey(attribute.name),
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        decoration: borderDecoration,
        child: AttributeVariant(
          key: Key('attribute-variant-${attribute.name}'),
          attribute: attribute,
          attributes: widget.attributes,
          onAttributes: widget.onAttributes,
          constructor: widget.constructor,
          changeBus: widget.changeBus,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final borderDecoration = _borderDecoration(context);
    final count = _filteredAttributes.length;

    final attributeSliver = SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => _buildAttributeTile(
          _filteredAttributes[index],
          borderDecoration,
        ),
        childCount: count,
      ),
    );

    if (widget.title == null) {
      return attributeSliver;
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 16),
            child: Text(
              widget.title!,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        attributeSliver,
      ],
    );
  }
}
