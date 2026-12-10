// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../custom_card_storybook.dart';
import 'tr_alert_storybook.dart';
import 'tr_badge_storybook.dart';
import 'tr_button_storybook.dart';
import 'tr_card_storybook.dart';
import 'tr_text_field_storybook.dart';

/// Grupos de navegação exibidos na barra lateral do showroom.
enum ShowroomStoryGroup {
  tramaUi(id: 'trama_ui', label: 'Trama UI'),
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
    required this.builder,
  });

  final String id;
  final String label;
  final ShowroomStoryGroup group;
  final WidgetBuilder builder;
}

/// Registro canônico das stories exibidas no showroom.
///
/// Inicia em `TrButton` (grupo **Trama UI**), seguido pelos demais componentes
/// do Trama UI e por `CustomCard` no grupo **Referência**.
final List<ShowroomStoryEntry> showroomStories = List<ShowroomStoryEntry>.unmodifiable([
  ShowroomStoryEntry(
    id: 'tr_button',
    label: 'TrButton',
    group: ShowroomStoryGroup.tramaUi,
    builder: (_) => const TrButtonStorybook(),
  ),
  ShowroomStoryEntry(
    id: 'tr_text_field',
    label: 'TrTextField',
    group: ShowroomStoryGroup.tramaUi,
    builder: (_) => const TrTextFieldStorybook(),
  ),
  ShowroomStoryEntry(
    id: 'tr_card',
    label: 'TrCard',
    group: ShowroomStoryGroup.tramaUi,
    builder: (_) => const TrCardStorybook(),
  ),
  ShowroomStoryEntry(
    id: 'tr_alert',
    label: 'TrAlert',
    group: ShowroomStoryGroup.tramaUi,
    builder: (_) => const TrAlertStorybook(),
  ),
  ShowroomStoryEntry(
    id: 'tr_badge',
    label: 'TrBadge',
    group: ShowroomStoryGroup.tramaUi,
    builder: (_) => const TrBadgeStorybook(),
  ),
  ShowroomStoryEntry(
    id: 'custom_card',
    label: 'CustomCard',
    group: ShowroomStoryGroup.reference,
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
