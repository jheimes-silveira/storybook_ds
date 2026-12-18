import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/showroom_theme_preset.dart';
import 'showroom_story_shared.dart';

enum TrIconButtonIconOption {
  search,
  favorite,
  settings,
  close,
}

enum TrIconButtonPresentationContext {
  appBarAction(
    label: 'Barra superior',
    caption: 'Ação secundária ao lado do título em telas administrativas.',
  ),
  listTrailing(
    label: 'Lista',
    caption: 'Ação rápida alinhada à direita de um item de lista.',
  ),
  inlineToolbar(
    label: 'Toolbar',
    caption: 'Conjunto de ações compactas em uma barra de ferramentas.',
  ),
  standalone(
    label: 'Isolado',
    caption: 'Visualização focada do botão de ícone.',
  );

  const TrIconButtonPresentationContext({
    required this.label,
    required this.caption,
  });

  final String label;
  final String caption;
}

class _IconQuickPreset {
  const _IconQuickPreset({
    required this.title,
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.context,
  });

  final String title;
  final TrIconButtonIconOption icon;
  final String tooltip;
  final bool enabled;
  final TrIconButtonPresentationContext context;
}

const _iconQuickPresets = <_IconQuickPreset>[
  _IconQuickPreset(
    title: 'Buscar',
    icon: TrIconButtonIconOption.search,
    tooltip: 'Buscar projetos',
    enabled: true,
    context: TrIconButtonPresentationContext.appBarAction,
  ),
  _IconQuickPreset(
    title: 'Favorito',
    icon: TrIconButtonIconOption.favorite,
    tooltip: 'Salvar nos favoritos',
    enabled: true,
    context: TrIconButtonPresentationContext.listTrailing,
  ),
  _IconQuickPreset(
    title: 'Desabilitado',
    icon: TrIconButtonIconOption.settings,
    tooltip: 'Configurações indisponíveis',
    enabled: false,
    context: TrIconButtonPresentationContext.inlineToolbar,
  ),
];

TrIconData _iconDataFor(TrIconButtonIconOption option) {
  switch (option) {
    case TrIconButtonIconOption.search:
      return TrIcons.search;
    case TrIconButtonIconOption.favorite:
      return TrIcons.favorite;
    case TrIconButtonIconOption.settings:
      return TrIcons.gear;
    case TrIconButtonIconOption.close:
      return TrIcons.close;
  }
}

/// Story interativa do [TrIconButton] da biblioteca `trama_ui`.
class TrIconButtonStorybook extends StatefulWidget {
  const TrIconButtonStorybook({super.key});

  @override
  Storybook<TrIconButtonStorybook> createState() =>
      _TrIconButtonStorybookState();
}

class _TrIconButtonStorybookState extends Storybook<TrIconButtonStorybook>
    with ShowroomStorybookThemeMixin<TrIconButtonStorybook> {
  final ValueNotifier<TrIconButtonPresentationContext> _presentationContext =
      ValueNotifier<TrIconButtonPresentationContext>(
    TrIconButtonPresentationContext.appBarAction,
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
      name: 'icon',
      selectedValue: TrIconButtonIconOption.search,
      values: TrIconButtonIconOption.values,
    ),
    AttributeModel.string(
      name: 'tooltip',
      selectedValue: 'Buscar na biblioteca',
      canBeNull: true,
    ),
    AttributeModel(
      name: 'enabled',
      type: 'bool',
      selectedValue: VariableOption(value: true),
    ),
  ];

  @override
  String get description =>
      'Botão de ícone tematizado com alvo de toque acessível e rótulo opcional.';

  @override
  String get nameObjectInDisplay => 'TrIconButton';

  @override
  String get title => 'TrIconButton';

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom =>
      (context) => showroomBuildQuickPresetsPanel(
            context: context,
            subtitle: 'Combinações usadas em barras, listas e toolbars.',
            presets: [
              for (final preset in _iconQuickPresets)
                (
                  title: preset.title,
                  onApply: () => _applyQuickPreset(preset),
                ),
            ],
          );

  void _applyQuickPreset(_IconQuickPreset preset) {
    showroomSetStoryAttribute(attributes, name: 'icon', value: preset.icon);
    showroomSetStoryAttribute(attributes,
        name: 'tooltip', value: preset.tooltip);
    showroomSetStoryAttribute(attributes,
        name: 'enabled', value: preset.enabled);
    _presentationContext.value = preset.context;
    onUpdateAttributes(attributes);
    setState(() {});
  }

  TrIconButton _buildIconButton() {
    final iconOption =
        _knob<TrIconButtonIconOption>('icon') ?? TrIconButtonIconOption.search;
    final tooltip = _knob<String>('tooltip');
    final enabled = _knob<bool>('enabled') ?? true;

    return TrIconButton(
      onPressed: enabled ? () {} : null,
      icon: _iconDataFor(iconOption),
      tooltip: tooltip,
    );
  }

  Widget _buildStage(
    BuildContext context,
    TrIconButtonPresentationContext scenario,
    TrIconButton button,
  ) {
    final colors = TrTheme.of(context).colors;

    switch (scenario) {
      case TrIconButtonPresentationContext.appBarAction:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Projetos ativos',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              button,
            ],
          ),
        );
      case TrIconButtonPresentationContext.listTrailing:
        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: ListTile(
            title: Text(
              'Relatório mensal',
              style: TextStyle(color: colors.onSurface),
            ),
            subtitle: Text(
              'Atualizado há 2 horas',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            trailing: button,
          ),
        );
      case TrIconButtonPresentationContext.inlineToolbar:
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Ferramentas',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 8),
              button,
            ],
          ),
        );
      case TrIconButtonPresentationContext.standalone:
        return Center(child: button);
    }
  }

  @override
  Widget buildComponentWidget(BuildContext context) {
    final button = _buildIconButton();

    return showroomBuildPresentationScaffold(
      context: context,
      presentationContext: _presentationContext,
      scenarios: [
        for (final scenario in TrIconButtonPresentationContext.values)
          (value: scenario, label: scenario.label),
      ],
      captionFor: (scenario) =>
          (scenario as TrIconButtonPresentationContext).caption,
      stageBuilder: (ctx, scenario) => _buildStage(
        ctx,
        scenario as TrIconButtonPresentationContext,
        button,
      ),
    );
  }
}
