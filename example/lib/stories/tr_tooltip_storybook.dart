import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/showroom_theme_preset.dart';
import 'showroom_story_shared.dart';

enum TrTooltipPresentationContext {
  formField(
    label: 'Campo',
    caption: 'Dica contextual ao lado de um rótulo de formulário.',
  ),
  toolbarAction(
    label: 'Toolbar',
    caption: 'Explica o significado de um ícone em barra de ferramentas.',
  ),
  denseList(
    label: 'Lista',
    caption: 'Ajuda rápida em itens compactos sem poluir o layout.',
  ),
  standalone(
    label: 'Isolado',
    caption: 'Visualização focada do tooltip ancorado.',
  );

  const TrTooltipPresentationContext({
    required this.label,
    required this.caption,
  });

  final String label;
  final String caption;
}

class _TooltipQuickPreset {
  const _TooltipQuickPreset({
    required this.title,
    required this.tip,
    required this.enableHover,
    required this.context,
  });

  final String title;
  final String tip;
  final bool enableHover;
  final TrTooltipPresentationContext context;
}

const _tooltipQuickPresets = <_TooltipQuickPreset>[
  _TooltipQuickPreset(
    title: 'Ajuda do campo',
    tip: 'Use o CNPJ cadastrado na Receita Federal.',
    enableHover: true,
    context: TrTooltipPresentationContext.formField,
  ),
  _TooltipQuickPreset(
    title: 'Ação crítica',
    tip: 'Remove o item permanentemente.',
    enableHover: true,
    context: TrTooltipPresentationContext.toolbarAction,
  ),
  _TooltipQuickPreset(
    title: 'Somente toque',
    tip: 'Toque longo também revela a dica.',
    enableHover: false,
    context: TrTooltipPresentationContext.denseList,
  ),
];

/// Story interativa do [TrTooltip] da biblioteca `trama_ui`.
class TrTooltipStorybook extends StatefulWidget {
  const TrTooltipStorybook({super.key});

  @override
  Storybook<TrTooltipStorybook> createState() => _TrTooltipStorybookState();
}

class _TrTooltipStorybookState extends Storybook<TrTooltipStorybook>
    with ShowroomStorybookThemeMixin<TrTooltipStorybook> {
  final ValueNotifier<TrTooltipPresentationContext> _presentationContext =
      ValueNotifier<TrTooltipPresentationContext>(
    TrTooltipPresentationContext.formField,
  );

  T? _knob<T>(String name) => getWhereAttribut(name) as T?;

  @override
  void dispose() {
    _presentationContext.dispose();
    super.dispose();
  }

  @override
  late final List<AttributeModel> attributes = [
    AttributeModel.string(
      name: 'tip',
      selectedValue: 'Informação complementar para o usuário.',
      description: 'Texto exibido no balão do tooltip.',
    ),
    AttributeModel(
      name: 'enableHover',
      type: 'bool',
      selectedValue: VariableOption(value: true),
    ),
    AttributeModel(
      name: 'enableLongPress',
      type: 'bool',
      selectedValue: VariableOption(value: true),
    ),
  ];

  @override
  String get description =>
      'Balão contextual ancorado com suporte a hover e toque longo.';

  @override
  String get nameObjectInDisplay => 'TrTooltip';

  @override
  String get title => 'TrTooltip';

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom =>
      (context) => showroomBuildQuickPresetsPanel(
            context: context,
            subtitle: 'Presets para formulários, toolbars e listas densas.',
            presets: [
              for (final preset in _tooltipQuickPresets)
                (
                  title: preset.title,
                  onApply: () => _applyQuickPreset(preset),
                ),
            ],
          );

  void _applyQuickPreset(_TooltipQuickPreset preset) {
    showroomSetStoryAttribute(attributes, name: 'tip', value: preset.tip);
    showroomSetStoryAttribute(
      attributes,
      name: 'enableHover',
      value: preset.enableHover,
    );
    _presentationContext.value = preset.context;
    onUpdateAttributes(attributes);
    setState(() {});
  }

  TrTooltip _buildTooltip(BuildContext context, Widget child) {
    final tipText = _knob<String>('tip') ?? '';
    final enableHover = _knob<bool>('enableHover') ?? true;
    final enableLongPress = _knob<bool>('enableLongPress') ?? true;

    return TrTooltip(
      enableHover: enableHover,
      enableLongPress: enableLongPress,
      tip: Text(tipText.isEmpty ? ' ' : tipText),
      child: child,
    );
  }

  Widget _buildStage(
    BuildContext context,
    TrTooltipPresentationContext scenario,
  ) {
    final colors = TrTheme.of(context).colors;

    switch (scenario) {
      case TrTooltipPresentationContext.formField:
        return _buildTooltip(
          context,
          Row(
            children: [
              Text(
                'CNPJ da empresa',
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.info_outline, size: 18, color: colors.primary),
            ],
          ),
        );
      case TrTooltipPresentationContext.toolbarAction:
        return _buildTooltip(
          context,
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.delete_outline, color: colors.error),
          ),
        );
      case TrTooltipPresentationContext.denseList:
        return _buildTooltip(
          context,
          ListTile(
            dense: true,
            title: Text('Sincronização automática',
                style: TextStyle(color: colors.onSurface)),
            trailing: Icon(Icons.help_outline, color: colors.onSurfaceVariant),
          ),
        );
      case TrTooltipPresentationContext.standalone:
        return _buildTooltip(
          context,
          TrButton(
            label: 'Passe o mouse ou toque longo',
            onPressed: () {},
          ),
        );
    }
  }

  @override
  Widget buildComponentWidget(BuildContext context) {
    return showroomBuildPresentationScaffold(
      context: context,
      presentationContext: _presentationContext,
      scenarios: [
        for (final scenario in TrTooltipPresentationContext.values)
          (value: scenario, label: scenario.label),
      ],
      captionFor: (scenario) =>
          (scenario as TrTooltipPresentationContext).caption,
      stageBuilder: (ctx, scenario) => _buildStage(
        ctx,
        scenario as TrTooltipPresentationContext,
      ),
    );
  }
}
