import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/panel_rail_actions.dart';
import 'package:storybook_ds/src/l10n/storybook_strings.dart';
import 'package:storybook_ds/src/models/model/attribute_model.dart';
import 'package:storybook_ds/src/models/multiple_theme_settings.dart';
import 'package:storybook_ds/src/widgets/attributes_variant/attribute_bool_toggle.dart';
import 'package:storybook_ds/src/widgets/attributes_variant/attribute_type_icons.dart';
import 'package:storybook_ds/src/widgets/attributes_variant/strategies/attribute_change_bus.dart';

class LeftPanelRailInput {
  const LeftPanelRailInput({
    required this.attributes,
    required this.selectedConstructor,
    required this.changeBus,
    required this.onAttributes,
    this.multipleThemeSettings,
    this.hasExtra = false,
  });

  final List<AttributeModel> attributes;
  final String selectedConstructor;
  final AttributeChangeBus changeBus;
  final void Function(List<AttributeModel> attributes, AttributeModel current)?
  onAttributes;
  final MultipleThemeSettings? multipleThemeSettings;
  final bool hasExtra;
}

List<PanelRailAction> buildLeftPanelRailActions(
  BuildContext context,
  LeftPanelRailInput input,
) {
  final actions = <PanelRailAction>[];
  var group = 0;

  final builders = <String>{};
  for (final attribute in input.attributes) {
    if (attribute.builders.isNotEmpty) {
      builders.addAll(attribute.builders);
    } else {
      builders.add('');
    }
  }
  final builderList = builders.toList();
  if (builderList.contains('')) {
    builderList.remove('');
    builderList.insert(0, '');
  }
  final hasConstructors =
      builderList.length > 1 ||
      (builderList.length == 1 && builderList.first.isNotEmpty);

  if (hasConstructors) {
    actions.add(
      PanelRailAction(
        id: 'constructors',
        label: StorybookStrings.railConstructors(context),
        icon: Icons.view_module_rounded,
        kind: PanelRailActionKind.editor,
        stateLabel: input.selectedConstructor.isEmpty
            ? 'default'
            : input.selectedConstructor,
        editorTarget: PanelRailEditorTargets.constructors,
        group: group,
      ),
    );
  }

  final themes = input.multipleThemeSettings;
  if (themes != null && themes.selectableThemes.isNotEmpty) {
    actions.add(
      PanelRailAction(
        id: 'themes',
        label: StorybookStrings.railThemes(context),
        icon: Icons.palette_rounded,
        kind: PanelRailActionKind.editor,
        stateLabel: themes.selectedThemes.title,
        editorTarget: PanelRailEditorTargets.themes,
        group: group,
      ),
    );
  }

  final visible = input.attributes.where(
    (e) => e.builders.isEmpty || e.builders.contains(input.selectedConstructor),
  );

  for (final attribute in visible) {
    actions.add(_actionForAttribute(context, input, attribute, group: 1));
  }

  if (input.hasExtra) {
    actions.add(
      PanelRailAction(
        id: 'extra',
        label: StorybookStrings.railExtra(context),
        icon: Icons.extension_rounded,
        kind: PanelRailActionKind.editor,
        stateLabel: 'Custom',
        editorTarget: PanelRailEditorTargets.extra,
        group: 2,
      ),
    );
  }

  return actions;
}

PanelRailAction _actionForAttribute(
  BuildContext context,
  LeftPanelRailInput input,
  AttributeModel attribute, {
  required int group,
}) {
  final type = attribute.type;
  final id = 'attr-${attribute.name}';
  final value = attribute.selectedValue?.value;
  final stateLabel = _stateLabelForAttribute(attribute);

  final bool isNonNullableBool = type.contains('bool') && !type.contains('?');
  final bool isNullableBool = type.contains('bool') && type.contains('?');
  final bool isNullValue =
      attribute.selectedValue == null || attribute.selectedValue?.value == null;

  if (isNonNullableBool && !isNullValue) {
    final active = value == true;
    return PanelRailAction(
      id: id,
      label: attribute.name,
      icon: Icons.toggle_off_outlined,
      selectedIcon: Icons.toggle_on_rounded,
      kind: PanelRailActionKind.toggle,
      isActive: active,
      stateLabel: active ? 'true' : 'false',
      group: group,
      onPressed: () {
        toggleBoolAttribute(
          attribute: attribute,
          attributes: input.attributes,
          changeBus: input.changeBus,
          onAttributes: input.onAttributes,
          newValue: !active,
        );
      },
    );
  }

  if (isNullableBool && isNullValue) {
    return PanelRailAction(
      id: id,
      label: attribute.name,
      icon: Icons.toggle_off_outlined,
      kind: PanelRailActionKind.editor,
      stateLabel: 'null',
      editorTarget: attribute.name,
      group: group,
    );
  }

  final icon = AttributeTypeIcons.resolve(attribute);
  final kind = PanelRailActionKind.editor;
  return PanelRailAction(
    id: id,
    label: attribute.name,
    icon: icon.$1,
    selectedIcon: icon.$2,
    kind: kind,
    stateLabel: stateLabel,
    editorTarget: attribute.name,
    group: group,
    iconWidget: icon.$3,
  );
}

String _stateLabelForAttribute(AttributeModel attribute) {
  final value = attribute.selectedValue?.value;
  if (value == null) return 'null';
  final text = attribute.selectedValue?.textInDisplay ?? value.toString();
  if (text.length > 24) return '${text.substring(0, 21)}...';
  return text;
}

/// Fingerprint estável do conteúdo visível do rail esquerdo (rótulos de estado).
///
/// Usado para evitar `notifyListeners` no rail quando apenas o preview/code
/// precisam reagir e os ícones do rail colapsado não mudariam.
int computeLeftPanelRailFingerprint(LeftPanelRailInput input) {
  var hash = Object.hash(
    input.selectedConstructor,
    input.hasExtra,
    input.multipleThemeSettings?.selectedThemes.title,
  );
  final visible = input.attributes.where(
    (e) => e.builders.isEmpty || e.builders.contains(input.selectedConstructor),
  );
  for (final attribute in visible) {
    hash = Object.hash(
      hash,
      attribute.name,
      attribute.type,
      attribute.selectedValue?.value,
      attribute.selectedValue?.textInDisplay,
    );
  }
  return hash;
}
