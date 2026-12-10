import 'package:example/stories/tr_alert_storybook.dart';
import 'package:example/stories/tr_badge_storybook.dart';
import 'package:example/stories/tr_card_storybook.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

ThemeData _buildTestTheme() {
  return ThemeData.light(useMaterial3: true).copyWith(
    extensions: <ThemeExtension<dynamic>>[
      TrTheme(
        colors: TrColors.light(),
        typography: TrTypography.regular(),
        spacing: TrSpacing.regular(),
        borderRadius: TrBorderRadius.regular(),
        shadows: TrShadows.regular(),
      ),
    ],
  );
}

Future<List<FlutterErrorDetails>> _pumpStory(
  WidgetTester tester,
  Widget story,
) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final errors = <FlutterErrorDetails>[];
  final originalOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    errors.add(details);
  };
  addTearDown(() {
    FlutterError.onError = originalOnError;
  });

  await tester.pumpWidget(
    MaterialApp(
      theme: _buildTestTheme(),
      localizationsDelegates: const [
        TrLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      home: story,
    ),
  );
  await tester.pumpAndSettle();
  return errors;
}

void _setAttributeValue<T extends StatefulWidget>(
  Storybook<T> state,
  String name,
  dynamic value,
) {
  final attr = state.attributes.firstWhere((a) => a.name == name);
  attr.selectedValue = value == null ? null : VariableOption(value: value);
  // ignore: invalid_use_of_protected_member
  state.setState(() {});
}

void _selectConstructor<T extends StatefulWidget>(
  Storybook<T> state,
  String constructorName,
) {
  state.selectedConstructor = constructorName;
  // ignore: invalid_use_of_protected_member
  state.setState(() {});
}

String _snippetOf<T extends StatefulWidget>(Storybook<T> state) {
  // ignore: invalid_use_of_protected_member
  return state.updatePreviewCode(
    state.attributes,
    selectedConstructor: state.selectedConstructor,
  );
}

