import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/showroom_theme_preset.dart';
import 'showroom_story_shared.dart';

const _buttonBuildersAll = <String>['', 'icon'];

enum TrButtonPresentationContext {
  formActions(
    label: 'Formulário',
    caption: 'Ações primária e secundária ao final de um formulário.',
  ),
  dialogActions(
    label: 'Diálogo',
    caption: 'Confirmação ou cancelamento em modal.',
  ),
  emptyState(
    label: 'Estado vazio',
    caption: 'CTA principal quando não há conteúdo na tela.',
  ),
  standalone(
    label: 'Isolado',
    caption: 'Visualização focada do botão.',
  );

  const TrButtonPresentationContext({
    required this.label,
    required this.caption,
  });

  final String label;
  final String caption;
}

class _ButtonQuickPreset {
  const _ButtonQuickPreset({
    required this.title,
    required this.variant,
    required this.label,
    required this.isLoading,
    required this.enabled,
    required this.context,
  });

  final String title;
  final TrButtonVariant variant;
  final String label;
  final bool isLoading;
  final bool enabled;
  final TrButtonPresentationContext context;
}

const _buttonQuickPresets = <_ButtonQuickPreset>[
  _ButtonQuickPreset(
    title: 'Salvar',
    variant: TrButtonVariant.primary,
    label: 'Salvar alterações',
    isLoading: false,
    enabled: true,
    context: TrButtonPresentationContext.formActions,
  ),
  _ButtonQuickPreset(
    title: 'Carregando',
    variant: TrButtonVariant.primary,
    label: 'Processando',
    isLoading: true,
    enabled: true,
    context: TrButtonPresentationContext.formActions,
  ),
  _ButtonQuickPreset(
    title: 'Excluir',
    variant: TrButtonVariant.destructive,
    label: 'Excluir projeto',
    isLoading: false,
    enabled: true,
    context: TrButtonPresentationContext.dialogActions,
  ),
  _ButtonQuickPreset(
    title: 'CTA vazio',
    variant: TrButtonVariant.secondary,
    label: 'Criar primeiro item',
    isLoading: false,
    enabled: true,
    context: TrButtonPresentationContext.emptyState,
  ),
];

/// Story interativa do [TrButton] da biblioteca `trama_ui`.
class TrButtonStorybook extends StatefulWidget {
  const TrButtonStorybook({super.key});

  @override
  Storybook<TrButtonStorybook> createState() => _TrButtonStorybookState();
}

class _TrButtonStorybookState extends Storybook<TrButtonStorybook>
    with ShowroomStorybookThemeMixin<TrButtonStorybook> {
  final ValueNotifier<TrButtonPresentationContext> _presentationContext =
      ValueNotifier<TrButtonPresentationContext>(
    TrButtonPresentationContext.formActions,
  );

  T? _knob<T>(String name) => getWhereAttribut(name) as T?;

  @override
  void dispose() {
    _presentationContext.dispose();
    super.dispose();
  }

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
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom =>
      (context) => showroomBuildQuickPresetsPanel(
            context: context,
            subtitle: 'Estados comuns em formulários, diálogos e telas vazias.',
            presets: [
              for (final preset in _buttonQuickPresets)
                (
                  title: preset.title,
                  onApply: () => _applyQuickPreset(preset),
                ),
            ],
          );

  void _applyQuickPreset(_ButtonQuickPreset preset) {
    selectedConstructor = '';
    showroomSetStoryAttribute(attributes,
        name: 'variant', value: preset.variant);
    showroomSetStoryAttribute(attributes, name: 'label', value: preset.label);
    showroomSetStoryAttribute(attributes,
        name: 'isLoading', value: preset.isLoading);
    showroomSetStoryAttribute(attributes,
        name: 'enabled', value: preset.enabled);
    _presentationContext.value = preset.context;
    onUpdateAttributes(attributes);
    setState(() {});
  }

  Widget _buildButton() {
    final variant =
        _knob<TrButtonVariant>('variant') ?? TrButtonVariant.primary;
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

  Widget _buildStage(
    BuildContext context,
    TrButtonPresentationContext scenario,
    Widget button,
  ) {
    final colors = TrTheme.of(context).colors;

    switch (scenario) {
      case TrButtonPresentationContext.formActions:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Dados da organização',
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Align(alignment: Alignment.centerRight, child: button),
          ],
        );
      case TrButtonPresentationContext.dialogActions:
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(onPressed: () {}, child: const Text('Cancelar')),
            const SizedBox(width: 8),
            button,
          ],
        );
      case TrButtonPresentationContext.emptyState:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined,
                size: 40, color: colors.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(
              'Nenhum projeto cadastrado',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            button,
          ],
        );
      case TrButtonPresentationContext.standalone:
        return Center(child: button);
    }
  }

  @override
  Widget buildComponentWidget(BuildContext context) {
    final button = _buildButton();

    return showroomBuildPresentationScaffold(
      context: context,
      presentationContext: _presentationContext,
      scenarios: [
        for (final scenario in TrButtonPresentationContext.values)
          (value: scenario, label: scenario.label),
      ],
      captionFor: (scenario) =>
          (scenario as TrButtonPresentationContext).caption,
      stageBuilder: (ctx, scenario) => _buildStage(
        ctx,
        scenario as TrButtonPresentationContext,
        button,
      ),
    );
  }
}
