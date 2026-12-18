import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storybook_ds/src/models/model/attribute_model.dart';
import 'package:trama_json_view/trama_json_view.dart';

import 'helpers/full_storybook_harness.dart';

void main() {
  testWidgets('code tab still renders TrJsonView', (tester) async {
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
    await openStorybookCodeTab(tester);
    expect(find.byType(TrJsonView), findsOneWidget);
  });

  testWidgets('split code toggle does not throw', (tester) async {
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

    await tester.tap(find.widgetWithIcon(IconButton, Icons.code_off));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.widgetWithIcon(IconButton, Icons.code), findsOneWidget);
  });
}
