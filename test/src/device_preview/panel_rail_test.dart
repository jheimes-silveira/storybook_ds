import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storybook_ds/ds/resizable/tr_resizable.dart';
import 'package:storybook_ds/src/device_preview/device_preview.dart';
import 'package:storybook_ds/src/device_preview/model/tools_panel_model.dart';
import 'package:storybook_ds/src/device_preview/state/store.dart';
import 'package:storybook_ds/src/device_preview/storage/storage.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/left_panel_rail_actions.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/right_panel_rail_actions.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/accessibility.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/device.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/section.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/settings.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/system.dart';
import 'package:storybook_ds/src/models/model/attribute_model.dart';
import 'package:storybook_ds/src/models/storybook_panels_config.dart';
import 'package:storybook_ds/src/widgets/attributes_variant/strategies/attribute_change_bus.dart';
import 'package:storybook_ds/src/widgets/content_widget.dart';

const _leftKey = Key('Large-toolsPanelLeft');
const _rightKey = Key('Large-toolsPanelRight');
const _panelToggleLeft = Key('panel-toggle-left');
const _panelToggleRight = Key('panel-toggle-right');

Widget _app({List<AttributeModel>? attributes}) {
  final bus = AttributeChangeBus();
  return MaterialApp(
    theme: ThemeData(splashFactory: InkRipple.splashFactory),
    home: DevicePreview(
      storage: DevicePreviewStorage.none(),
      panelsConfig: const StorybookPanelsConfig(),
      builder: (_) => const MaterialApp(
        useInheritedMediaQuery: true,
        home: SizedBox.shrink(),
      ),
      toolsPanelLeft: ToolsPanelModel(
        panelWidth: 400,
        railActionsBuilder: (ctx) => buildLeftPanelRailActions(
          ctx,
          LeftPanelRailInput(
            attributes:
                attributes ??
                [
                  AttributeModel(type: 'bool', name: 'enabled'),
                  AttributeModel(type: 'String', name: 'label'),
                ],
            selectedConstructor: '',
            changeBus: bus,
            onAttributes: (_, __) {},
          ),
        ),
        tools: [
          ToolPanelSection(
            title: '',
            children: [
              ContentWidget(
                title: 'Title',
                description: 'Desc',
                attributes:
                    attributes ??
                    [
                      AttributeModel(type: 'bool', name: 'enabled'),
                      AttributeModel(type: 'String', name: 'label'),
                    ],
                nameObjectInDisplay: 'Widget',
                onSelectedConstructor: (_) {},
                updatePreviewCode: (_) => '',
                changeBus: bus,
              ),
            ],
          ),
        ],
      ),
      toolsPanelRight: ToolsPanelModel(
        tools: const [
          DeviceSection(),
          SystemSection(),
          AccessibilitySection(),
          SettingsSection(),
        ],
        railActionsBuilder: (ctx) => buildRightPanelRailActions(
          ctx,
          const RightPanelRailSections(system: SystemSection()),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('expanded AppBars use panel toggles, not collapse switches', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byKey(_panelToggleLeft), findsOneWidget);
    expect(find.byKey(_panelToggleRight), findsOneWidget);
    expect(
      find.descendant(
        of: find.descendant(
          of: find.byKey(_leftKey),
          matching: find.byType(AppBar),
        ),
        matching: find.byType(Switch),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.descendant(
          of: find.byKey(_rightKey),
          matching: find.byType(AppBar),
        ),
        matching: find.byType(Switch),
      ),
      findsNothing,
    );
  });

  testWidgets('right rail toggles update store without expanding panel', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(_panelToggleRight));
    await tester.pumpAndSettle();
    expect(find.byKey(_rightKey), findsNothing);

    final store = Provider.of<DevicePreviewStore>(
      tester.element(find.byKey(const Key('preview'))),
      listen: false,
    );
    expect(store.data.isEnabled, isTrue);

    await tester.tap(find.byKey(const Key('panel-rail-right-device-preview')));
    await tester.pumpAndSettle();
    expect(store.data.isEnabled, isFalse);
    expect(find.byKey(_rightKey), findsNothing);

    await tester.tap(find.byKey(const Key('panel-rail-right-frame')));
    await tester.pumpAndSettle();
    expect(store.data.isFrameVisible, isFalse);
  });

  testWidgets('model navigation expands, opens picker and returns with back', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(_panelToggleRight));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('panel-rail-right-model')));
    await tester.pumpAndSettle();

    expect(find.byKey(_rightKey), findsOneWidget);
    expect(find.text('Device model'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsWidgets);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
    await tester.pumpAndSettle();

    expect(find.text('Device model'), findsNothing);
    expect(find.byKey(_rightKey), findsOneWidget);
    final store = Provider.of<DevicePreviewStore>(
      tester.element(find.byKey(const Key('preview'))),
      listen: false,
    );
    expect(store.data.isToolbarVisibleRight, isTrue);
  });

  testWidgets('left bool attribute toggles from collapsed rail', (
    tester,
  ) async {
    final attributes = [
      AttributeModel(type: 'bool', name: 'enabled')
        ..selectedValue = VariableOption(value: false),
    ];
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_app(attributes: attributes));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(_panelToggleLeft));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('panel-rail-left-attr-enabled')));
    await tester.pumpAndSettle();

    expect(attributes.first.selectedValue?.value, isTrue);
    expect(find.byKey(_leftKey), findsNothing);
  });

  testWidgets(
    'collapsed rails are 64px and omit TrResizable when both hidden',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(_panelToggleLeft));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_panelToggleRight));
      await tester.pumpAndSettle();

      expect(find.byType(TrResizable), findsNothing);
      expect(
        tester.getSize(find.byKey(_panelToggleLeft).first).width,
        lessThanOrEqualTo(64),
      );
    },
  );
}
