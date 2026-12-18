import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

/// URL oficial do pacote `trama_ui` no pub.dev.
const kTramaUiPubDevUrl = 'https://pub.dev/packages/trama_ui';

void showroomSetStoryAttribute(
  List<AttributeModel> attributes, {
  required String name,
  required dynamic value,
}) {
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

/// Chip de cenário pronto no painel lateral, estilizado via [StorybookThemeScope].
class ShowroomStoryOptionChip extends StatelessWidget {
  const ShowroomStoryOptionChip({
    required this.label,
    required this.onTap,
    super.key,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = StorybookThemeScope.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: theme.chipUnselectedBackgroundColor,
          borderRadius: theme.chipBorderRadius,
          border: Border.all(
            color: theme.chipBorderColor,
            width: theme.chipBorderWidth,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: theme.chipUnselectedTextColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

Widget showroomBuildQuickPresetsPanel({
  required BuildContext context,
  required String subtitle,
  required List<({String title, VoidCallback onApply})> presets,
}) {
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
        subtitle,
        style: textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final preset in presets)
            ShowroomStoryOptionChip(
              label: preset.title,
              onTap: preset.onApply,
            ),
        ],
      ),
    ],
  );
}

Widget showroomBuildPresentationScaffold({
  required BuildContext context,
  required ValueNotifier<dynamic> presentationContext,
  required List<({dynamic value, String label})> scenarios,
  required String Function(dynamic scenario) captionFor,
  required Widget Function(BuildContext context, dynamic scenario) stageBuilder,
}) {
  final trTheme = TrTheme.of(context);
  final colors = trTheme.colors;
  final typography = trTheme.typography;

  return Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    body: ValueListenableBuilder<dynamic>(
      valueListenable: presentationContext,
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
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in scenarios)
                        GestureDetector(
                          onTap: () => presentationContext.value = item.value,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: scenario == item.value
                                  ? colors.primaryContainer
                                  : colors.surface,
                              borderRadius: trTheme.borderRadius.sm,
                              border: Border.all(
                                color: scenario == item.value
                                    ? colors.primary
                                    : colors.outlineVariant,
                              ),
                            ),
                            child: Text(
                              item.label,
                              style: typography.labelSmall.copyWith(
                                color: scenario == item.value
                                    ? colors.onPrimaryContainer
                                    : colors.onSurfaceVariant,
                                fontWeight: scenario == item.value
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  stageBuilder(context, scenario),
                  const SizedBox(height: 10),
                  Text(
                    captionFor(scenario),
                    textAlign: TextAlign.center,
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
