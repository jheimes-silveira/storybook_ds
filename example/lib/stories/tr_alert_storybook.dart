import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/showroom_theme_preset.dart';
import 'showroom_story_shared.dart';

const _trAlertBuildersAll = <String>['', 'success', 'warning', 'destructive'];

enum TrAlertPresentationContext {
  pageTop(
    label: 'Topo da página',
    caption: 'Banner fixo abaixo do cabeçalho principal.',
  ),
  formSection(
    label: 'Formulário',
    caption: 'Feedback contextual dentro de uma seção editável.',
  ),
  cardInset(
    label: 'Dentro do card',
    caption: 'Alerta embutido em um painel de resumo.',
  ),
  standalone(
    label: 'Isolado',
    caption: 'Visualização focada do alerta.',
  );

  const TrAlertPresentationContext({
    required this.label,
    required this.caption,
  });

  final String label;
  final String caption;
}

const _trAlertDefaultOnly = <String>[''];

/// Story do componente [TrAlert] da biblioteca `trama_ui`.
class TrAlertStorybook extends StatefulWidget {
  const TrAlertStorybook({super.key});

  @override
  Storybook<TrAlertStorybook> createState() => _TrAlertStorybookState();
}

class _TrAlertStorybookState extends Storybook<TrAlertStorybook>
    with ShowroomStorybookThemeMixin<TrAlertStorybook> {
  final ValueNotifier<TrAlertPresentationContext> _presentationContext =
      ValueNotifier<TrAlertPresentationContext>(
    TrAlertPresentationContext.pageTop,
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
      selectedValue: 'Atualização disponível',
      required: true,
      builders: _trAlertBuildersAll,
    ),
    StorybookAttributeFactories.factoryAttributeModelString(
      name: 'subtitle',
      selectedValue: 'Uma nova versão está pronta para instalação.',
      canBeNull: true,
      builders: _trAlertBuildersAll,
    ),
    AttributeModel.enumType(
      name: 'variant',
      selectedValue: TrAlertVariant.default_,
      values: TrAlertVariant.values,
      builders: _trAlertDefaultOnly,
    ),
  ];

  @override
  String get description =>
      'Banner de feedback contextual da trama_ui com variantes semânticas e suporte a acessibilidade.';

  @override
  String get nameObjectInDisplay => 'TrAlert';

  @override
  String get title => 'TrAlert';

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom =>
      (context) => showroomBuildQuickPresetsPanel(
            context: context,
            subtitle: 'Combina título, subtítulo e construtor semântico.',
            presets: [
              (
                title: 'Sucesso',
                onApply: () {
                  selectedConstructor = 'success';
                  showroomSetStoryAttribute(
                    attributes,
                    name: 'title',
                    value: 'Pagamento confirmado',
                  );
                  _presentationContext.value =
                      TrAlertPresentationContext.pageTop;
                  onUpdateAttributes(attributes);
                  setState(() {});
                },
              ),
              (
                title: 'Aviso',
                onApply: () {
                  selectedConstructor = 'warning';
                  showroomSetStoryAttribute(
                    attributes,
                    name: 'title',
                    value: 'Verifique os dados',
                  );
                  _presentationContext.value =
                      TrAlertPresentationContext.formSection;
                  onUpdateAttributes(attributes);
                  setState(() {});
                },
              ),
              (
                title: 'Erro',
                onApply: () {
                  selectedConstructor = 'destructive';
                  showroomSetStoryAttribute(
                    attributes,
                    name: 'title',
                    value: 'Falha ao sincronizar',
                  );
                  _presentationContext.value =
                      TrAlertPresentationContext.cardInset;
                  onUpdateAttributes(attributes);
                  setState(() {});
                },
              ),
            ],
          );

  TrAlert _buildAlert() {
    final titleText = _knob<String>('title') ?? '';
    final subtitleText = _knob<String>('subtitle');
    final subtitleWidget = (subtitleText != null && subtitleText.isNotEmpty)
        ? Text(subtitleText)
        : null;

    switch (selectedConstructor) {
      case 'success':
        return TrAlert.success(
          title: Text(titleText),
          subtitle: subtitleWidget,
        );
      case 'warning':
        return TrAlert.warning(
          title: Text(titleText),
          subtitle: subtitleWidget,
        );
      case 'destructive':
        return TrAlert.destructive(
          title: Text(titleText),
          subtitle: subtitleWidget,
        );
      default:
        return TrAlert(
          title: Text(titleText),
          subtitle: subtitleWidget,
          variant: _knob<TrAlertVariant>('variant') ?? TrAlertVariant.default_,
        );
    }
  }

  Widget _buildStage(
    BuildContext context,
    TrAlertPresentationContext scenario,
    TrAlert alert,
  ) {
    final colors = TrTheme.of(context).colors;

    switch (scenario) {
      case TrAlertPresentationContext.pageTop:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            alert,
            const SizedBox(height: 12),
            Text(
              'Conteúdo da página continua abaixo do aviso.',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
          ],
        );
      case TrAlertPresentationContext.formSection:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Dados fiscais',
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            alert,
          ],
        );
      case TrAlertPresentationContext.cardInset:
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: alert,
        );
      case TrAlertPresentationContext.standalone:
        return alert;
    }
  }

  @override
  Widget buildComponentWidget(BuildContext context) {
    final alert = _buildAlert();

    return showroomBuildPresentationScaffold(
      context: context,
      presentationContext: _presentationContext,
      scenarios: [
        for (final scenario in TrAlertPresentationContext.values)
          (value: scenario, label: scenario.label),
      ],
      captionFor: (scenario) =>
          (scenario as TrAlertPresentationContext).caption,
      stageBuilder: (ctx, scenario) => _buildStage(
        ctx,
        scenario as TrAlertPresentationContext,
        alert,
      ),
    );
  }
}
