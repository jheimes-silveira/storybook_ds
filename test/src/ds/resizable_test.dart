import 'package:flutter/gestures.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storybook_ds/ds/resizable/resizable.dart';

void main() {
  group('TrResizableController', () {
    test(
      'CT-001: resizeByPixels and setPairRatio enforce minExtents and '
      'maxExtents while preserving sum == 1.0',
      () {
        final controller = TrResizableController(
          initialRatios: const <double>[0.25, 0.50, 0.25],
          minExtents: const <double>[200.0, 240.0, 200.0],
          maxExtents: const <double>[350.0, 1000.0, 350.0],
        );
        addTearDown(controller.dispose);

        // Expand panel 0 towards 450px -> clamped at maxExtents[0] = 350px.
        controller.resizeByPixels(0, 200.0, 1000.0);
        expect(controller.ratios[0], closeTo(0.35, 1e-12));
        expect(controller.ratios[1], closeTo(0.40, 1e-12));
        expect(controller.ratios[2], closeTo(0.25, 1e-12));
        expect(
          controller.ratios.reduce((a, b) => a + b),
          closeTo(1.0, 1e-12),
        );

        // Expand panel 2 towards 450px -> clamped at maxExtents[2] = 350px.
        controller.resizeByPixels(1, -200.0, 1000.0);
        expect(controller.ratios[0], closeTo(0.35, 1e-12));
        expect(controller.ratios[1], closeTo(0.30, 1e-12));
        expect(controller.ratios[2], closeTo(0.35, 1e-12));
        expect(
          controller.ratios.reduce((a, b) => a + b),
          closeTo(1.0, 1e-12),
        );

        // Shrink panel 0 towards 100px -> clamped at minExtents[0] = 200px.
        controller.setPairRatio(0, 0.10, totalExtent: 1000.0);
        expect(controller.ratios[0], closeTo(0.20, 1e-12));
        expect(controller.ratios[1], closeTo(0.45, 1e-12));
        expect(controller.ratios[2], closeTo(0.35, 1e-12));
        expect(
          controller.ratios.reduce((a, b) => a + b),
          closeTo(1.0, 1e-12),
        );
      },
    );

    test(
      'CT-002: constructor and updateMaxExtents reject invalid maxExtents '
      'with ArgumentError without corrupting active bounds',
      () {
        const minExtents = <double>[200.0, 200.0];
        const invalidCases = <({String label, List<double> values})>[
          (label: 'negative value', values: <double>[-10.0, 500.0]),
          (label: 'NaN value', values: <double>[double.nan, 500.0]),
          (label: 'infinite value', values: <double>[double.infinity, 500.0]),
          (label: 'max less than min', values: <double>[150.0, 500.0]),
        ];

        for (final testCase in invalidCases) {
          expect(
            () => TrResizableController(
              minExtents: minExtents,
              maxExtents: testCase.values,
            ),
            throwsArgumentError,
            reason: 'Constructor must reject ${testCase.label}',
          );
        }

        final controller = TrResizableController(
          initialRatios: const <double>[0.25, 0.75],
          minExtents: minExtents,
          maxExtents: const <double>[350.0, 800.0],
        );
        addTearDown(controller.dispose);

        var notifyCount = 0;
        controller.addListener(() => notifyCount++);

        for (final testCase in invalidCases) {
          expect(
            () => controller.updateMaxExtents(testCase.values),
            throwsArgumentError,
            reason: 'updateMaxExtents must reject ${testCase.label}',
          );
        }
        expect(notifyCount, 0);

        // Previous upper bound (350px) remains active.
        controller.resizeByPixels(0, 500.0, 1000.0);
        expect(controller.ratios[0], closeTo(0.35, 1e-12));
        expect(controller.ratios[1], closeTo(0.65, 1e-12));
        expect(notifyCount, 1);
      },
    );

    test(
      'CT-003: updateMaxExtents updates bounds without notifying listeners '
      'and null removes upper clamping',
      () {
        final controller = TrResizableController(
          initialRatios: const <double>[0.3, 0.7],
          minExtents: const <double>[200.0, 200.0],
        );
        addTearDown(controller.dispose);

        var notifyCount = 0;
        controller.addListener(() => notifyCount++);

        controller.updateMaxExtents(const <double>[400.0, 800.0]);
        expect(notifyCount, 0);
        expect(controller.maxExtentFor(0), 400.0);
        expect(controller.maxExtentFor(1), 800.0);

        controller.resizeByPixels(0, 300.0, 1000.0);
        expect(controller.ratios[0], closeTo(0.40, 1e-12));
        expect(controller.ratios[1], closeTo(0.60, 1e-12));
        expect(notifyCount, 1);

        controller.updateMaxExtents(null);
        expect(notifyCount, 1);
        expect(controller.maxExtentFor(0), isNull);
        expect(controller.maxExtentFor(1), isNull);

        controller.resizeByPixels(0, 500.0, 1000.0);
        expect(controller.ratios[0], closeTo(0.80, 1e-12));
        expect(controller.ratios[1], closeTo(0.20, 1e-12));
        expect(notifyCount, 2);
      },
    );

    test(
      'CT-004: setRatios normalizes proportions to sum 1.0 and notifies '
      'listeners only on effective change',
      () {
        final controller = TrResizableController(
          initialRatios: const <double>[0.25, 0.50, 0.25],
        );
        addTearDown(controller.dispose);

        var notifyCount = 0;
        controller.addListener(() => notifyCount++);

        controller.setRatios(const <double>[2.0, 6.0, 2.0]);
        expect(controller.ratios[0], closeTo(0.2, 1e-12));
        expect(controller.ratios[1], closeTo(0.6, 1e-12));
        expect(controller.ratios[2], closeTo(0.2, 1e-12));
        expect(
          controller.ratios.reduce((a, b) => a + b),
          closeTo(1.0, 1e-12),
        );
        expect(notifyCount, 1);

        // Equivalent unnormalized vector must not notify listeners.
        controller.setRatios(const <double>[1.0, 3.0, 1.0]);
        expect(controller.ratios[0], closeTo(0.2, 1e-12));
        expect(controller.ratios[1], closeTo(0.6, 1e-12));
        expect(controller.ratios[2], closeTo(0.2, 1e-12));
        expect(notifyCount, 1);
      },
    );

    test(
      'CT-005: setRatios rejects invalid inputs without mutating state or '
      'notifying listeners',
      () {
        final controller = TrResizableController(
          initialRatios: const <double>[0.25, 0.50, 0.25],
        );
        addTearDown(controller.dispose);

        var notifyCount = 0;
        controller.addListener(() => notifyCount++);

        const invalidInputs = <({String label, List<double> values})>[
          (label: 'fewer items than panelCount', values: <double>[0.5, 0.5]),
          (
            label: 'more items than panelCount',
            values: <double>[0.25, 0.25, 0.25, 0.25],
          ),
          (label: 'negative entry', values: <double>[-0.1, 0.6, 0.5]),
          (label: 'NaN entry', values: <double>[double.nan, 0.5, 0.5]),
          (
            label: 'infinite entry',
            values: <double>[double.infinity, 0.5, 0.5],
          ),
          (label: 'zero sum', values: <double>[0.0, 0.0, 0.0]),
        ];

        for (final testCase in invalidInputs) {
          expect(
            () => controller.setRatios(testCase.values),
            throwsArgumentError,
            reason: 'setRatios must reject ${testCase.label}',
          );
        }

        expect(controller.ratios, equals(<double>[0.25, 0.50, 0.25]));
        expect(notifyCount, 0);
      },
    );
  });

  group('TrResizable', () {
    Widget buildHarness({
      required double width,
      required double height,
      List<double>? initialRatios,
      List<double>? minExtents,
      List<double>? maxExtents,
      void Function(int index)? onHandleDoubleTap,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: width,
            height: height,
            child: TrResizable(
              initialRatios: initialRatios,
              minExtents: minExtents,
              maxExtents: maxExtents,
              onHandleDoubleTap: onHandleDoubleTap,
              children: const <Widget>[
                SizedBox.expand(key: Key('panel-0')),
                SizedBox.expand(key: Key('panel-1')),
                SizedBox.expand(key: Key('panel-2')),
              ],
            ),
          ),
        ),
      );
    }

    void setSurfaceSize(WidgetTester tester, Size size) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    Future<void> doubleTapFinder(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets(
      'CT-006: double tap on handles invokes onHandleDoubleTap with exact '
      'handle index',
      (tester) async {
        setSurfaceSize(tester, const Size(900, 400));
        final tappedIndices = <int>[];

        await tester.pumpWidget(
          buildHarness(
            width: 900,
            height: 400,
            onHandleDoubleTap: tappedIndices.add,
          ),
        );

        await doubleTapFinder(
          tester,
          find.bySemanticsLabel('Divisor redimensionável 1'),
        );
        await doubleTapFinder(
          tester,
          find.bySemanticsLabel('Divisor redimensionável 2'),
        );

        expect(tappedIndices, equals(<int>[0, 1]));
      },
    );

    testWidgets(
      'CT-007: single tap does not trigger onHandleDoubleTap and double tap '
      'with null callback throws no exception',
      (tester) async {
        setSurfaceSize(tester, const Size(900, 400));
        final tappedIndices = <int>[];

        await tester.pumpWidget(
          buildHarness(
            width: 900,
            height: 400,
            onHandleDoubleTap: tappedIndices.add,
          ),
        );

        final firstHandle = find.bySemanticsLabel('Divisor redimensionável 1');
        await tester.tap(firstHandle);
        await tester.pump(
          kDoubleTapTimeout + const Duration(milliseconds: 50),
        );

        expect(tappedIndices, isEmpty);

        await tester.pumpWidget(
          buildHarness(
            width: 900,
            height: 400,
            onHandleDoubleTap: null,
          ),
        );

        await doubleTapFinder(tester, firstHandle);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'CT-008: horizontal drag respects maxExtents on rendered panel widths',
      (tester) async {
        setSurfaceSize(tester, const Size(1000, 600));
        await tester.pumpWidget(
          buildHarness(
            width: 1000,
            height: 600,
            initialRatios: const <double>[0.25, 0.50, 0.25],
            minExtents: const <double>[200.0, 240.0, 200.0],
            maxExtents: const <double>[320.0, 1000.0, 320.0],
          ),
        );

        await tester.drag(
          find.bySemanticsLabel('Divisor redimensionável 1'),
          const Offset(300.0, 0.0),
        );
        await tester.pumpAndSettle();

        final width0 = tester.getSize(find.byKey(const Key('panel-0'))).width;
        final width1 = tester.getSize(find.byKey(const Key('panel-1'))).width;
        final width2 = tester.getSize(find.byKey(const Key('panel-2'))).width;

        expect(width0, closeTo(320.0, 0.5));
        expect(width1, closeTo(430.0, 0.5));
        expect(width2, closeTo(250.0, 0.5));
        expect(width0 + width1 + width2, closeTo(1000.0, 0.5));
      },
    );

    testWidgets(
      'CT-009: horizontal drag below minimum clamps panel width at minExtents',
      (tester) async {
        setSurfaceSize(tester, const Size(1000, 600));
        await tester.pumpWidget(
          buildHarness(
            width: 1000,
            height: 600,
            initialRatios: const <double>[0.25, 0.50, 0.25],
            minExtents: const <double>[200.0, 240.0, 200.0],
            maxExtents: const <double>[320.0, 1000.0, 320.0],
          ),
        );

        await tester.drag(
          find.bySemanticsLabel('Divisor redimensionável 1'),
          const Offset(-200.0, 0.0),
        );
        await tester.pumpAndSettle();

        final width0 = tester.getSize(find.byKey(const Key('panel-0'))).width;
        final width1 = tester.getSize(find.byKey(const Key('panel-1'))).width;
        final width2 = tester.getSize(find.byKey(const Key('panel-2'))).width;

        expect(width0, closeTo(200.0, 0.5));
        expect(width1, closeTo(550.0, 0.5));
        expect(width2, closeTo(250.0, 0.5));
        expect(width0 + width1 + width2, closeTo(1000.0, 0.5));
      },
    );

    testWidgets(
      'T3 CT-001: onResizeEnd fires once on drag end and keyboard resize',
      (tester) async {
        setSurfaceSize(tester, const Size(800, 400));
        var onResizeEndCount = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 800,
                height: 400,
                child: TrResizable(
                  onResizeEnd: () => onResizeEndCount++,
                  children: const <Widget>[
                    SizedBox.expand(key: Key('panel-0')),
                    SizedBox.expand(key: Key('panel-1')),
                  ],
                ),
              ),
            ),
          ),
        );

        final handleFinder = find.bySemanticsLabel('Divisor redimensionável 1');

        await tester.drag(handleFinder, const Offset(80, 0));
        await tester.pumpAndSettle();

        expect(onResizeEndCount, 1);

        final focusWidget = tester.widget<Focus>(
          find.descendant(
            of: handleFinder,
            matching: find.byType(Focus),
          ),
        );
        focusWidget.focusNode!.requestFocus();
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();

        expect(onResizeEndCount, 2);
      },
    );

    testWidgets(
      'T3 CT-002: onResizeEnd does not fire during intermediate dragUpdate frames',
      (tester) async {
        setSurfaceSize(tester, const Size(800, 400));
        final controller = TrResizableController(
          initialRatios: const <double>[0.50, 0.50],
        );
        addTearDown(controller.dispose);

        var onResizeEndCount = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 800,
                height: 400,
                child: TrResizable(
                  controller: controller,
                  onResizeEnd: () => onResizeEndCount++,
                  children: const <Widget>[
                    SizedBox.expand(key: Key('panel-0')),
                    SizedBox.expand(key: Key('panel-1')),
                  ],
                ),
              ),
            ),
          ),
        );

        final handleFinder = find.bySemanticsLabel('Divisor redimensionável 1');
        final gesture = await tester.startGesture(
          tester.getCenter(handleFinder),
        );

        for (var i = 0; i < 3; i++) {
          await gesture.moveBy(const Offset(20, 0));
          await tester.pump();
          expect(onResizeEndCount, 0);
        }

        expect(controller.ratios[0], greaterThan(0.50));
        expect(onResizeEndCount, 0);

        await gesture.up();
        await tester.pump();

        expect(onResizeEndCount, 1);
      },
    );
  });
}
