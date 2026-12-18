import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/showroom_theme_preset.dart';
import 'showroom_story_shared.dart';

const _trCardBuildersAll = <String>['', 'raw'];

enum TrCardPresentationContext {
  dashboardTile(
    label: 'Dashboard',
    caption: 'Métrica resumida em grade de painéis.',
  ),
  settingsPanel(
    label: 'Configurações',
    caption: 'Bloco de preferências com título e subtítulo.',
  ),
  selectableRow(
    label: 'Lista',
    caption: 'Card clicável em uma listagem de opções.',
  ),
  standalone(
    label: 'Isolado',
    caption: 'Card sem contexto adicional.',
  );

  const TrCardPresentationContext({
    required this.label,
    required this.caption,
  });

  final String label;
  final String caption;
}

const _trCardDefaultOnly = <String>[''];

/// Story do componente [TrCard] da biblioteca `trama_ui`.
class TrCardStorybook extends StatefulWidget {
  const TrCardStorybook({super.key});

  @override
  Storybook<TrCardStorybook> createState() => _TrCardStorybookState();
}

class _TrCardStorybookState extends Storybook<TrCardStorybook>
    with ShowroomStorybookThemeMixin<TrCardStorybook> {
  final ValueNotifier<TrCardPresentationContext> _presentationContext =
      ValueNotifier<TrCardPresentationContext>(
    TrCardPresentationContext.dashboardTile,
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
      name: 'title',
      selectedValue: 'Resumo da conta',
      required: true,
      builders: _trCardDefaultOnly,
    ),
    StorybookAttributeFactories.factoryAttributeModelString(
      name: 'subtitle',
      selectedValue: 'Saldo atualizado e movimentações recentes',
      canBeNull: true,
      builders: _trCardDefaultOnly,
    ),
    AttributeModel.rangeDoubleInterval(
      name: 'elevation',
      begin: 0,
      end: 8,
      canBeNull: true,
      selectedValue: null,
      builders: _trCardBuildersAll,
    ),
    AttributeModel(
      name: 'onTap',
      type: 'Function()?',
      selectedValue: VariableOption(value: '(){}'),
      builders: _trCardBuildersAll,
    ),
  ];

  @override
  String get description =>
      'Contêiner de superfície da trama_ui que agrupa título, subtítulo, conteúdo e ação de toque opcional.';

  @override
  String get nameObjectInDisplay => 'TrCard';

  @override
  String get title => 'TrCard';

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom =>
      (context) => showroomBuildQuickPresetsPanel(
            context: context,
            subtitle: 'Cartões comuns em painéis e listas clicáveis.',
            presets: [
              (
                title: 'Métrica',
                onApply: () {
                  selectedConstructor = '';
                  showroomSetStoryAttribute(
                    attributes,
                    name: 'title',
                    value: 'Receita do mês',
                  );
                  showroomSetStoryAttribute(
                    attributes,
                    name: 'subtitle',
                    value: 'Comparado ao mês anterior',
                  );
                  _presentationContext.value =
                      TrCardPresentationContext.dashboardTile;
                  onUpdateAttributes(attributes);
                  setState(() {});
                },
              ),
              (
                title: 'Clicável',
                onApply: () {
                  selectedConstructor = '';
                  showroomSetStoryAttribute(
                    attributes,
                    name: 'onTap',
                    value: '(){}',
                  );
                  _presentationContext.value =
                      TrCardPresentationContext.selectableRow;
                  onUpdateAttributes(attributes);
                  setState(() {});
                },
              ),
            ],
          );

  TrCard _buildDefaultCard() {
    final titleText = _knob<String>('title') ?? '';
    final subtitleText = _knob<String>('subtitle');
    final elevation = _knob<double>('elevation');
    final onTap = _knob<dynamic>('onTap') != null ? () {} : null;

    return TrCard(
      title: Text(titleText),
      subtitle: (subtitleText != null && subtitleText.isNotEmpty)
          ? Text(subtitleText)
          : null,
      elevation: elevation,
      onTap: onTap,
    );
  }

  TrCard _buildRawCard() {
    final elevation = _knob<double>('elevation');
    final onTap = _knob<dynamic>('onTap') != null ? () {} : null;

    return TrCard.raw(
      elevation: elevation,
      onTap: onTap,
      child: const Text('Conteúdo livre em TrCard.raw'),
    );
  }

  Widget _buildStage(BuildContext context, TrCard card) {
    return switch (_presentationContext.value) {
      TrCardPresentationContext.dashboardTile ||
      TrCardPresentationContext.settingsPanel ||
      TrCardPresentationContext.selectableRow ||
      TrCardPresentationContext.standalone =>
        card,
    };
  }

  @override
  Widget buildComponentWidget(BuildContext context) {
    final card =
        selectedConstructor == 'raw' ? _buildRawCard() : _buildDefaultCard();

    return showroomBuildPresentationScaffold(
      context: context,
      presentationContext: _presentationContext,
      scenarios: [
        for (final scenario in TrCardPresentationContext.values)
          (value: scenario, label: scenario.label),
      ],
      captionFor: (scenario) => (scenario as TrCardPresentationContext).caption,
      stageBuilder: (ctx, _) => _buildStage(ctx, card),
    );
  }
}
