import 'package:flutter/widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart' as mui;

/// Fornece [mui.MaterialLocalizations] exigidas por `SelectionArea` do
/// `material_ui` (usado pelo `TrJsonView`), distinto do delegate do Flutter SDK.
class MaterialUiLocalizationsScope extends StatelessWidget {
  const MaterialUiLocalizationsScope({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return mui.Localizations(
      locale: Localizations.localeOf(context),
      delegates: [
        mui.GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      child: child,
    );
  }
}
