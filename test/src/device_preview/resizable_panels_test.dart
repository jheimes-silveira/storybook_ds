import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storybook_ds/ds/resizable/tr_resizable.dart';
import 'package:storybook_ds/src/device_preview/device_preview.dart';
import 'package:storybook_ds/src/device_preview/model/tools_panel_model.dart';
import 'package:storybook_ds/src/device_preview/state/state.dart';
import 'package:storybook_ds/src/device_preview/state/store.dart';
import 'package:storybook_ds/src/device_preview/storage/storage.dart';
import 'package:storybook_ds/src/device_preview/views/large.dart';
import 'package:storybook_ds/src/device_preview/views/small.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/right_panel_rail_actions.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/accessibility.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/device.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/section.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/settings.dart';
import 'package:storybook_ds/src/models/model/attribute_model.dart';
import 'package:storybook_ds/src/models/storybook_panels_config.dart';
import 'package:storybook_ds/src/utils/typedef_storybook.dart';
import 'package:storybook_ds/src/widgets/attributes_variant/strategies/attribute_change_bus.dart';
import 'package:storybook_ds/src/widgets/content_widget.dart';
import 'package:storybook_ds/src/widgets/storybook/storybook.dart';

const _leftKey = Key('Large-toolsPanelLeft');
const _rightKey = Key('Large-toolsPanelRight');
const _previewKey = Key('preview');

Widget _app({
  required DevicePreviewStorage storage,
  StorybookPanelsConfig? panelsConfig,
}) {
  return MaterialApp(
    // Evita o bug de shader `ink_sparkle.frag` no Windows.
    theme: ThemeData(splashFactory: InkRipple.splashFactory),
    home: DevicePreview(
      storage: storage,
      panelsConfig: panelsConfig,
      builder: (_) => const MaterialApp(
        // ignore: deprecated_member_use
        useInheritedMediaQuery: true,
        home: SizedBox.shrink(),
      ),
      toolsPanelLeft: ToolsPanelModel(
        panelWidth: 400,
        tools: [
          ToolPanelSection(
            title: '',
            children: [
              ContentWidget(
                title: 'Title',
                description: 'Description of the component under test.',
                attributes: [AttributeModel(type: 'String', name: 'label')],
                nameObjectInDisplay: 'Widget',
                onSelectedConstructor: (_) {},
                updatePreviewCode: (_) => '',
                changeBus: AttributeChangeBus(),
              ),
            ],
          ),
        ],
      ),
      toolsPanelRight: ToolsPanelModel(
        tools: const [
          DeviceSection(),
          AccessibilitySection(),
          SettingsSection(),
        ],
        railActionsBuilder: (ctx) =>
            buildRightPanelRailActions(ctx, const RightPanelRailSections()),
      ),
    ),
  );
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _mount(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  DevicePreviewStorage? storage,
  StorybookPanelsConfig? panelsConfig,
}) async {
  _setViewport(tester, size);
  await tester.pumpWidget(
    _app(
      storage: storage ?? DevicePreviewStorage.none(),
      panelsConfig: panelsConfig,
    ),
  );
  await tester.pumpAndSettle();
}

double _width(WidgetTester tester, Key key) =>
    tester.getSize(find.byKey(key)).width;

double _leftHandleX(WidgetTester tester) =>
    tester.getTopRight(find.byKey(_leftKey)).dx;

double _rightHandleX(WidgetTester tester) =>
    tester.getTopLeft(find.byKey(_rightKey)).dx;

Future<void> _dragHandle(WidgetTester tester, double x, double dx) async {
  await tester.dragFrom(Offset(x, 400), Offset(dx, 0));
  await tester.pumpAndSettle();
}

Future<void> _doubleTap(WidgetTester tester, double x) async {
  await tester.tapAt(Offset(x, 400));
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tapAt(Offset(x, 400));
  await tester.pumpAndSettle();
}

Future<void> _drainDebounce(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 550));
  await tester.pump(const Duration(milliseconds: 550));
  // Lets the real asynchronous `SharedPreferences` write complete.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

const _panelToggleLeft = Key('panel-toggle-left');
const _panelToggleRight = Key('panel-toggle-right');