void main() {
  group('TrCardStorybook', () {
    testWidgets(
      'CT-001: alterna entre construtor padrão e .raw e reflete knobs de title/subtitle/elevation/onTap',
      (tester) async {
        final errors = await _pumpStory(tester, const TrCardStorybook());
        final state = tester.state<Storybook<TrCardStorybook>>(
          find.byType(TrCardStorybook),
        );

        final attrNames = state.attributes.map((a) => a.name).toSet();
        expect(
          attrNames,
          containsAll(<String>['title', 'subtitle', 'elevation', 'onTap']),
        );
        expect(find.byType(TrCard), findsOneWidget);

        _setAttributeValue(state, 'title', 'Resumo da conta');
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(TrCard),
            matching: find.text('Resumo da conta'),
          ),
          findsOneWidget,
        );

        _selectConstructor(state, 'raw');
        await tester.pumpAndSettle();

        expect(find.byType(TrCard), findsOneWidget);
        expect(_snippetOf(state), contains('TrCard.raw'));
        expect(errors, isEmpty);
      },
    );

    testWidgets(
      'CT-002: com subtitle nulo e onTap desabilitado renderiza sem exceções',
      (tester) async {
        final errors = await _pumpStory(tester, const TrCardStorybook());
        final state = tester.state<Storybook<TrCardStorybook>>(
          find.byType(TrCardStorybook),
        );

        _setAttributeValue(state, 'subtitle', null);
        _setAttributeValue(state, 'onTap', null);
        await tester.pumpAndSettle();

        final cardFinder = find.byType(TrCard);
        expect(cardFinder, findsOneWidget);
        expect(tester.widget<TrCard>(cardFinder).onTap, isNull);

        await tester.tap(cardFinder);
        await tester.pumpAndSettle();

        expect(cardFinder, findsOneWidget);
        expect(errors, isEmpty);
      },
    );
  });

  group('TrAlertStorybook', () {
    testWidgets(
      'CT-003: alterna entre construtor padrão e factories .success(), .warning() e .destructive()',
      (tester) async {
        final errors = await _pumpStory(tester, const TrAlertStorybook());
        final state = tester.state<Storybook<TrAlertStorybook>>(
          find.byType(TrAlertStorybook),
        );

        final attrNames = state.attributes.map((a) => a.name).toSet();
        expect(attrNames, containsAll(<String>['title', 'subtitle', 'variant']));
        expect(find.byType(TrAlert), findsOneWidget);

        for (final factory in const ['success', 'warning', 'destructive']) {
          _selectConstructor(state, factory);
          await tester.pumpAndSettle();

          expect(find.byType(TrAlert), findsOneWidget);
          expect(_snippetOf(state), contains('TrAlert.$factory'));
        }

        expect(errors, isEmpty);
      },
    );

    testWidgets(
      'CT-004: com subtitle nulo/vazio mantém title visível sem exceções',
      (tester) async {
        final errors = await _pumpStory(tester, const TrAlertStorybook());
        final state = tester.state<Storybook<TrAlertStorybook>>(
          find.byType(TrAlertStorybook),
        );

        _setAttributeValue(state, 'title', 'Atenção');
        _setAttributeValue(state, 'subtitle', null);
        await tester.pumpAndSettle();

        expect(find.byType(TrAlert), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(TrAlert),
            matching: find.text('Atenção'),
          ),
          findsOneWidget,
        );
        expect(errors, isEmpty);
      },
    );
  });

  group('TrBadgeStorybook', () {
    testWidgets(
      'CT-005: renderiza TrBadge e atualiza rótulo e variante via knobs',
      (tester) async {
        final errors = await _pumpStory(tester, const TrBadgeStorybook());
        final state = tester.state<Storybook<TrBadgeStorybook>>(
          find.byType(TrBadgeStorybook),
        );

        final attrNames = state.attributes.map((a) => a.name).toSet();
        expect(attrNames, containsAll(<String>['label', 'variant']));

        _setAttributeValue(state, 'label', 'Novo');
        _setAttributeValue(state, 'variant', TrBadgeVariant.destructive);
        await tester.pumpAndSettle();

        final badgeFinder = find.byType(TrBadge);
        expect(badgeFinder, findsOneWidget);
        expect(
          find.descendant(of: badgeFinder, matching: find.text('Novo')),
          findsOneWidget,
        );
        expect(
          tester.widget<TrBadge>(badgeFinder).variant,
          TrBadgeVariant.destructive,
        );

        final snippet = _snippetOf(state);
        expect(snippet, contains('TrBadge'));
        expect(snippet, contains('Novo'));
        expect(errors, isEmpty);
      },
    );

    testWidgets(
      'CT-006: com rótulo vazio renderiza sem exceções ou overflow',
      (tester) async {
        final errors = await _pumpStory(tester, const TrBadgeStorybook());
        final state = tester.state<Storybook<TrBadgeStorybook>>(
          find.byType(TrBadgeStorybook),
        );

        _setAttributeValue(state, 'label', '');
        await tester.pumpAndSettle();

        expect(find.byType(TrBadge), findsOneWidget);
        expect(errors, isEmpty);
      },
    );

    testWidgets(
      'CT-007: aplica opções reais de edição (leading, trailing, stylePreset, semanticsLabel) e alterna contextos',
      (tester) async {
        final errors = await _pumpStory(tester, const TrBadgeStorybook());
        final state = tester.state<Storybook<TrBadgeStorybook>>(
          find.byType(TrBadgeStorybook),
        );

        final attrNames = state.attributes.map((a) => a.name).toSet();
        expect(
          attrNames,
          containsAll(<String>[
            'label',
            'variant',
            'leading',
            'trailing',
            'stylePreset',
            'semanticsLabel',
          ]),
        );

        _setAttributeValue(state, 'leading', TrBadgeLeadingOption.check);
        _setAttributeValue(state, 'trailing', TrBadgeTrailingOption.close);
        _setAttributeValue(state, 'stylePreset', TrBadgeStylePreset.success);
        _setAttributeValue(state, 'semanticsLabel', 'Status aprovado');
        await tester.pumpAndSettle();

        final badge = tester.widget<TrBadge>(find.byType(TrBadge));
        expect(badge.leading, isNotNull);
        expect(badge.trailing, isNotNull);
        expect(badge.style, isNotNull);
        expect(badge.semanticsLabel, 'Status aprovado');

        await tester.tap(find.text('Item de lista'));
        await tester.pumpAndSettle();
        expect(find.text('Fatura #2026-041'), findsOneWidget);
        expect(find.byType(TrBadge), findsOneWidget);

        await tester.tap(find.text('Perfil / plano'));
        await tester.pumpAndSettle();
        expect(find.text('Mariana Silva'), findsOneWidget);
        expect(find.byType(TrBadge), findsOneWidget);

        await tester.tap(find.text('Isolado'));
        await tester.pumpAndSettle();
        expect(find.byType(TrBadge), findsOneWidget);

        expect(errors, isEmpty);
      },
    );
  });
}
