import 'package:storybook_ds/src/models/model/attribute_model.dart';
import 'package:storybook_ds/src/widgets/attributes_variant/strategies/attribute_change_bus.dart';

/// Alterna um atributo `bool` não nulo reutilizando a mesma ordem do
/// `_BoolToggle` no painel expandido.
void toggleBoolAttribute({
  required AttributeModel attribute,
  required List<AttributeModel> attributes,
  required AttributeChangeBus changeBus,
  required bool newValue,
  void Function(List<AttributeModel> attributes, AttributeModel current)?
      onAttributes,
}) {
  if (attribute.selectedValue == null) {
    attribute.selectedValue = VariableOption(value: newValue);
  } else {
    attribute.selectedValue!.value = newValue;
  }
  changeBus.notifyChanged(attributes, attribute);
  onAttributes?.call(attributes, attribute);
  attribute.onChangeValue?.call(attribute);
}
