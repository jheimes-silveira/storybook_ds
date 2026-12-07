import 'package:flutter/material.dart';
import 'package:storybook_ds/storybook_ds.dart';

// -----------------------------------------------------------------------------
// EXEMPLO DE REFERÊNCIA AGNÓSTICO DE DESIGN SYSTEM (padrão `create-new-storybook-ds`)
//
// Substitua `SampleStatusBadge` / `SampleBadgeVariant` / `SampleBadgeStyle`
// pelo componente real do projeto host e substitua `Theme.of(context)` pelos
// tokens do Design System do projeto quando existir `ThemeExtension` própria.
// -----------------------------------------------------------------------------

const _badgeBuildersAll = <String>['', 'secondary', 'destructive', 'outline'];
const _badgeDefaultOnly = <String>[''];

/// Indicador visual exibido no slot `leading`.
enum SampleBadgeLeadingOption {
  none,
  statusDot,
  check,
  warning,
  bolt,
  lock,
  tag,
}

/// Indicador visual exibido no slot `trailing`.
enum SampleBadgeTrailingOption {
  none,
  close,
  arrow,
  verified,
  info,
}

/// Presets realistas de sobrescrita de estilo.
enum SampleBadgeStylePreset {
  inherited,
  success,
  warning,
  compact,
  squared,
}

/// Contextos reais de apresentação no preview.
enum SampleBadgePresentationContext {
  subscriptionCard(
    label: 'Card de assinatura',
    caption: 'Cabeçalho de card destacando o status atual da conta.',
  ),
  listItem(
    label: 'Item de lista',
    caption: 'Linha de listagem com metadados e status alinhado à direita.',
  ),
  profileHeader(
    label: 'Perfil / plano',
    caption: 'Selo inline ao lado do nome do usuário ou workspace.',
  ),
  standalone(
    label: 'Isolado',
    caption: 'Visualização focada do componente sem elementos ao redor.',
  );

  const SampleBadgePresentationContext({
    required this.label,
    required this.caption,
  });

  final String label;
  final String caption;
}

class _BadgeQuickPreset {
  const _BadgeQuickPreset({
    required this.title,
    required this.label,
    required this.variant,
    required this.leading,
    required this.trailing,
    required this.stylePreset,
    required this.semanticsLabel,
    required this.context,
  });

  final String title;
  final String label;
  final SampleBadgeVariant variant;
  final SampleBadgeLeadingOption leading;
  final SampleBadgeTrailingOption trailing;
  final SampleBadgeStylePreset stylePreset;
  final String semanticsLabel;
  final SampleBadgePresentationContext context;
}

const _quickPresets = <_BadgeQuickPreset>[
  _BadgeQuickPreset(
    title: 'Assinatura ativa',
    label: 'Ativo',
    variant: SampleBadgeVariant.primary,
    leading: SampleBadgeLeadingOption.statusDot,
    trailing: SampleBadgeTrailingOption.none,
    stylePreset: SampleBadgeStylePreset.success,
    semanticsLabel: 'Status da assinatura: Ativo',
    context: SampleBadgePresentationContext.subscriptionCard,
  ),
  _BadgeQuickPreset(
    title: 'Pagamento pendente',
    label: 'Pendente',
    variant: SampleBadgeVariant.outline,
    leading: SampleBadgeLeadingOption.warning,
    trailing: SampleBadgeTrailingOption.none,
    stylePreset: SampleBadgeStylePreset.warning,
    semanticsLabel: 'Status do pagamento: Pendente',
    context: SampleBadgePresentationContext.listItem,
  ),
  _BadgeQuickPreset(
    title: 'Conta suspensa',
    label: 'Suspenso',
    variant: SampleBadgeVariant.destructive,
    leading: SampleBadgeLeadingOption.lock,
    trailing: SampleBadgeTrailingOption.none,
    stylePreset: SampleBadgeStylePreset.inherited,
    semanticsLabel: 'Conta suspensa por pendência',
    context: SampleBadgePresentationContext.subscriptionCard,
  ),
  _BadgeQuickPreset(
    title: 'Tag de filtro',
    label: 'Flutter',
    variant: SampleBadgeVariant.secondary,
    leading: SampleBadgeLeadingOption.tag,
    trailing: SampleBadgeTrailingOption.close,
    stylePreset: SampleBadgeStylePreset.squared,
    semanticsLabel: 'Filtro ativo: Flutter',
    context: SampleBadgePresentationContext.listItem,
  ),
  _BadgeQuickPreset(
    title: 'Plano PRO',
    label: 'PRO',
    variant: SampleBadgeVariant.primary,
    leading: SampleBadgeLeadingOption.bolt,
    trailing: SampleBadgeTrailingOption.none,
    stylePreset: SampleBadgeStylePreset.inherited,
    semanticsLabel: 'Plano profissional ativo',
    context: SampleBadgePresentationContext.profileHeader,
  ),
  _BadgeQuickPreset(
    title: 'Verificado',
    label: 'Verificado',
    variant: SampleBadgeVariant.outline,
    leading: SampleBadgeLeadingOption.none,
    trailing: SampleBadgeTrailingOption.verified,
    stylePreset: SampleBadgeStylePreset.inherited,
    semanticsLabel: 'Perfil verificado',
    context: SampleBadgePresentationContext.profileHeader,
  ),
];

