import 'package:device_frame/device_frame.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storybook_ds/src/device_preview/state/store.dart';
import 'package:storybook_ds/src/device_preview/storage/storage.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/subsections/device_model.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/subsections/locale.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/system.dart';

Future<DevicePreviewStore> _createInitializedStore() async {
  SharedPreferences.setMockInitialValues({});
  final store = DevicePreviewStore(
    defaultDevice: Devices.ios.iPhone13,
    storage: DevicePreviewStorage.preferences(),
  );
  await store.initialize();
  return store;
}

void main() {
  group('ToolPanel pickers, SystemSection and custom device dialog', () {
    testWidgets(
      'CT-001: LocalePicker virtualizes list with ListView.builder and filters/selects pt_BR',
      (tester) async {
        tester.view.physicalSize = const Size(400, 600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final store = await _createInitializedStore();

        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: store,
            child: const MaterialApp(
              home: LocalePicker(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final listView = tester.widget<ListView>(find.byType(ListView));
        expect(listView.childrenDelegate, isA<SliverChildBuilderDelegate>());

        final mountedTiles = tester.widgetList(find.byType(ListTile)).length;
        expect(mountedTiles, greaterThan(0));
        expect(mountedTiles, lessThan(50));

        await tester.enterText(find.byType(TextField), '  pt_BR  ');
        await tester.pumpAndSettle();

        expect(find.text('pt_BR'), findsOneWidget);
        await tester.tap(find.text('pt_BR'));
        await tester.pumpAndSettle();

        expect(store.data.locale, equals('pt_BR'));

        await tester.pumpWidget(const SizedBox.shrink());
        store.dispose();
      },
    );

    testWidgets(
      'CT-002: LocalePicker renders 0 tiles when search has no match',
      (tester) async {
        final store = await _createInitializedStore();

        final initialLocale = store.data.locale;

        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: store,
            child: const MaterialApp(
              home: LocalePicker(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextField),
          'zzz_locale_inexistente_999',
        );
        await tester.pumpAndSettle();

        expect(find.byType(ListTile), findsNothing);
        expect(tester.takeException(), isNull);
        expect(store.data.locale, equals(initialLocale));

        await tester.pumpWidget(const SizedBox.shrink());
        store.dispose();
      },
    );

    testWidgets(
      'CT-003: _PlatformModelPicker uses ListView.builder and does not rebuild on unrelated store changes',
      (tester) async {
        final store = await _createInitializedStore();

        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: store,
            child: const MaterialApp(
              home: DeviceModelPicker(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final listViewBefore = tester.widget<ListView>(
          find.byType(ListView).first,
        );
        expect(
          listViewBefore.childrenDelegate,
          isA<SliverChildBuilderDelegate>(),
        );

        store.toggleDarkMode();
        await tester.pump();

        final listViewAfter = tester.widget<ListView>(
          find.byType(ListView).first,
        );
        expect(identical(listViewBefore, listViewAfter), isTrue);

        await tester.pumpWidget(const SizedBox.shrink());
        store.dispose();
      },
    );

    testWidgets(
      'CT-004: SystemSection displays active locale and falls back for unknown code',
      (tester) async {
        final store = await _createInitializedStore();

        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: store,
            child: const MaterialApp(
              home: Scaffold(
                body: CustomScrollView(
                  slivers: [
                    SystemSection(),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final expectedPtBrName =
            store.locales.firstWhere((l) => l.code == 'pt_BR').name;

        store.data = store.data.copyWith(locale: 'pt_BR');
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byKey(const Key('locale')),
            matching: find.text(expectedPtBrName),
          ),
          findsOneWidget,
        );

        store.data = store.data.copyWith(locale: 'xx_INVALID');
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byKey(const Key('locale')),
            matching: find.text(store.locales.first.name),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        store.dispose();
      },
    );

    testWidgets(
      'CT-005: custom device size dialog validates range, applies valid width and disposes controller',
      (tester) async {
        final store = await _createInitializedStore();
        store.enableCustomDevice();

        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: store,
            child: const MaterialApp(
              home: DeviceModelPicker(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final widthTile = find.ancestor(
          of: find.text('Width'),
          matching: find.byType(ListTile),
        );
        final initialWidthText =
            store.data.customDevice!.screenSize.width.toString();

        await tester.tap(
          find.descendant(
            of: widthTile,
            matching: find.text(initialWidthText),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Change Width'), findsOneWidget);
        final controller =
            tester.widget<TextFormField>(find.byType(TextFormField)).controller!;

        // Input nao numerico -> erro exato e dialogo permanece aberto
        await tester.enterText(find.byType(TextFormField), 'abc');
        await tester.tap(find.text('Confirm'));
        await tester.pumpAndSettle();

        expect(find.text('Please input only numbers'), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);

        // Input fora do range -> erro exato e dialogo permanece aberto
        await tester.enterText(find.byType(TextFormField), '50');
        await tester.tap(find.text('Confirm'));
        await tester.pumpAndSettle();

        expect(find.text('Invalid range. (128.0 ~ 2688.0)'), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);

        // Input valido -> fecha dialogo, aplica 800.0 e descarta controller
        await tester.enterText(find.byType(TextFormField), '800');
        await tester.tap(find.text('Confirm'));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsNothing);
        expect(store.data.customDevice!.screenSize.width, equals(800.0));
        expect(() => controller.addListener(() {}), throwsFlutterError);

        // Reabrir e fechar via Close sem excecoes
        await tester.tap(
          find.descendant(
            of: widthTile,
            matching: find.text('800.0'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);

        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        store.dispose();
      },
    );
  });
}
