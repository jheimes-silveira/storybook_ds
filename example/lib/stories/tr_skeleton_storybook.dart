import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/showroom_theme_preset.dart';
import 'showroom_story_shared.dart';

enum TrSkeletonPresentationContext {
  listRow(
    label: 'Lista',
    caption: 'Placeholder de carregamento em linhas de listagem.',
  ),
  summaryCard(
    label: 'Card',
    caption: 'Esqueleto enquanto métricas e título ainda não chegaram.',
  ),
  profileHeader(
    label: 'Perfil',
    caption: 'Avatar e linhas de texto em estado de carregamento.',
  ),
  standalone(
    label: 'Isolado',
    caption: 'Bloco único com shimmer ativo.',
  );

  const TrSkeletonPresentationContext({
    required this.label,
    required this.caption,
  });

  final String label;
  final String caption;
}

class _SkeletonQuickPreset {
  const _SkeletonQuickPreset({
    required this.title,
    required this.enabled,
    required this.context,
  });

  final String title;
  final bool enabled;
  final TrSkeletonPresentationContext context;
}

const _skeletonQuickPresets = <_SkeletonQuickPreset>[
  _SkeletonQuickPreset(
    title: 'Carregando lista',
    enabled: true,
    context: TrSkeletonPresentationContext.listRow,
  ),
  _SkeletonQuickPreset(
    title: 'Conteúdo pronto',
    enabled: false,
    context: TrSkeletonPresentationContext.summaryCard,
  ),
  _SkeletonQuickPreset(
    title: 'Perfil',
    enabled: true,
    context: TrSkeletonPresentationContext.profileHeader,
  ),
];

/// Story interativa do [TrSkeleton] da biblioteca `trama_ui`.
class TrSkeletonStorybook extends StatefulWidget {
  const TrSkeletonStorybook({super.key});

  @override
  Storybook<TrSkeletonStorybook> createState() => _TrSkeletonStorybookState();
}

class _TrSkeletonStorybookState extends Storybook<TrSkeletonStorybook>
    with ShowroomStorybookThemeMixin<TrSkeletonStorybook> {
  final ValueNotifier<TrSkeletonPresentationContext> _presentationContext =
      ValueNotifier<TrSkeletonPresentationContext>(
    TrSkeletonPresentationContext.listRow,
  );

  T? _knob<T>(String name) => getWhereAttribut(name) as T?;

  @override
  void dispose() {
    _presentationContext.dispose();
    super.dispose();
  }

  @override
  late final List<AttributeModel> attributes = [
    AttributeModel(
      name: 'enabled',
      type: 'bool',
      selectedValue: VariableOption(value: true),
    ),
  ];

  @override
  String get description =>
      'Efeito shimmer leve para estados de carregamento usando tokens do tema.';

  @override
  String get nameObjectInDisplay => 'TrSkeleton';

  @override
  String get title => 'TrSkeleton';

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom =>
      (context) => showroomBuildQuickPresetsPanel(
            context: context,
            subtitle: 'Alterna entre carregamento ativo e conteúdo revelado.',
            presets: [
              for (final preset in _skeletonQuickPresets)
                (
                  title: preset.title,
                  onApply: () => _applyQuickPreset(preset),
                ),
            ],
          );

  void _applyQuickPreset(_SkeletonQuickPreset preset) {
    showroomSetStoryAttribute(attributes,
        name: 'enabled', value: preset.enabled);
    _presentationContext.value = preset.context;
    onUpdateAttributes(attributes);
    setState(() {});
  }

  Widget _skeletonChild(TrSkeletonPresentationContext scenario) {
    switch (scenario) {
      case TrSkeletonPresentationContext.listRow:
        return const Row(
          children: [
            CircleAvatar(radius: 20),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 12, width: double.infinity),
                  SizedBox(height: 8, width: 160),
                ],
              ),
            ),
          ],
        );
      case TrSkeletonPresentationContext.summaryCard:
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 14, width: 120),
            SizedBox(height: 10),
            SizedBox(height: 28, width: double.infinity),
            SizedBox(height: 8),
            SizedBox(height: 12, width: 200),
          ],
        );
      case TrSkeletonPresentationContext.profileHeader:
        return const Row(
          children: [
            CircleAvatar(radius: 28),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 14, width: 180),
                  SizedBox(height: 8),
                  SizedBox(height: 10, width: 120),
                ],
              ),
            ),
          ],
        );
      case TrSkeletonPresentationContext.standalone:
        return const SizedBox(height: 72, width: double.infinity);
    }
  }

  TrSkeleton _buildSkeleton(TrSkeletonPresentationContext scenario) {
    final enabled = _knob<bool>('enabled') ?? true;
    return TrSkeleton(
      enabled: enabled,
      child: _skeletonChild(scenario),
    );
  }

  Widget _buildStage(
    BuildContext context,
    TrSkeletonPresentationContext scenario,
    TrSkeleton skeleton,
  ) {
    final colors = TrTheme.of(context).colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: skeleton,
    );
  }

  @override
  Widget buildComponentWidget(BuildContext context) {
    return showroomBuildPresentationScaffold(
      context: context,
      presentationContext: _presentationContext,
      scenarios: [
        for (final ctx in TrSkeletonPresentationContext.values)
          (value: ctx, label: ctx.label),
      ],
      captionFor: (s) => (s as TrSkeletonPresentationContext).caption,
      stageBuilder: (ctx, s) {
        final scenario = s as TrSkeletonPresentationContext;
        return _buildStage(ctx, scenario, _buildSkeleton(scenario));
      },
    );
  }
}