Finder _collapseSwitchInAppBar(Key panelKey) => find.descendant(
  of: find.descendant(of: find.byKey(panelKey), matching: find.byType(AppBar)),
  matching: find.byType(Switch),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('DevicePreview resizable panels', () {
    testWidgets(
      'CT-001: >= 700px renders TrResizable and resizes both handles',
      (tester) async {
        await _mount(tester);

        expect(find.byType(TrResizable), findsOneWidget);
        final left0 = _width(tester, _leftKey);
        final right0 = _width(tester, _rightKey);

        await _dragHandle(tester, _leftHandleX(tester), 80);
        await _dragHandle(tester, _rightHandleX(tester), -60);

        final left = _width(tester, _leftKey);
        final right = _width(tester, _rightKey);
        final center = _width(tester, _previewKey);
        expect(left - left0, closeTo(80.0, 2.0));
        expect(right - right0, closeTo(60.0, 2.0));
        expect(left + center + right, closeTo(1280.0, 1.0));
        expect(tester.takeException(), isNull);

        await _drainDebounce(tester);
      },
    );

    testWidgets('CT-002: extreme drags respect 200/240/200 without overflow', (
      tester,
    ) async {
      await _mount(tester, size: const Size(900, 800));

      await _dragHandle(tester, _leftHandleX(tester), -600);
      expect(_width(tester, _leftKey), closeTo(200.0, 2.0));
      expect(tester.takeException(), isNull);

      await _dragHandle(tester, _rightHandleX(tester), 600);
      expect(_width(tester, _rightKey), closeTo(200.0, 2.0));
      expect(tester.takeException(), isNull);

      await _dragHandle(tester, _leftHandleX(tester), 600);
      expect(_width(tester, _leftKey), greaterThanOrEqualTo(200.0 - 0.01));
      expect(_width(tester, _rightKey), greaterThanOrEqualTo(200.0 - 0.01));
      expect(_width(tester, _previewKey), greaterThanOrEqualTo(240.0 - 0.01));
      expect(tester.takeException(), isNull);

      await _drainDebounce(tester);
    });

    testWidgets(
      'CT-003: collapse keeps a 64px strip and reopen restores width',
      (tester) async {
        await _mount(tester);

        await _dragHandle(tester, _leftHandleX(tester), 100);
        final adjustedLeft = _width(tester, _leftKey);
        final centerBefore = _width(tester, _previewKey);

        await tester.tap(find.byKey(_panelToggleLeft));
        await tester.pumpAndSettle();

        expect(find.byKey(_leftKey), findsNothing);
        expect(tester.getTopLeft(find.byKey(_previewKey)).dx, 64.0);
        expect(
          _width(tester, _previewKey),
          greaterThanOrEqualTo(centerBefore + adjustedLeft - 64.0 - 2.0),
        );

        await tester.tap(find.byKey(_panelToggleLeft));
        await tester.pumpAndSettle();

        expect(_width(tester, _leftKey), closeTo(adjustedLeft, 2.0));
        expect(tester.takeException(), isNull);

        await _drainDebounce(tester);
      },
    );

    testWidgets('CT-004: collapsing both panels removes TrResizable', (
      tester,
    ) async {
      await _mount(tester);

      await tester.tap(find.byKey(_panelToggleLeft));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_panelToggleRight));
      await tester.pumpAndSettle();

      expect(find.byType(TrResizable), findsNothing);
      expect(_width(tester, _previewKey), closeTo(1152.0, 1.0));
      expect(find.byKey(_panelToggleLeft), findsOneWidget);
      expect(find.byKey(_panelToggleRight), findsOneWidget);
      expect(_collapseSwitchInAppBar(_leftKey), findsNothing);
      expect(_collapseSwitchInAppBar(_rightKey), findsNothing);
      expect(tester.takeException(), isNull);

      await _drainDebounce(tester);
    });

    testWidgets('CT-005: double tap restores defaults and persists them', (
      tester,
    ) async {
      final storage = DevicePreviewStorage.preferences();
      await _mount(tester, storage: storage);
      final defaultLeft = _width(tester, _leftKey);
      final defaultRight = _width(tester, _rightKey);

      await _dragHandle(tester, _leftHandleX(tester), 100);
      expect(_width(tester, _leftKey), isNot(closeTo(defaultLeft, 2.0)));

      await _doubleTap(tester, _leftHandleX(tester));
      await _drainDebounce(tester);

      expect(_width(tester, _leftKey), closeTo(defaultLeft, 2.0));
      expect(_width(tester, _rightKey), closeTo(defaultRight, 2.0));

      final saved = await tester.runAsync(storage.load);
      expect(saved!.leftPanelRatio, closeTo(defaultLeft / 1280.0, 0.02));
      expect(saved.rightPanelRatio, closeTo(defaultRight / 1280.0, 0.02));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'CT-006: double tap with a collapsed panel keeps it collapsed',
      (tester) async {
        await _mount(tester);
        final defaultRight = _width(tester, _rightKey);

        await tester.tap(find.byKey(_panelToggleLeft));
        await tester.pumpAndSettle();
        await _dragHandle(tester, _rightHandleX(tester), -90);
        expect(_width(tester, _rightKey), isNot(closeTo(defaultRight, 2.0)));

        await _doubleTap(tester, _rightHandleX(tester));

        expect(find.byKey(_leftKey), findsNothing);
        expect(tester.getTopLeft(find.byKey(_previewKey)).dx, 64.0);
        expect(find.byKey(_panelToggleLeft), findsOneWidget);
        expect(_width(tester, _rightKey), closeTo(defaultRight, 2.0));
        expect(tester.takeException(), isNull);

        await _drainDebounce(tester);
      },
    );

    testWidgets('CT-007: ratios persist and are restored after remount', (
      tester,
    ) async {
      final storage = DevicePreviewStorage.preferences();
      await _mount(tester, storage: storage);

      await _dragHandle(tester, _leftHandleX(tester), 90);
      await _dragHandle(tester, _rightHandleX(tester), -70);
      final persistedLeft = _width(tester, _leftKey);
      final persistedRight = _width(tester, _rightKey);
      await _drainDebounce(tester);

      final saved = await tester.runAsync(storage.load);
      expect(saved!.leftPanelRatio, isNotNull);
      expect(saved.rightPanelRatio, isNotNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        _app(storage: DevicePreviewStorage.preferences()),
      );
      await tester.pumpAndSettle();

      expect(_width(tester, _leftKey), closeTo(persistedLeft, 2.0));
      expect(_width(tester, _rightKey), closeTo(persistedRight, 2.0));
      expect(tester.takeException(), isNull);
    });

    for (final c
        in <
          ({
            String name,
            double left,
            double right,
            double expLeft,
            double expRight,
          })
        >[
          (
            name: 'above max',
            left: 0.60,
            right: 0.55,
            expLeft: 320.0,
            expRight: 300.0,
          ),
          (
            name: 'below min',
            left: 0.05,
            right: 0.05,
            expLeft: 220.0,
            expRight: 210.0,
          ),
          (
            name: 'within limits',
            left: 0.22,
            right: 0.20,
            expLeft: 281.6,
            expRight: 256.0,
          ),
        ]) {
      testWidgets('CT-008: fullScreen false clamps cache (${c.name})', (
        tester,
      ) async {
        final storage = DevicePreviewStorage.preferences();
        await tester.runAsync(
          () => storage.save(
            DevicePreviewData(leftPanelRatio: c.left, rightPanelRatio: c.right),
          ),
        );

        await _mount(
          tester,
          storage: storage,
          panelsConfig: const StorybookPanelsConfig(
            fullScreen: false,
            leftPanelMinWidth: 220,
            leftPanelMaxWidth: 320,
            rightPanelMinWidth: 210,
            rightPanelMaxWidth: 300,
          ),
        );

        expect(_width(tester, _leftKey), closeTo(c.expLeft, 2.0));
        expect(_width(tester, _rightKey), closeTo(c.expRight, 2.0));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets(
      'CT-009: Storybook.panelsConfig is forwarded to DevicePreview',
      (tester) async {
        _setViewport(tester, const Size(1280, 800));

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(splashFactory: InkRipple.splashFactory),
            home: const _DefaultStorybook(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TrResizable), findsOneWidget);
        await _dragHandle(tester, _leftHandleX(tester), 300);
        expect(_width(tester, _leftKey), greaterThan(400.0));
        expect(tester.takeException(), isNull);
        await _drainDebounce(tester);

        await tester.pumpWidget(const SizedBox.shrink());
        SharedPreferences.setMockInitialValues({});
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(splashFactory: InkRipple.splashFactory),
            home: const _LimitedStorybook(),
          ),
        );
        await tester.pumpAndSettle();
        await _dragHandle(tester, _leftHandleX(tester), 300);
        expect(_width(tester, _leftKey), lessThanOrEqualTo(320.0));
        expect(tester.takeException(), isNull);
        await _drainDebounce(tester);
      },
    );

    testWidgets(
      'CT-010: < 700px keeps SmallLayout, >= 700px uses TrResizable',
      (tester) async {
        for (final width in [500.0, 699.0]) {
          await _mount(tester, size: Size(width, 800));
          expect(find.byType(DevicePreviewSmallLayout), findsOneWidget);
          expect(find.byType(TrResizable), findsNothing);
          expect(find.byType(DevicePreviewLargeLayout), findsNothing);
          expect(tester.takeException(), isNull);
        }

        await _mount(tester, size: const Size(700, 800));
        expect(find.byType(DevicePreviewSmallLayout), findsNothing);
        expect(find.byType(TrResizable), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _drainDebounce(tester);
      },
    );
  });

  group('T5 DevicePreview optimizations', () {
    testWidgets(
      'CT-002: dragging panel handle emits 0 store notifications and persists ratio on release',
      (tester) async {
        final storage = DevicePreviewStorage.preferences();
        await _mount(tester, storage: storage);

        final store = Provider.of<DevicePreviewStore>(
          tester.element(find.byKey(_previewKey)),
          listen: false,
        );
        var notifications = 0;
        void onNotify() => notifications++;
        store.addListener(onNotify);
        addTearDown(() => store.removeListener(onNotify));

        final initialWidth = _width(tester, _leftKey);
        final gesture = await tester.startGesture(
          Offset(_leftHandleX(tester), 400),
        );
        for (var i = 0; i < 5; i++) {
          await gesture.moveBy(const Offset(20, 0));
          await tester.pump();
        }
        final notificationsDuringDrag = notifications;

        await gesture.up();
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 600));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );

        expect(notificationsDuringDrag, 0);
        expect(_width(tester, _leftKey), greaterThan(initialWidth));
        expect(store.data.leftPanelRatio, isNotNull);

        final saved = await tester.runAsync(storage.load);
        expect(saved, isNotNull);
        expect(
          saved!.leftPanelRatio,
          closeTo(store.data.leftPanelRatio!, 1e-6),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'CT-003: extreme drag respects minWidth without notifications or invalid ratio',
      (tester) async {
        await _mount(
          tester,
          panelsConfig: const StorybookPanelsConfig(leftPanelMinWidth: 220),
        );

        final store = Provider.of<DevicePreviewStore>(
          tester.element(find.byKey(_previewKey)),
          listen: false,
        );
        var notifications = 0;
        void onNotify() => notifications++;
        store.addListener(onNotify);
        addTearDown(() => store.removeListener(onNotify));

        final gesture = await tester.startGesture(
          Offset(_leftHandleX(tester), 400),
        );
        await gesture.moveBy(const Offset(-2000, 0));
        await tester.pump();
        final notificationsDuringDrag = notifications;

        await gesture.up();
        await tester.pumpAndSettle();

        expect(notificationsDuringDrag, 0);
        expect(_width(tester, _leftKey), greaterThanOrEqualTo(220.0));
        expect(store.data.leftPanelRatio, isNotNull);
        expect(store.data.leftPanelRatio!, greaterThan(0.0));
        expect(store.data.leftPanelRatio!, lessThan(1.0));
        expect(tester.takeException(), isNull);

        await _drainDebounce(tester);
      },
    );

    testWidgets(
      'CT-004: large layout has single Navigator per panel and omits popover Navigator on desktop',
      (tester) async {
        await _mount(tester, size: const Size(1280, 800));

        expect(
          find.descendant(
            of: find.byKey(_leftKey),
            matching: find.byType(Navigator),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(_rightKey),
            matching: find.byType(Navigator),
          ),
          findsOneWidget,
        );
        expect(find.byType(DevicePreviewSmallLayout), findsNothing);
        expect(
          find.descendant(
            of: find.byKey(_previewKey),
            matching: find.byType(Navigator),
          ),
          findsOneWidget,
        );
        // Desktop: 1 Navigator in left panel + 1 in right panel + 1 in preview (0 popover).
        expect(
          find.descendant(
            of: find.byType(DevicePreview),
            matching: find.byType(Navigator),
          ),
          findsNWidgets(3),
        );

        tester.view.physicalSize = const Size(500, 800);
        await tester.pumpAndSettle();

        expect(find.byType(DevicePreviewSmallLayout), findsOneWidget);
        expect(find.byKey(_leftKey), findsNothing);
        expect(find.byKey(_rightKey), findsNothing);
        // Mobile: 1 Navigator in preview + 1 popover Navigator.
        expect(
          find.descendant(
            of: find.byType(DevicePreview),
            matching: find.byType(Navigator),
          ),
          findsNWidgets(2),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'CT-005: showToolbar and hideToolbar work inside onPressed and throw without ancestor',
      (tester) async {
        _setViewport(tester, const Size(1280, 800));
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(splashFactory: InkRipple.splashFactory),
            home: DevicePreview(
              storage: DevicePreviewStorage.none(),
              builder: (previewContext) => MaterialApp(
                // ignore: deprecated_member_use
                useInheritedMediaQuery: true,
                theme: ThemeData(splashFactory: InkRipple.splashFactory),
                home: Scaffold(
                  body: Column(
                    children: [
                      ElevatedButton(
                        onPressed: () =>
                            DevicePreview.hideToolbar(previewContext),
                        child: const Text('Hide'),
                      ),
                      ElevatedButton(
                        onPressed: () =>
                            DevicePreview.showToolbar(previewContext),
                        child: const Text('Show'),
                      ),
                    ],
                  ),
                ),
              ),
              toolsPanelRight: ToolsPanelModel(tools: const [DeviceSection()]),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final store = Provider.of<DevicePreviewStore>(
          tester.element(find.byKey(_previewKey)),
          listen: false,
        );
        expect(store.data.isToolbarVisibleRight, isTrue);

        await tester.tap(find.text('Hide'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(store.data.isToolbarVisibleRight, isFalse);

        await tester.tap(find.text('Show'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(store.data.isToolbarVisibleRight, isTrue);

        await _drainDebounce(tester);

        late BuildContext isolatedContext;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (ctx) {
                isolatedContext = ctx;
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        expect(
          () => DevicePreview.showToolbar(isolatedContext),
          throwsA(isA<ProviderNotFoundException>()),
        );
        expect(
          () => DevicePreview.hideToolbar(isolatedContext),
          throwsA(isA<ProviderNotFoundException>()),
        );
      },
    );
  });
}

class _StorybookHost extends StatefulWidget {
  const _StorybookHost({required this.config});

  final StorybookPanelsConfig? config;

  @override
  State<_StorybookHost> createState() => _StorybookHostState();
}

class _StorybookHostState extends Storybook<_StorybookHost> {
  @override
  String get title => 'Host';

  @override
  List<AttributeModel> get attributes => [];

  @override
  String get nameObjectInDisplay => 'Host';

  @override
  Widget buildComponentWidget(BuildContext context) => const SizedBox.shrink();

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom => null;

  @override
  StorybookPanelsConfig? get panelsConfig => widget.config;
}

class _DefaultStorybook extends _StorybookHost {
  const _DefaultStorybook() : super(config: null);
}

class _LimitedStorybook extends _StorybookHost {
  const _LimitedStorybook()
    : super(
        config: const StorybookPanelsConfig(
          fullScreen: false,
          leftPanelMaxWidth: 320,
        ),
      );
}
