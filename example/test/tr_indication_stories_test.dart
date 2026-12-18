import 'package:example/stories/tr_icon_button_storybook.dart';
import 'package:example/stories/tr_skeleton_storybook.dart';
import 'package:example/stories/tr_step_indicator_storybook.dart';
import 'package:example/stories/tr_tooltip_storybook.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

Widget _wrapWithTramaApp(Widget child) {
  return MaterialApp(
    theme: TrTheme.light(),
    localizationsDelegates: const [TrLocalizations.delegate],
    home: child,
  );
}

void main() {
  testWidgets('TrIconButtonStorybook renderiza um TrIconButton', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapWithTramaApp(const TrIconButtonStorybook()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(TrIconButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TrTooltipStorybook renderiza um TrTooltip', (tester) async {
    await tester.pumpWidget(_wrapWithTramaApp(const TrTooltipStorybook()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(TrTooltip), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TrSkeletonStorybook renderiza um TrSkeleton', (tester) async {
    await tester.pumpWidget(_wrapWithTramaApp(const TrSkeletonStorybook()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(TrSkeleton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TrStepIndicatorStorybook renderiza um TrStepIndicator', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithTramaApp(const TrStepIndicatorStorybook()),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(TrStepIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TrStepIndicatorStorybook expõe atributos de etapas', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithTramaApp(const TrStepIndicatorStorybook()),
    );
    await tester.pump(const Duration(milliseconds: 200));

    final state = tester.state<Storybook<TrStepIndicatorStorybook>>(
      find.byType(TrStepIndicatorStorybook),
    );
    final names = state.attributes.map((a) => a.name).toSet();

    expect(
      names,
      containsAll(<String>['totalSteps', 'currentStep', 'showLabels']),
    );
  });
}