/// Story interativa de referência usando apenas `flutter/material.dart` e
/// `storybook_ds/storybook_ds.dart`.
class SampleBadgeStorybook extends StatefulWidget {
  const SampleBadgeStorybook({super.key});

  @override
  Storybook<SampleBadgeStorybook> createState() =>
      _SampleBadgeStorybookState();
}

class _SampleBadgeStorybookState extends Storybook<SampleBadgeStorybook> {
  final ValueNotifier<SampleBadgePresentationContext> _presentationContext =
      ValueNotifier<SampleBadgePresentationContext>(
    SampleBadgePresentationContext.subscriptionCard,
  );

  @override
  void dispose() {
    _presentationContext.dispose();
    super.dispose();
  }

  T? _knob<T>(String name) => getWhereAttribut(name) as T?;

  @override
  late final List<AttributeModel> attributes = [
    AttributeModel.string(
      name: 'label',
      description: 'Texto curto exibido dentro do badge (ex.: Ativo, PRO, Novo).',
      selectedValue: 'Ativo',
      required: true,
      builders: _badgeBuildersAll,
    ),
    AttributeModel.enumType(
      name: 'variant',
      description: 'Variante semântica padrão do construtor.',
      selectedValue: SampleBadgeVariant.primary,
      values: SampleBadgeVariant.values,
      builders: _badgeDefaultOnly,
    ),
    AttributeModel.enumType(
      name: 'leading',
      description: 'Ícone ou indicador de status posicionado antes do texto.',
      selectedValue: SampleBadgeLeadingOption.statusDot,
      values: SampleBadgeLeadingOption.values,
      builders: _badgeBuildersAll,
    ),
    AttributeModel.enumType(
      name: 'trailing',
      description: 'Ícone opcional após o texto (ex.: fechar tag, seta, selo).',
      selectedValue: SampleBadgeTrailingOption.none,
      values: SampleBadgeTrailingOption.values,
      builders: _badgeBuildersAll,
    ),
    AttributeModel.enumType(
      name: 'stylePreset',
      description: 'Sobrescrita opcional de estilo (semântica, densidade ou formato).',
      selectedValue: SampleBadgeStylePreset.inherited,
      values: SampleBadgeStylePreset.values,
      builders: _badgeBuildersAll,
    ),
    AttributeModel.string(
      name: 'semanticsLabel',
      description: 'Rótulo acessível explícito para leitores de tela.',
      selectedValue: null,
      canBeNull: true,
      builders: _badgeBuildersAll,
    ),
  ];

  @override
  String get description =>
      'Pílula compacta de status, categoria ou selo com variantes semânticas, '
      'slots de ícone (leading/trailing), customização de estilo e simulação '
      'em contextos reais de interface.';

  @override
  String get nameObjectInDisplay => 'SampleStatusBadge';

  @override
  String get title => 'SampleStatusBadge';

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom =>
      _buildExtraConfig;

  void _setAttribute(String name, dynamic value) {
    final attr = attributes.firstWhere((item) => item.name == name);
    if (value == null) {
      attr.selectedValue = VariableOption(value: null);
    } else if (value is Enum) {
      attr.selectedValue = VariableOption(
        value: value,
        textInDisplay: '$value',
        textInSelectedOptions: value.name,
      );
    } else {
      attr.selectedValue = VariableOption(value: value);
    }
  }

