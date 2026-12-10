// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/showroom_theme_preset.dart';

const _textFieldBuildersAll = <String>[
  '',
  'cpf',
  'phone',
  'email',
  'password',
];

/// Story interativa do [TrTextField] da biblioteca `trama_ui`.
class TrTextFieldStorybook extends StatefulWidget {
  const TrTextFieldStorybook({super.key});

  @override
  Storybook<TrTextFieldStorybook> createState() => _TrTextFieldStorybookState();
}

class _TrTextFieldStorybookState extends Storybook<TrTextFieldStorybook>
    with ShowroomStorybookThemeMixin<TrTextFieldStorybook> {
  T? _knob<T>(String name) => getWhereAttribut(name) as T?;

  @override
  late final List<AttributeModel> attributes = [
    StorybookAttributeFactories.factoryAttributeModelString(
      name: 'label',
      selectedValue: 'Nome completo',
      canBeNull: true,
      builders: _textFieldBuildersAll,
    ),
    StorybookAttributeFactories.factoryAttributeModelString(
      name: 'hint',
      selectedValue: 'Digite aqui',
      canBeNull: true,
      builders: _textFieldBuildersAll,
    ),
    StorybookAttributeFactories.factoryAttributeModelString(
      name: 'error',
      selectedValue: null,
      canBeNull: true,
      builders: _textFieldBuildersAll,
    ),
    AttributeModel(
      name: 'clearable',
      type: 'bool',
      selectedValue: VariableOption(value: false),
      builders: _textFieldBuildersAll,
    ),
    AttributeModel(
      name: 'enabled',
      type: 'bool',
      selectedValue: VariableOption(value: true),
      builders: _textFieldBuildersAll,
    ),
  ];

  @override
  String get description =>
      'Campo de entrada de texto tematizado da Trama UI com rótulo, dica, '
      'mensagem de erro, botão de limpeza e factories para CPF, telefone, '
      'e-mail e senha.';

  @override
  String get nameObjectInDisplay => 'TrTextField';

  @override
  String get title => 'TrTextField';

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom => null;

  Widget _buildField() {
    final labelText = _knob<String>('label');
    final hintText = _knob<String>('hint');
    final errorText = _knob<String>('error');
    final clearable = _knob<bool>('clearable') ?? false;
    final enabled = _knob<bool>('enabled') ?? true;

    final labelWidget =
        (labelText != null && labelText.isNotEmpty) ? Text(labelText) : null;
    final errorWidget =
        (errorText != null && errorText.isNotEmpty) ? Text(errorText) : null;
    final effectiveHint =
        (hintText != null && hintText.isNotEmpty) ? hintText : null;

    switch (selectedConstructor) {
      case 'cpf':
        return TrTextField.cpf(
          key: const ValueKey('tr_text_field_cpf'),
          label: labelWidget,
          hint: effectiveHint,
          error: errorWidget,
          clearable: clearable,
          enabled: enabled,
        );
      case 'phone':
        return TrTextField.phone(
          key: const ValueKey('tr_text_field_phone'),
          label: labelWidget,
          hint: effectiveHint,
          error: errorWidget,
          clearable: clearable,
          enabled: enabled,
        );
      case 'email':
        return TrTextField.email(
          key: const ValueKey('tr_text_field_email'),
          label: labelWidget,
          hint: effectiveHint,
          error: errorWidget,
          clearable: clearable,
          enabled: enabled,
        );
      case 'password':
        return TrTextField.password(
          key: const ValueKey('tr_text_field_password'),
          label: labelWidget,
          hint: effectiveHint,
          error: errorWidget,
          clearable: clearable,
          enabled: enabled,
        );
      default:
        return TrTextField(
          key: const ValueKey('tr_text_field_default'),
          label: labelWidget,
          hint: effectiveHint,
          error: errorWidget,
          clearable: clearable,
          enabled: enabled,
        );
    }
  }

  @override
  Widget buildComponentWidget(BuildContext context) {
    final canvasColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: canvasColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: _buildField(),
          ),
        ),
      ),
    );
  }
}
