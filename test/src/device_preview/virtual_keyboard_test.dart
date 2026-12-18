import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storybook_ds/src/device_preview/device_preview.dart';
import 'package:storybook_ds/src/device_preview/model/tools_panel_model.dart';
import 'package:storybook_ds/src/device_preview/state/store.dart';
import 'package:storybook_ds/src/device_preview/storage/storage.dart';
import 'package:storybook_ds/src/device_preview/views/keyboard/storybook_virtual_keyboard.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/device.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/right_panel_rail_actions.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('keyboard body shows readable labels in dark and light',
      (tester) async {
    for (final dark in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(360, 640)),
            child: StorybookVirtualKeyboard(
              isEnabled: true,
              isDarkMode: dark,
              transitionDuration: Duration.zero,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      await tester.pump();

      for (final label in ['Q', 'W', 'A', 'Z', 'M', '123', 'space', 'return']) {
        expect(find.text(label), findsOneWidget);
      }

      final q = tester.widget<Text>(find.text('Q'));
      expect(q.style?.fontWeight, FontWeight.w600);
      expect(q.style?.fontSize, greaterThanOrEqualTo(14));
      expect(q.style?.fontSize, lessThanOrEqualTo(18));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('DevicePreview toggling keyboard updates viewInsets',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: DevicePreview(
          storage: DevicePreviewStorage.none(),
          builder: (_) => const MaterialApp(
            useInheritedMediaQuery: true,
            home: SizedBox.shrink(),
          ),
          toolsPanelRight: ToolsPanelModel(
            tools: const [DeviceSection()],
            railActionsBuilder: (ctx) => buildRightPanelRailActions(
              ctx,
              const RightPanelRailSections(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final store = Provider.of<DevicePreviewStore>(
      tester.element(find.byKey(const Key('preview'))),
      listen: false,
    );
    expect(store.data.isVirtualKeyboardVisible, isFalse);

    await tester.tap(find.byKey(const Key('panel-toggle-right')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('panel-rail-right-keyboard')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 450));

    expect(store.data.isVirtualKeyboardVisible, isTrue);

    final mediaQueries = tester.widgetList<MediaQuery>(
      find.descendant(
        of: find.byKey(const Key('preview')),
        matching: find.byType(MediaQuery),
      ),
    );
    final withInsets = mediaQueries.firstWhere(
      (mq) => mq.data.viewInsets.bottom >= StorybookVirtualKeyboard.minHeight,
    );
    expect(withInsets.data.padding.bottom, 0);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('all rows fit within 214px on narrow device width',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(280, 640)),
          child: StorybookVirtualKeyboard(
            isEnabled: true,
            isDarkMode: true,
            transitionDuration: Duration.zero,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('return'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('mediaQuery helper matches device_frame semantics', () {
    const base = MediaQueryData(
      size: Size(360, 640),
      padding: EdgeInsets.only(bottom: 12),
    );
    final updated = StorybookVirtualKeyboard.mediaQuery(base);
    expect(updated.viewInsets.bottom, 214 + 12);
    expect(updated.padding.bottom, 0);
  });
}
