// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../storybook_ds.dart';
import 'attribute_variant.dart';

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
    final activeConstructor = widget.constructor ?? '';
    _filteredAttributes = widget.attributes
        .where(
          (e) => e.builders.isEmpty || e.builders.contains(activeConstructor),
        )
        .toList();
    _lastAttributesLength = widget.attributes.length;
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
          Padding(
            key: ValueKey(attribute.name),
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              decoration: borderDecoration,
              child: AttributeVariant(
                key: ValueKey('attribute-variant-${attribute.name}'),
                attribute: attribute,
                attributes: widget.attributes,
                onAttributes: widget.onAttributes,
                constructor: widget.constructor,
                changeBus: widget.changeBus,
              ),
            ),
          ),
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
