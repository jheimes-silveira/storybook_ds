import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/showroom_theme_preset.dart';
import 'showroom_story_shared.dart';

const _textFieldBuildersAll = <String>[
  '',
  'cpf',
  'phone',
  'email',
  'password',
];

enum TrTextFieldPresentationContext {
  accountForm(
    label: 'Cadastro',
    caption: 'Campo isolado em formulário de dados pessoais.',
  ),
  inlineFilter(
    label: 'Filtro',
    caption: 'Busca ou filtro compacto no topo de uma lista.',
  ),
  settingsSection(
    label: 'Configurações',
    caption: 'Entrada dentro de seção de preferências.',
  ),
  standalone(
    label: 'Isolado',
    caption: 'Campo sem chrome adicional.',
  );

  const TrTextFieldPresentationContext({
    required this.label,
    required this.caption,
  });

  final String label;
  final String caption;
}

/// Story interativa do [TrTextField] da biblioteca `trama_ui`.
class TrTextFieldStorybook extends StatefulWidget {
  const TrTextFieldStorybook({super.key});

  @override
  Storybook<TrTextFieldStorybook> createState() => _TrTextFieldStorybookState();
}

class _TrTextFieldStorybookState extends Storybook<TrTextFieldStorybook>
    with ShowroomStorybookThemeMixin<TrTextFieldStorybook> {
  final ValueNotifier<TrTextFieldPresentationContext> _presentationContext =
      ValueNotifier<TrTextFieldPresentationContext>(
    TrTextFieldPresentationContext.accountForm,
  );

  T? _knob<T>(String name) => getWhereAttribut(name) as T?;

  @override
  void dispose() {
    _presentationContext.dispose();
    super.dispose();
  }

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
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom =>
      (context) => showroomBuildQuickPresetsPanel(
            context: context,
            subtitle: 'Factories brasileiras e estados de erro comuns.',
            presets: [
              (
                title: 'CPF',
                onApply: () {
                  selectedConstructor = 'cpf';
                  showroomSetStoryAttribute(
                    attributes,
                    name: 'label',
                    value: 'CPF',
                  );
                  showroomSetStoryAttribute(attributes,
                      name: 'error', value: null);
                  _presentationContext.value =
                      TrTextFieldPresentationContext.accountForm;
                  onUpdateAttributes(attributes);
                  setState(() {});
                },
              ),
              (
                title: 'Com erro',
                onApply: () {
                  selectedConstructor = '';
                  showroomSetStoryAttribute(
                    attributes,
                    name: 'error',
                    value: 'Campo obrigatório',
                  );
                  _presentationContext.value =
                      TrTextFieldPresentationContext.settingsSection;
                  onUpdateAttributes(attributes);
                  setState(() {});
                },
              ),
            ],
          );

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

  Widget _buildStage(
    BuildContext context,
    TrTextFieldPresentationContext scenario,
    Widget field,
  ) {
    final colors = TrTheme.of(context).colors;

    switch (scenario) {
      case TrTextFieldPresentationContext.accountForm:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Informações básicas',
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            field,
          ],
        );
      case TrTextFieldPresentationContext.inlineFilter:
        return Row(children: [Expanded(child: field)]);
      case TrTextFieldPresentationContext.settingsSection:
        return field;
      case TrTextFieldPresentationContext.standalone:
        return field;
    }
  }

  @override
  Widget buildComponentWidget(BuildContext context) {
    final field = _buildField();

    return showroomBuildPresentationScaffold(
      context: context,
      presentationContext: _presentationContext,
      scenarios: [
        for (final scenario in TrTextFieldPresentationContext.values)
          (value: scenario, label: scenario.label),
      ],
      captionFor: (scenario) =>
          (scenario as TrTextFieldPresentationContext).caption,
      stageBuilder: (ctx, scenario) => _buildStage(
        ctx,
        scenario as TrTextFieldPresentationContext,
        field,
      ),
    );
  }
}
