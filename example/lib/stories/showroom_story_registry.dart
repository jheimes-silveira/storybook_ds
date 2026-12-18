import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../custom_card_storybook.dart';
import 'tr_alert_storybook.dart';
import 'tr_badge_storybook.dart';
import 'tr_button_storybook.dart';
import 'tr_card_storybook.dart';
import 'tr_icon_button_storybook.dart';
import 'tr_skeleton_storybook.dart';
import 'tr_step_indicator_storybook.dart';
import 'tr_text_field_storybook.dart';
import 'tr_tooltip_storybook.dart';

/// Grupos de navegação exibidos na barra lateral do showroom.
enum ShowroomStoryGroup {
  forms(id: 'forms', label: 'Formulário'),
  surface(id: 'surface', label: 'Superfície'),
  indication(id: 'indication', label: 'Indicação'),
  reference(id: 'reference', label: 'Referência');

  const ShowroomStoryGroup({required this.id, required this.label});

  final String id;
  final String label;
}

/// Entrada tipada de uma story disponível no showroom.
@immutable
class ShowroomStoryEntry {
  const ShowroomStoryEntry({
    required this.id,
    required this.label,
    required this.group,
    required this.icon,
    required this.builder,
    this.selectedIcon,
  });

  final String id;
  final String label;
  final ShowroomStoryGroup group;
  final TrIconData icon;
  final TrIconData? selectedIcon;
  final WidgetBuilder builder;
}

/// Registro canônico das stories exibidas no showroom.
///
/// Ícones espelham o catálogo de documentação do Trama UI para comportamento
/// consistente no modo recolhido da [TrSidebar].
final List<ShowroomStoryEntry> showroomStories =
    List<ShowroomStoryEntry>.unmodifiable([
      ShowroomStoryEntry(
        id: 'tr_button',
        label: 'TrButton',
        group: ShowroomStoryGroup.forms,
        icon: TrIcons.add,
        selectedIcon: TrIcons.add,
        builder: (_) => const TrButtonStorybook(),
      ),
      ShowroomStoryEntry(
        id: 'tr_text_field',
        label: 'TrTextField',
        group: ShowroomStoryGroup.forms,
        icon: TrIcons.textField,
        selectedIcon: TrIcons.textField,
        builder: (_) => const TrTextFieldStorybook(),
      ),
      ShowroomStoryEntry(
        id: 'tr_icon_button',
        label: 'TrIconButton',
        group: ShowroomStoryGroup.forms,
        icon: TrIcons.add,
        selectedIcon: TrIcons.add,
        builder: (_) => const TrIconButtonStorybook(),
      ),
      ShowroomStoryEntry(
        id: 'tr_card',
        label: 'TrCard',
        group: ShowroomStoryGroup.surface,
        icon: TrIcons.rectangle,
        selectedIcon: TrIcons.rectangle,
        builder: (_) => const TrCardStorybook(),
      ),
      ShowroomStoryEntry(
        id: 'tr_alert',
        label: 'TrAlert',
        group: ShowroomStoryGroup.surface,
        icon: TrIcons.bell,
        selectedIcon: TrIcons.bell,
        builder: (_) => const TrAlertStorybook(),
      ),
      ShowroomStoryEntry(
        id: 'tr_badge',
        label: 'TrBadge',
        group: ShowroomStoryGroup.surface,
        icon: TrIcons.tag,
        selectedIcon: TrIcons.tag,
        builder: (_) => const TrBadgeStorybook(),
      ),
      ShowroomStoryEntry(
        id: 'tr_tooltip',
        label: 'TrTooltip',
        group: ShowroomStoryGroup.indication,
        icon: TrIcons.info,
        selectedIcon: TrIcons.info,
        builder: (_) => const TrTooltipStorybook(),
      ),
      ShowroomStoryEntry(
        id: 'tr_skeleton',
        label: 'TrSkeleton',
        group: ShowroomStoryGroup.indication,
        icon: TrIcons.schedule,
        selectedIcon: TrIcons.schedule,
        builder: (_) => const TrSkeletonStorybook(),
      ),
      ShowroomStoryEntry(
        id: 'tr_step_indicator',
        label: 'TrStepIndicator',
        group: ShowroomStoryGroup.indication,
        icon: TrIcons.list,
        selectedIcon: TrIcons.list,
        builder: (_) => const TrStepIndicatorStorybook(),
      ),
      ShowroomStoryEntry(
        id: 'custom_card',
        label: 'CustomCard',
        group: ShowroomStoryGroup.reference,
        icon: TrIcons.cube,
        selectedIcon: TrIcons.cube,
        builder: (_) => const CustomCardStorybook(),
      ),
    ]);

/// Localiza uma story pelo [id] com fallback seguro para [showroomStories.first].
ShowroomStoryEntry resolveShowroomStory(String id) {
  for (final entry in showroomStories) {
    if (entry.id == id) {
      return entry;
    }
  }
  return showroomStories.first;
}
