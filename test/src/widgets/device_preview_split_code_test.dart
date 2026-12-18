import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storybook_ds/src/device_preview/device_preview.dart';
import 'package:storybook_ds/src/device_preview/model/tools_panel_model.dart';
import 'package:storybook_ds/src/device_preview/storage/storage.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/accessibility.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/device.dart';
import 'package:storybook_ds/src/models/model/attribute_model.dart';
import 'package:storybook_ds/src/widgets/storybook/storybook_component/storybook_component.dart';
import 'package:storybook_ds/src/widgets/storybook/storybook_generated_code_view.dart';
import 'package:trama_json_view/trama_json_view.dart';

void main() {
  testWidgets('DevicePreview split listenable mounts TrJsonView',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final split = ValueNotifier<bool>(false);
    addTearDown(split.dispose);

    final controller = StoryBookComponentController(
      StoryBookComponentProperties(
        attributes: [
          AttributeModel(
            name: 'title',
            type: 'String',
            selectedValue: VariableOption(value: 'x'),
          ),
        ],
        selectedConstructor: '',
      ),
    );
    addTearDown(controller.dispose);

    String code(
      List<AttributeModel> attrs, {
      required String selectedConstructor,
      String? newNameClass,
      int level = 0,
    }) =>
        'Test';

    await tester.pumpWidget(
      MaterialApp(
        home: DevicePreview(
          storage: DevicePreviewStorage.none(),
          splitCodeListenable: split,
          toolsPanelRight: ToolsPanelModel(
            appBarTitle: 'Device',
            tools: const [DeviceSection(), AccessibilitySection()],
          ),
          toolsPanelRightSplitCode: ToolsPanelModel(
            appBarTitle: 'Code',
            tools: [
              GeneratedCodeSidePanelSliver(
                controller: controller,
                nameObjectInDisplay: 'Test',
                updatePreviewCode: code,
              ),
            ],
          ),
          builder: (_) => const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    split.value = true;
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Device'), findsNothing);
    expect(find.text('Code'), findsOneWidget);
    expect(find.byType(TrJsonView), findsOneWidget);
  });
}
