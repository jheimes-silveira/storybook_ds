// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/showroom_theme_preset.dart';

const _trBadgeBuildersAll = <String>['', 'secondary', 'destructive', 'outline'];
const _trBadgeDefaultOnly = <String>[''];

/// Indicador visual exibido no slot `leading` do [TrBadge].
enum TrBadgeLeadingOption {
  none,
  statusDot,
  check,
  warning,
  bolt,
  lock,
  tag,
}

/// Indicador visual exibido no slot `trailing` do [TrBadge].
enum TrBadgeTrailingOption {
  none,
  close,
  arrow,
  verified,
  info,
}

/// Presets realistas de sobrescrita de [TrBadgeStyle].
enum TrBadgeStylePreset {
  inherited,
  success,
  warning,
  tertiary,
  compact,
  squared,
}

/// Contextos reais onde [TrBadge] costuma ser aplicado em interfaces.
enum TrBadgePresentationContext {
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

  const TrBadgePresentationContext({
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
  final TrBadgeVariant variant;
  final TrBadgeLeadingOption leading;
  final TrBadgeTrailingOption trailing;
  final TrBadgeStylePreset stylePreset;
  final String semanticsLabel;
  final TrBadgePresentationContext context;
}

const _quickPresets = <_BadgeQuickPreset>[
  _BadgeQuickPreset(
    title: 'Assinatura ativa',
    label: 'Ativo',
    variant: TrBadgeVariant.primary,
    leading: TrBadgeLeadingOption.statusDot,
    trailing: TrBadgeTrailingOption.none,
    stylePreset: TrBadgeStylePreset.success,
    semanticsLabel: 'Status da assinatura: Ativo',
    context: TrBadgePresentationContext.subscriptionCard,
  ),
  _BadgeQuickPreset(
    title: 'Pagamento pendente',
    label: 'Pendente',
    variant: TrBadgeVariant.outline,
    leading: TrBadgeLeadingOption.warning,
    trailing: TrBadgeTrailingOption.none,
    stylePreset: TrBadgeStylePreset.warning,
    semanticsLabel: 'Status do pagamento: Pendente',
    context: TrBadgePresentationContext.listItem,
  ),
  _BadgeQuickPreset(
    title: 'Conta suspensa',
    label: 'Suspenso',
    variant: TrBadgeVariant.destructive,
    leading: TrBadgeLeadingOption.lock,
    trailing: TrBadgeTrailingOption.none,
    stylePreset: TrBadgeStylePreset.inherited,
    semanticsLabel: 'Conta suspensa por pendência',
    context: TrBadgePresentationContext.subscriptionCard,
  ),
  _BadgeQuickPreset(
    title: 'Tag de filtro',
    label: 'Flutter',
    variant: TrBadgeVariant.secondary,
    leading: TrBadgeLeadingOption.tag,
    trailing: TrBadgeTrailingOption.close,
    stylePreset: TrBadgeStylePreset.squared,
    semanticsLabel: 'Filtro ativo: Flutter',
    context: TrBadgePresentationContext.listItem,
  ),
  _BadgeQuickPreset(
    title: 'Plano PRO',
    label: 'PRO',
    variant: TrBadgeVariant.primary,
    leading: TrBadgeLeadingOption.bolt,
    trailing: TrBadgeTrailingOption.none,
    stylePreset: TrBadgeStylePreset.inherited,
    semanticsLabel: 'Plano profissional ativo',
    context: TrBadgePresentationContext.profileHeader,
  ),
  _BadgeQuickPreset(
    title: 'Verificado',
    label: 'Verificado',
    variant: TrBadgeVariant.outline,
    leading: TrBadgeLeadingOption.none,
    trailing: TrBadgeTrailingOption.verified,
    stylePreset: TrBadgeStylePreset.inherited,
    semanticsLabel: 'Perfil verificado',
    context: TrBadgePresentationContext.profileHeader,
  ),
];

/// Story do componente [TrBadge] da biblioteca `trama_ui`.
class TrBadgeStorybook extends StatefulWidget {
  const TrBadgeStorybook({super.key});

  @override
  Storybook<TrBadgeStorybook> createState() => _TrBadgeStorybookState();
}

class _TrBadgeStorybookState extends Storybook<TrBadgeStorybook>
    with ShowroomStorybookThemeMixin<TrBadgeStorybook> {
  final ValueNotifier<TrBadgePresentationContext> _presentationContext =
      ValueNotifier<TrBadgePresentationContext>(
    TrBadgePresentationContext.subscriptionCard,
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
      builders: _trBadgeBuildersAll,
    ),
    AttributeModel.enumType(
      name: 'variant',
      description: 'Variante semântica padrão do construtor TrBadge().',
      selectedValue: TrBadgeVariant.primary,
      values: TrBadgeVariant.values,
      builders: _trBadgeDefaultOnly,
    ),
    AttributeModel.enumType(
      name: 'leading',
      description: 'Ícone ou indicador de status posicionado antes do texto.',
      selectedValue: TrBadgeLeadingOption.statusDot,
      values: TrBadgeLeadingOption.values,
      builders: _trBadgeBuildersAll,
    ),
    AttributeModel.enumType(
      name: 'trailing',
      description: 'Ícone opcional após o texto (ex.: fechar tag, seta, selo).',
      selectedValue: TrBadgeTrailingOption.none,
      values: TrBadgeTrailingOption.values,
      builders: _trBadgeBuildersAll,
    ),
    AttributeModel.enumType(
      name: 'stylePreset',
      description: 'Sobrescrita opcional de TrBadgeStyle (cores semânticas, densidade ou formato).',
      selectedValue: TrBadgeStylePreset.inherited,
      values: TrBadgeStylePreset.values,
      builders: _trBadgeBuildersAll,
    ),
    AttributeModel.string(
      name: 'semanticsLabel',
      description: 'Rótulo acessível explícito para leitores de tela.',
      selectedValue: null,
      canBeNull: true,
      builders: _trBadgeBuildersAll,
    ),
  ];

  @override
  String get description =>
      'Pílula compacta de status, categoria ou selo da trama_ui com variantes '
      'semânticas, slots de ícone (leading/trailing), customização de estilo e '
      'simulação em contextos reais de interface.';

  @override
  String get nameObjectInDisplay => 'TrBadge';

  @override
  String get title => 'TrBadge';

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
          style: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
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

  TrBadgeVariant _effectiveVariant() {
    switch (selectedConstructor) {
      case 'secondary':
        return TrBadgeVariant.secondary;
      case 'destructive':
        return TrBadgeVariant.destructive;
      case 'outline':
        return TrBadgeVariant.outline;
      default:
        return _knob<TrBadgeVariant>('variant') ?? TrBadgeVariant.primary;
    }
  }

  Widget? _buildLeadingWidget() {
    final option =
        _knob<TrBadgeLeadingOption>('leading') ?? TrBadgeLeadingOption.none;
    switch (option) {
      case TrBadgeLeadingOption.none:
        return null;
      case TrBadgeLeadingOption.statusDot:
        return const _BadgeStatusDot();
      case TrBadgeLeadingOption.check:
        return const Icon(Icons.check_circle_outline);
      case TrBadgeLeadingOption.warning:
        return const Icon(Icons.warning_amber_rounded);
      case TrBadgeLeadingOption.bolt:
        return const Icon(Icons.bolt);
      case TrBadgeLeadingOption.lock:
        return const Icon(Icons.lock_outline);
      case TrBadgeLeadingOption.tag:
        return const Icon(Icons.local_offer_outlined);
    }
  }

  Widget? _buildTrailingWidget() {
    final option =
        _knob<TrBadgeTrailingOption>('trailing') ?? TrBadgeTrailingOption.none;
    switch (option) {
      case TrBadgeTrailingOption.none:
        return null;
      case TrBadgeTrailingOption.close:
        return const Icon(Icons.close);
      case TrBadgeTrailingOption.arrow:
        return const Icon(Icons.arrow_forward_ios_rounded);
      case TrBadgeTrailingOption.verified:
        return const Icon(Icons.verified_outlined);
      case TrBadgeTrailingOption.info:
        return const Icon(Icons.info_outline);
    }
  }

  TrBadgeStyle? _buildStyle(BuildContext context) {
    final preset =
        _knob<TrBadgeStylePreset>('stylePreset') ?? TrBadgeStylePreset.inherited;
    if (preset == TrBadgeStylePreset.inherited) {
      return null;
    }

    final trTheme = TrTheme.of(context);
    final colors = trTheme.colors;
    final baseStyle = TrBadgeStyle.inherit(
      trTheme,
      variant: _effectiveVariant(),
    );

    switch (preset) {
      case TrBadgeStylePreset.inherited:
        return null;
      case TrBadgeStylePreset.success:
        return baseStyle.copyWith(
          backgroundColor: colors.successContainer,
          foregroundColor: colors.onSuccessContainer,
          borderColor: colors.success,
          borderWidth: 1,
          textStyle: baseStyle.textStyle.copyWith(
            color: colors.onSuccessContainer,
          ),
        );
      case TrBadgeStylePreset.warning:
        return baseStyle.copyWith(
          backgroundColor: colors.warningContainer,
          foregroundColor: colors.onWarningContainer,
          borderColor: colors.warning,
          borderWidth: 1,
          textStyle: baseStyle.textStyle.copyWith(
            color: colors.onWarningContainer,
          ),
        );
      case TrBadgeStylePreset.tertiary:
        return baseStyle.copyWith(
          backgroundColor: colors.tertiaryContainer,
          foregroundColor: colors.onTertiaryContainer,
          borderColor: colors.tertiary,
          borderWidth: 1,
          textStyle: baseStyle.textStyle.copyWith(
            color: colors.onTertiaryContainer,
          ),
        );
      case TrBadgeStylePreset.compact:
        return baseStyle.copyWith(
          padding: EdgeInsets.symmetric(
            horizontal: trTheme.spacing.xs,
            vertical: 2,
          ),
          spacing: 3,
          iconSize: 10,
          textStyle: baseStyle.textStyle.copyWith(fontSize: 10),
        );
      case TrBadgeStylePreset.squared:
        return baseStyle.copyWith(
          borderRadius: trTheme.borderRadius.xs,
        );
    }
  }

  TrBadge _buildBadge(BuildContext context) {
    final labelText = _knob<String>('label') ?? '';
    final semanticsText = _knob<String>('semanticsLabel');
    final effectiveSemantics =
        (semanticsText != null && semanticsText.isNotEmpty)
            ? semanticsText
            : null;
    final leading = _buildLeadingWidget();
    final trailing = _buildTrailingWidget();
    final style = _buildStyle(context);

    switch (selectedConstructor) {
      case 'secondary':
        return TrBadge.secondary(
          style: style,
          leading: leading,
          trailing: trailing,
          semanticsLabel: effectiveSemantics,
          child: Text(labelText),
        );
      case 'destructive':
        return TrBadge.destructive(
          style: style,
          leading: leading,
          trailing: trailing,
          semanticsLabel: effectiveSemantics,
          child: Text(labelText),
        );
      case 'outline':
        return TrBadge.outline(
          style: style,
          leading: leading,
          trailing: trailing,
          semanticsLabel: effectiveSemantics,
          child: Text(labelText),
        );
      default:
        return TrBadge(
          variant: _knob<TrBadgeVariant>('variant') ?? TrBadgeVariant.primary,
          style: style,
          leading: leading,
          trailing: trailing,
          semanticsLabel: effectiveSemantics,
          child: Text(labelText),
        );
    }
  }

  Widget _buildSubscriptionCardContext(BuildContext context, TrBadge badge) {
    final trTheme = TrTheme.of(context);
    final colors = trTheme.colors;
    final typography = trTheme.typography;

    return TrCard.raw(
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
                      style: typography.titleMedium.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Escritório Trama Arquitetura',
                      style: typography.bodySmall.copyWith(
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
                  style: typography.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'R\$ 249/mês',
                style: typography.labelMedium.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildListItemContext(BuildContext context, TrBadge badge) {
    final trTheme = TrTheme.of(context);
    final colors = trTheme.colors;
    final typography = trTheme.typography;

    return TrCard.raw(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: trTheme.borderRadius.sm,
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
                  style: typography.titleSmall.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Atualizada há 12 min • Financeiro',
                  style: typography.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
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

  Widget _buildProfileHeaderContext(BuildContext context, TrBadge badge) {
    final trTheme = TrTheme.of(context);
    final colors = trTheme.colors;
    final typography = trTheme.typography;

    return TrCard.raw(
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: colors.secondaryContainer,
            child: Text(
              'MS',
              style: typography.labelLarge.copyWith(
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
                      style: typography.titleSmall.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    badge,
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'mariana@trama.dev • Organização Principal',
                  style: typography.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStandaloneContext(BuildContext context, TrBadge badge) {
    final trTheme = TrTheme.of(context);
    final colors = trTheme.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: trTheme.borderRadius.md,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Center(child: badge),
    );
  }

  Widget _buildPresentationStage(
    BuildContext context,
    TrBadgePresentationContext scenario,
    TrBadge badge,
  ) {
    switch (scenario) {
      case TrBadgePresentationContext.subscriptionCard:
        return _buildSubscriptionCardContext(context, badge);
      case TrBadgePresentationContext.listItem:
        return _buildListItemContext(context, badge);
      case TrBadgePresentationContext.profileHeader:
        return _buildProfileHeaderContext(context, badge);
      case TrBadgePresentationContext.standalone:
        return _buildStandaloneContext(context, badge);
    }
  }

  Widget _buildContextSelector(
    BuildContext context,
    TrBadgePresentationContext activeContext,
  ) {
    final trTheme = TrTheme.of(context);
    final colors = trTheme.colors;
    final typography = trTheme.typography;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final scenario in TrBadgePresentationContext.values)
          GestureDetector(
            onTap: () => _presentationContext.value = scenario,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: activeContext == scenario
                    ? colors.primaryContainer
                    : colors.surface,
                borderRadius: trTheme.borderRadius.sm,
                border: Border.all(
                  color: activeContext == scenario
                      ? colors.primary
                      : colors.outlineVariant,
                ),
              ),
              child: Text(
                scenario.label,
                style: typography.labelSmall.copyWith(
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
    final trTheme = TrTheme.of(context);
    final colors = trTheme.colors;
    final typography = trTheme.typography;
    final badge = _buildBadge(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ValueListenableBuilder<TrBadgePresentationContext>(
        valueListenable: _presentationContext,
        builder: (context, scenario, _) {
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
                    _buildPresentationStage(context, scenario, badge),
                    const SizedBox(height: 10),
                    Text(
                      scenario.caption,
                      style: typography.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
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
    final color = IconTheme.of(context).color;
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: color,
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
    final backgroundColor = selected
        ? theme.chipSelectedBackgroundColor
        : theme.chipUnselectedBackgroundColor;
    final textColor = selected
        ? theme.chipSelectedTextColor
        : theme.chipUnselectedTextColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: theme.chipBorderRadius,
          border: Border.all(
            color: theme.chipBorderColor,
            width: theme.chipBorderWidth,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
