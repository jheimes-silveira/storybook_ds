import 'package:material_ui/material_ui.dart';

/// Notifica widgets filhos para expandir/destacar editores após ação do rail.
class PanelRailEditorScope extends InheritedWidget {
  const PanelRailEditorScope({
    super.key,
    required super.child,
  });

  static final _focusNotifier = ValueNotifier<String?>(null);

  static ValueNotifier<String?> get focusNotifier => _focusNotifier;

  static void notify(BuildContext context, String target) {
    _focusNotifier.value = target;
  }

  static String? consumeFocusTarget() {
    final value = _focusNotifier.value;
    _focusNotifier.value = null;
    return value;
  }

  @override
  bool updateShouldNotify(covariant PanelRailEditorScope oldWidget) => false;
}
