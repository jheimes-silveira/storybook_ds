import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/src/models/model/attribute_model.dart';

/// Ícones de atributo alinhados ao rail colapsado do painel esquerdo.
class AttributeTypeIcons {
  AttributeTypeIcons._();

  static (IconData icon, IconData? selectedIcon, Widget? iconWidget) resolve(
    AttributeModel attribute,
  ) {
    final type = attribute.type;
    if (type.contains('bool')) {
      return (Icons.toggle_off_outlined, Icons.toggle_on_rounded, null);
    }
    if (type.contains('String')) {
      return (Icons.text_fields_rounded, null, null);
    }
    if (type.contains('int') ||
        type.contains('double') ||
        type.contains('num')) {
      return (Icons.linear_scale_rounded, null, null);
    }
    if (attribute.variableOptions != null &&
        attribute.variableOptions!.isNotEmpty &&
        !type.contains('String')) {
      return (Icons.list_alt_rounded, null, null);
    }
    if (type.contains('Color')) {
      final color = attribute.selectedValue?.value;
      if (color is Color) {
        return (
          Icons.color_lens_rounded,
          null,
          Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.color_lens_rounded, size: 22),
              Positioned(
                right: 6,
                bottom: 6,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    border: Border.all(color: Colors.white, width: 0.5),
                  ),
                ),
              ),
            ],
          ),
        );
      }
      return (Icons.color_lens_rounded, null, null);
    }
    if (type.contains('Function') || type == 'VoidCallback') {
      return (Icons.bolt_rounded, null, null);
    }
    if (attribute.variableOptionType is ObjectInObjectType) {
      return (Icons.account_tree_rounded, null, null);
    }
    return (Icons.tune_rounded, null, null);
  }

  static bool boolValueActive(AttributeModel attribute) {
    final v = attribute.selectedValue?.value;
    return v == true;
  }
}
