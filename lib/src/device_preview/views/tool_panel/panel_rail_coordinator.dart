import 'package:flutter/foundation.dart';

/// Coordena navegação e foco de editor ao expandir o painel a partir do rail.
class PanelSideCoordinator extends ChangeNotifier {
  String? _pendingNavigation;
  String? _pendingEditorTarget;

  String? get pendingNavigation => _pendingNavigation;
  String? get pendingEditorTarget => _pendingEditorTarget;

  void requestNavigation(String route) {
    if (_pendingNavigation == route) return;
    _pendingNavigation = route;
    notifyListeners();
  }

  void requestEditorFocus(String target) {
    if (_pendingEditorTarget == target) return;
    _pendingEditorTarget = target;
    notifyListeners();
  }

  String? takeNavigation() {
    final value = _pendingNavigation;
    _pendingNavigation = null;
    return value;
  }

  String? takeEditorTarget() {
    final value = _pendingEditorTarget;
    _pendingEditorTarget = null;
    return value;
  }

  void clear() {
    _pendingNavigation = null;
    _pendingEditorTarget = null;
  }
}
