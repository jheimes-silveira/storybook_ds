import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/showroom_theme_preset.dart';
import 'showroom_story_shared.dart';

enum TrStepIndicatorPresentationContext {
  checkout(
    label: 'Checkout',
    caption: 'Fluxo de pagamento em etapas curtas e sequenciais.',
  ),
  onboarding(
    label: 'Onboarding',
    caption: 'Configuração inicial guiada por passos nomeados.',
  ),
  formWizard(
    label: 'Assistente',
    caption: 'Formulário longo dividido em seções navegáveis.',
  ),
  standalone(
    label: 'Isolado',
    caption: 'Indicador sem chrome adicional.',
  );

  const TrStepIndicatorPresentationContext({
    required this.label,
    required this.caption,
  });

  final String label;
  final String caption;
}

class _StepQuickPreset {
  const _StepQuickPreset({
    required this.title,
    required this.totalSteps,
    required this.currentStep,
    required this.useLabels,
    required this.context,
  });

  final String title;
  final int totalSteps;
  final int currentStep;
  final bool useLabels;
  final TrStepIndicatorPresentationContext context;
}

const _stepQuickPresets = <_StepQuickPreset>[
  _StepQuickPreset(
    title: 'Pagamento',
    totalSteps: 4,
    currentStep: 2,
    useLabels: true,
    context: TrStepIndicatorPresentationContext.checkout,
  ),
  _StepQuickPreset(
    title: 'Primeiro acesso',
    totalSteps: 3,
    currentStep: 0,
    useLabels: true,
    context: TrStepIndicatorPresentationContext.onboarding,
  ),
  _StepQuickPreset(
    title: 'Etapa final',
    totalSteps: 5,
    currentStep: 4,
    useLabels: false,
    context: TrStepIndicatorPresentationContext.formWizard,
  ),
];

/// Story interativa do [TrStepIndicator] da biblioteca `trama_ui`.
class TrStepIndicatorStorybook extends StatefulWidget {
  const TrStepIndicatorStorybook({super.key});

  @override
  Storybook<TrStepIndicatorStorybook> createState() =>
      _TrStepIndicatorStorybookState();
}

class _TrStepIndicatorStorybookState extends Storybook<TrStepIndicatorStorybook>
    with ShowroomStorybookThemeMixin<TrStepIndicatorStorybook> {
  final ValueNotifier<TrStepIndicatorPresentationContext> _presentationContext =
      ValueNotifier<TrStepIndicatorPresentationContext>(
    TrStepIndicatorPresentationContext.checkout,
  );

  T? _knob<T>(String name) => getWhereAttribut(name) as T?;

  @override
  void dispose() {
    _presentationContext.dispose();
    super.dispose();
  }

  @override
  late final List<AttributeModel> attributes = [
    AttributeModel.rangeIntInterval(
      name: 'totalSteps',
      begin: 2,
      end: 6,
      selectedValue: 4,
    ),
    AttributeModel.rangeIntInterval(
      name: 'currentStep',
      begin: 0,
      end: 5,
      selectedValue: 1,
    ),
    AttributeModel(
      name: 'showLabels',
      type: 'bool',
      selectedValue: VariableOption(value: true),
    ),
  ];

  @override
  String get description =>
      'Indicador horizontal de progresso por etapas com rótulos opcionais.';

  @override
  String get nameObjectInDisplay => 'TrStepIndicator';

  @override
  String get title => 'TrStepIndicator';

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom =>
      (context) => showroomBuildQuickPresetsPanel(
            context: context,
            subtitle: 'Cenários típicos de checkout, onboarding e assistentes.',
            presets: [
              for (final preset in _stepQuickPresets)
                (
                  title: preset.title,
                  onApply: () => _applyQuickPreset(preset),
                ),
            ],
          );

  void _applyQuickPreset(_StepQuickPreset preset) {
    showroomSetStoryAttribute(
      attributes,
      name: 'totalSteps',
      value: preset.totalSteps,
    );
    showroomSetStoryAttribute(
      attributes,
      name: 'currentStep',
      value: preset.currentStep,
    );
    showroomSetStoryAttribute(
      attributes,
      name: 'showLabels',
      value: preset.useLabels,
    );
    _presentationContext.value = preset.context;
    onUpdateAttributes(attributes);
    setState(() {});
  }

  List<String>? _labelsForContext(TrStepIndicatorPresentationContext context) {
    final showLabels = _knob<bool>('showLabels') ?? true;
    if (!showLabels) return null;

    switch (context) {
      case TrStepIndicatorPresentationContext.checkout:
        return const ['Carrinho', 'Entrega', 'Pagamento', 'Confirmação'];
      case TrStepIndicatorPresentationContext.onboarding:
        return const ['Perfil', 'Preferências', 'Conclusão'];
      case TrStepIndicatorPresentationContext.formWizard:
        return const ['Dados', 'Endereço', 'Revisão', 'Envio', 'Pronto'];
      case TrStepIndicatorPresentationContext.standalone:
        return const ['1', '2', '3', '4'];
    }
  }

  TrStepIndicator _buildIndicator(TrStepIndicatorPresentationContext context) {
    final totalSteps = _knob<int>('totalSteps') ?? 4;
    final currentStep =
        (_knob<int>('currentStep') ?? 0).clamp(0, totalSteps - 1);
    final labels = _labelsForContext(context);

    return TrStepIndicator(
      totalSteps: totalSteps,
      currentStep: currentStep,
      labels: labels != null && labels.length >= totalSteps
          ? labels.sublist(0, totalSteps)
          : null,
      onStepTapped: (index) {
        showroomSetStoryAttribute(attributes,
            name: 'currentStep', value: index);
        onUpdateAttributes(attributes);
        setState(() {});
      },
    );
  }

  Widget _buildStage(
    BuildContext context,
    TrStepIndicatorPresentationContext scenario,
    TrStepIndicator indicator,
  ) {
    final colors = TrTheme.of(context).colors;

    if (scenario == TrStepIndicatorPresentationContext.standalone) {
      return indicator;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            switch (scenario) {
              TrStepIndicatorPresentationContext.checkout => 'Finalizar compra',
              TrStepIndicatorPresentationContext.onboarding =>
                'Bem-vindo ao workspace',
              TrStepIndicatorPresentationContext.formWizard =>
                'Cadastro de fornecedor',
              TrStepIndicatorPresentationContext.standalone => '',
            },
            style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          indicator,
        ],
      ),
    );
  }

  @override
  Widget buildComponentWidget(BuildContext context) {
    return showroomBuildPresentationScaffold(
      context: context,
      presentationContext: _presentationContext,
      scenarios: [
        for (final scenario in TrStepIndicatorPresentationContext.values)
          (value: scenario, label: scenario.label),
      ],
      captionFor: (scenario) =>
          (scenario as TrStepIndicatorPresentationContext).caption,
      stageBuilder: (ctx, scenario) {
        final s = scenario as TrStepIndicatorPresentationContext;
        return _buildStage(ctx, s, _buildIndicator(s));
      },
    );
  }
}
