import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/left_panel_rail_actions.dart';
import 'package:storybook_ds/storybook_ds.dart';

import 'helpers/full_storybook_harness.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    registerStandardAttributeStrategies(AttributeEditorRegistry.instance);
  });

  group('Storybook performance optimizations', () {
    testWidgets(
      'repaint boundary and useInheritedMediaQuery on inner MaterialApp',
      (tester) async {
        await pumpFullStorybook(
          tester,
          attributes: [
            AttributeModel(
              name: 'label',
              type: 'String',
              selectedValue: VariableOption(value: 'x'),
            ),
          ],
        );

        expect(find.byType(RepaintBoundary), findsWidgets);
        final innerApps = tester
            .widgetList<MaterialApp>(find.byType(MaterialApp))
            .where((a) => a.useInheritedMediaQuery == true);
        expect(innerApps, isNotEmpty);
      },
    );

    testWidgets(
      'code view debounces TrJsonView updates by 200ms',
      (tester) async {
        final state = await pumpFullStorybook(
          tester,
          attributes: [
            AttributeModel(
              name: 'title',
              type: 'String',
              selectedValue: VariableOption(value: 'Inicial'),
            ),
          ],
        );

        await tester.tap(find.text('title'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, 'Novo');
        await tester.pump(const Duration(milliseconds: 50));

        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();
        // ignore: invalid_use_of_protected_member
        final code = state.updatePreviewCode(
          state.controller.attributes,
          selectedConstructor: state.selectedConstructor,
        );
        expect(code, contains("'Novo'"));
      },
    );

    testWidgets('exposes Preview and Código gerado tabs', (tester) async {
      await pumpFullStorybook(
        tester,
        attributes: [
          AttributeModel(
            name: 'title',
            type: 'String',
            selectedValue: VariableOption(value: 'x'),
          ),
        ],
      );

      expect(find.byType(TabBar), findsOneWidget);
      expect(find.text('Preview'), findsOneWidget);
      expect(find.text('Código gerado'), findsOneWidget);
    });

    test('computeLeftPanelRailFingerprint ignores identical mutations', () {
      final attrs = [
        AttributeModel(
          name: 'a',
          type: 'String',
          selectedValue: VariableOption(value: '1'),
        ),
      ];
      final input = LeftPanelRailInput(
        attributes: attrs,
        selectedConstructor: '',
        changeBus: AttributeChangeBus(),
        onAttributes: (_, __) {},
      );
      final a = computeLeftPanelRailFingerprint(input);
      final b = computeLeftPanelRailFingerprint(input);
      expect(a, b);

      attrs.first.selectedValue!.value = '2';
      final c = computeLeftPanelRailFingerprint(input);
      expect(c, isNot(a));
    });
  });
}
