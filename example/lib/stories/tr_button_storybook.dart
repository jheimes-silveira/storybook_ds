// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/showroom_theme_preset.dart';

const _buttonBuildersAll = <String>['', 'icon'];

/// Story interativa do [TrButton] da biblioteca `trama_ui`.
class TrButtonStorybook extends StatefulWidget {
  const TrButtonStorybook({super.key});

  @override
  Storybook<TrButtonStorybook> createState() => _TrButtonStorybookState();
}

class _TrButtonStorybookState extends Storybook<TrButtonStorybook>
    with ShowroomStorybookThemeMixin<TrButtonStorybook> {
  T? _knob<T>(String name) => getWhereAttribut(name) as T?;

  @override
  late final List<AttributeModel> attributes = [
    AttributeModel.enumType(
      name: 'variant',
      selectedValue: TrButtonVariant.primary,
      values: TrButtonVariant.values,
      builders: _buttonBuildersAll,
    ),
    StorybookAttributeFactories.factoryAttributeModelString(
      name: 'label',
      selectedValue: 'Salvar alterações',
      required: true,
      builders: _buttonBuildersAll,
    ),
    AttributeModel(
      name: 'isLoading',
      type: 'bool',
      selectedValue: VariableOption(value: false),
      builders: _buttonBuildersAll,
    ),
    AttributeModel(
      name: 'enabled',
      type: 'bool',
      selectedValue: VariableOption(value: true),
      builders: _buttonBuildersAll,
    ),
  ];

  @override
  String get description =>
      'Botão interativo da Trama UI com variantes semânticas, estado de '
      'carregamento, bloqueio e construtor compacto com ícone (.icon).';

  @override
  String get nameObjectInDisplay => 'TrButton';

  @override
  String get title => 'TrButton';

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom => null;

  Widget _buildButton() {
    final variant = _knob<TrButtonVariant>('variant') ?? TrButtonVariant.primary;
    final label = _knob<String>('label') ?? '';
    final isLoading = _knob<bool>('isLoading') ?? false;
    final enabled = _knob<bool>('enabled') ?? true;

    if (selectedConstructor == 'icon') {
      return TrButton.icon(
        variant: variant,
        isLoading: isLoading,
        enabled: enabled,
        onPressed: () {},
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(label),
            ],
          ],
        ),
      );
    }

    return TrButton(
      label: label,
      variant: variant,
      isLoading: isLoading,
      enabled: enabled,
      onPressed: () {},
    );
  }

  @override
  Widget buildComponentWidget(BuildContext context) {
    final canvasColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: canvasColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _buildButton(),
        ),
      ),
    );
  }
}
