// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:storybook_ds/src/widgets/attributes_theme_widget.dart';
import 'package:storybook_ds/src/widgets/attributes_variant/attribute_variant.dart';
import 'package:storybook_ds/src/widgets/attributes_variant/item_attribute_number.dart';
import 'package:storybook_ds/src/widgets/custom_chip_selected.dart';
import 'package:storybook_ds/storybook_ds.dart';

/// Regressão: o `AttributesThemeWidget` é um `StatefulWidget` e o seu
/// `_handleThemeSelection` / `_handleThemeModeChange` mutam o
/// `themeSettings` in-place e chamam `onUpdateTheme`, mas não chamam
/// `setState`. Isso significa que o `build` não é re-executado e os
/// chips de tema (light/dark) não atualizam o estado "selecionado" no
/// painel lateral após o tap.
///
/// Esperado: o chip clicado fica visualmente selecionado após o tap
/// (i.e., o widget reconstrói e o `selected` do chip é recalculado).
void main() {
  testWidgets(
    'AttributesThemeWidget rebuilda e destaca o chip selecionado após o tap',
    (tester) async {
      final themeA = ThemeSettings(title: 'A', light: ThemeData.light());
      final themeB = ThemeSettings(title: 'B', light: ThemeData.light());
      final themeSettings = MultipleThemeSettings(
        selectableThemes: [themeA, themeB],
      );
      final updates = <MultipleThemeSettings>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AttributesThemeWidget(
              themeSettings: themeSettings,
              onUpdateTheme: updates.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Expande o ExpansionTile para expor os chips.
      await tester.tap(find.text(themeA.title));
      await tester.pumpAndSettle();

      // Encontra o chip "B" e clica.
      final chipB = find.text('B');
      expect(chipB, findsOneWidget);
      await tester.tap(chipB);
      await tester.pumpAndSettle();

      // O widget pai do chip "B" deve estar marcado como selecionado.
      final chipBWidget = tester.widget<CustomChipSelected>(
        find.ancestor(of: chipB, matching: find.byType(CustomChipSelected)),
      );
      expect(
        chipBWidget.selected,
        isTrue,
        reason:
            'Após o tap, o chip "B" deve estar visualmente selecionado. '
            'Se isto falhar, o AttributesThemeWidget não está chamando '
            'setState após a mudança do tema selecionado.',
      );

      // O callback também deve ter sido disparado com o tema B.
      expect(updates, isNotEmpty);
      expect(updates.last.selectedThemes.title, 'B');
    },
  );

  testWidgets(
    'AttributesThemeWidget rebuilda e destaca o chip light/dark após o tap',
    (tester) async {
      final themeA = ThemeSettings(
        title: 'A',
        light: ThemeData.light(),
        dark: ThemeData.dark(),
      );
      final themeSettings = MultipleThemeSettings(
        selectableThemes: [themeA],
      );
      final updates = <MultipleThemeSettings>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AttributesThemeWidget(
              themeSettings: themeSettings,
              onUpdateTheme: updates.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final darkChip = find.text('dark');
      expect(darkChip, findsOneWidget);
      await tester.tap(darkChip);
      await tester.pumpAndSettle();

      final darkChipWidget = tester.widget<CustomChipSelected>(
        find.ancestor(of: darkChip, matching: find.byType(CustomChipSelected)),
      );
      expect(
        darkChipWidget.selected,
        isTrue,
        reason:
            'Após o tap em "dark", o chip "dark" deve estar selecionado.',
      );
      expect(updates.last.selectedThemes.isDarkMode, isTrue);
    },
  );

  testWidgets(
    'null Switch/Slider disable without Opacity and AttributesThemeWidget has no LayoutBuilder',
    (tester) async {
      // 1. ItemAttributeNumber com valor null -> Slider desabilitado sem Opacity ancestral.
      final numberAttr = AttributeModel.rangeDoubleInterval(
        name: 'width',
        begin: 0,
        end: 10,
        canBeNull: true,
        selectedValue: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: StorybookThemeScope(
            theme: StorybookTheme.defaults(),
            child: Scaffold(
              body: ItemAttributeNumber(
                attribute: numberAttr,
                attributes: [numberAttr],
                onAttributes: (_, __) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sliderFinder = find.byType(Slider);
      expect(sliderFinder, findsOneWidget);
      final slider = tester.widget<Slider>(sliderFinder);
      expect(slider.onChanged, isNull);
      expect(
        find.ancestor(of: sliderFinder, matching: find.byType(Opacity)),
        findsNothing,
      );

      // 2. AttributeVariant com bool? = null -> _BoolToggle desabilitado sem Opacity ancestral.
      final boolAttr = AttributeModel(
        name: 'flag',
        type: 'bool?',
        selectedValue: null,
      );
      final bus = AttributeChangeBus();

      await tester.pumpWidget(
        MaterialApp(
          home: StorybookThemeScope(
            theme: StorybookTheme.defaults(),
            child: Scaffold(
              body: AttributeVariant(
                attribute: boolAttr,
                attributes: [boolAttr],
                onAttributes: (_, __) {},
                changeBus: bus,
                initiallyExpanded: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final boolTooltipFinder = find.byWidgetPredicate(
        (w) =>
            w is Tooltip &&
            w.message == 'Ative o switch à direita para definir o valor',
      );
      final boolSwitchFinder = find.descendant(
        of: boolTooltipFinder,
        matching: find.byType(Switch),
      );
      expect(boolSwitchFinder, findsOneWidget);
      final switchWidget = tester.widget<Switch>(boolSwitchFinder);
      expect(switchWidget.onChanged, isNull);
      expect(
        find.ancestor(of: boolSwitchFinder, matching: find.byType(Opacity)),
        findsNothing,
      );

      // 3. AttributesThemeWidget sem LayoutBuilder ocioso.
      final themeA = ThemeSettings(title: 'A', light: ThemeData.light());
      final themeSettings = MultipleThemeSettings(selectableThemes: [themeA]);

      await tester.pumpWidget(
        MaterialApp(
          home: StorybookThemeScope(
            theme: StorybookTheme.defaults(),
            child: Scaffold(
              body: AttributesThemeWidget(
                themeSettings: themeSettings,
                onUpdateTheme: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AttributesThemeWidget),
          matching: find.byType(LayoutBuilder),
        ),
        findsNothing,
      );
    },
  );
}