  void _applyQuickPreset(_BadgeQuickPreset preset) {
    selectedConstructor = '';
    _setAttribute('label', preset.label);
    _setAttribute('variant', preset.variant);
    _setAttribute('leading', preset.leading);
    _setAttribute('trailing', preset.trailing);
    _setAttribute('stylePreset', preset.stylePreset);
    _setAttribute('semanticsLabel', preset.semanticsLabel);
    _presentationContext.value = preset.context;
    onUpdateAttributes(attributes);
    setState(() {});
  }

  Widget _buildExtraConfig(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cenários prontos',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'Aplica combinações comuns de rótulo, ícones, variante e estilo.',
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in _quickPresets)
              _StoryOptionChip(
                label: preset.title,
                selected: false,
                onTap: () => _applyQuickPreset(preset),
              ),
          ],
        ),
      ],
    );
  }

  Widget? _buildLeadingWidget() {
    switch (_knob<SampleBadgeLeadingOption>('leading') ??
        SampleBadgeLeadingOption.none) {
      case SampleBadgeLeadingOption.none:
        return null;
      case SampleBadgeLeadingOption.statusDot:
        return const _BadgeStatusDot();
      case SampleBadgeLeadingOption.check:
        return const Icon(Icons.check_circle_outline);
      case SampleBadgeLeadingOption.warning:
        return const Icon(Icons.warning_amber_rounded);
      case SampleBadgeLeadingOption.bolt:
        return const Icon(Icons.bolt);
      case SampleBadgeLeadingOption.lock:
        return const Icon(Icons.lock_outline);
      case SampleBadgeLeadingOption.tag:
        return const Icon(Icons.local_offer_outlined);
    }
  }

  Widget? _buildTrailingWidget() {
    switch (_knob<SampleBadgeTrailingOption>('trailing') ??
        SampleBadgeTrailingOption.none) {
      case SampleBadgeTrailingOption.none:
        return null;
      case SampleBadgeTrailingOption.close:
        return const Icon(Icons.close);
      case SampleBadgeTrailingOption.arrow:
        return const Icon(Icons.arrow_forward_ios_rounded);
      case SampleBadgeTrailingOption.verified:
        return const Icon(Icons.verified_outlined);
      case SampleBadgeTrailingOption.info:
        return const Icon(Icons.info_outline);
    }
  }

  SampleStatusBadge _buildBadge(BuildContext context) {
    final labelText = _knob<String>('label') ?? '';
    final semanticsText = _knob<String>('semanticsLabel');
    final effectiveSemantics =
        (semanticsText != null && semanticsText.isNotEmpty)
            ? semanticsText
            : null;
    final stylePreset = _knob<SampleBadgeStylePreset>('stylePreset') ??
        SampleBadgeStylePreset.inherited;

    final variant = switch (selectedConstructor) {
      'secondary' => SampleBadgeVariant.secondary,
      'destructive' => SampleBadgeVariant.destructive,
      'outline' => SampleBadgeVariant.outline,
      _ => _knob<SampleBadgeVariant>('variant') ?? SampleBadgeVariant.primary,
    };

    return SampleStatusBadge(
      variant: variant,
      stylePreset: stylePreset,
      leading: _buildLeadingWidget(),
      trailing: _buildTrailingWidget(),
      semanticsLabel: effectiveSemantics,
      child: Text(labelText),
    );
  }

  Widget _buildSurfaceCard(BuildContext context, {required Widget child}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: child,
    );
  }

  Widget _buildSubscriptionCardContext(BuildContext context, Widget badge) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return _buildSurfaceCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Plano Corporativo',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Organização Principal',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(child: badge),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: colors.outlineVariant),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Próxima cobrança: 15/01/2027',
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'R\$ 249/mês',
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildListItemContext(BuildContext context, Widget badge) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return _buildSurfaceCard(
      context,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: 20,
              color: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Fatura #2026-041',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Atualizada há 12 min • Financeiro',
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Flexible(child: badge),
        ],
      ),
    );
  }

  Widget _buildProfileHeaderContext(BuildContext context, Widget badge) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return _buildSurfaceCard(
      context,
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: colors.secondaryContainer,
            child: Text(
              'MS',
              style: textTheme.labelLarge?.copyWith(
                color: colors.onSecondaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Mariana Silva',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    badge,
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'mariana@exemplo.dev • Organização Principal',
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStandaloneContext(BuildContext context, Widget badge) {
    return _buildSurfaceCard(
      context,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(child: badge),
      ),
    );
  }

  Widget _buildContextSelector(
    BuildContext context,
    SampleBadgePresentationContext activeContext,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final scenario in SampleBadgePresentationContext.values)
          GestureDetector(
            onTap: () => _presentationContext.value = scenario,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: activeContext == scenario
                    ? colors.primaryContainer
                    : colors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: activeContext == scenario
                      ? colors.primary
                      : colors.outlineVariant,
                ),
              ),
              child: Text(
                scenario.label,
                style: textTheme.labelSmall?.copyWith(
                  color: activeContext == scenario
                      ? colors.onPrimaryContainer
                      : colors.onSurfaceVariant,
                  fontWeight: activeContext == scenario
                      ? FontWeight.w600
                      : FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget buildComponentWidget(BuildContext context) {
    final theme = Theme.of(context);
    final badge = _buildBadge(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: ValueListenableBuilder<SampleBadgePresentationContext>(
        valueListenable: _presentationContext,
        builder: (context, scenario, _) {
          final stage = switch (scenario) {
            SampleBadgePresentationContext.subscriptionCard =>
              _buildSubscriptionCardContext(context, badge),
            SampleBadgePresentationContext.listItem =>
              _buildListItemContext(context, badge),
            SampleBadgePresentationContext.profileHeader =>
              _buildProfileHeaderContext(context, badge),
            SampleBadgePresentationContext.standalone =>
              _buildStandaloneContext(context, badge),
          };

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildContextSelector(context, scenario),
                    const SizedBox(height: 14),
                    stage,
                    const SizedBox(height: 10),
                    Text(
                      scenario.caption,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BadgeStatusDot extends StatelessWidget {
  const _BadgeStatusDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: IconTheme.of(context).color,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _StoryOptionChip extends StatelessWidget {
  const _StoryOptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = StorybookThemeScope.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? theme.chipSelectedBackgroundColor
              : theme.chipUnselectedBackgroundColor,
          borderRadius: theme.chipBorderRadius,
          border: Border.all(
            color: theme.chipBorderColor,
            width: theme.chipBorderWidth,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? theme.chipSelectedTextColor
                : theme.chipUnselectedTextColor,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// --- Stubs ilustrativos do componente alvo (substituir pelo componente real) ---

enum SampleBadgeVariant { primary, secondary, destructive, outline }

class SampleStatusBadge extends StatelessWidget {
  const SampleStatusBadge({
    required this.child,
    this.variant = SampleBadgeVariant.primary,
    this.stylePreset = SampleBadgeStylePreset.inherited,
    this.leading,
    this.trailing,
    this.semanticsLabel,
    super.key,
  });

  final Widget child;
  final SampleBadgeVariant variant;
  final SampleBadgeStylePreset stylePreset;
  final Widget? leading;
  final Widget? trailing;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (bg, fg, border) = switch (variant) {
      SampleBadgeVariant.primary => (colors.primary, colors.onPrimary, null),
      SampleBadgeVariant.secondary => (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
        null,
      ),
      SampleBadgeVariant.destructive => (
        colors.errorContainer,
        colors.onErrorContainer,
        colors.error,
      ),
      SampleBadgeVariant.outline => (
        colors.surface,
        colors.onSurface,
        colors.outline,
      ),
    };

    return Semantics(
      container: true,
      label: semanticsLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(
            stylePreset == SampleBadgeStylePreset.squared ? 6 : 999,
          ),
          border: border != null ? Border.all(color: border) : null,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: stylePreset == SampleBadgeStylePreset.compact ? 6 : 10,
            vertical: stylePreset == SampleBadgeStylePreset.compact ? 2 : 4,
          ),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              color: fg,
              fontSize: stylePreset == SampleBadgeStylePreset.compact ? 10 : 12,
              fontWeight: FontWeight.w600,
            ),
            child: IconTheme.merge(
              data: IconThemeData(
                color: fg,
                size: stylePreset == SampleBadgeStylePreset.compact ? 10 : 12,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 4)],
                  Flexible(child: child),
                  if (trailing != null) ...[const SizedBox(width: 4), trailing!],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
