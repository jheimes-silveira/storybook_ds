import 'package:example/stories/tr_button_storybook.dart';
import 'package:example/stories/tr_text_field_storybook.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

Widget _wrapWithTramaApp(Widget child) {
  return MaterialApp(
    theme: TrTheme.light(),
    localizationsDelegates: const [
      TrLocalizations.delegate,
    ],
    home: child,
  );
}

void _configureDesktopViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

({List<Object> errors, VoidCallback restore}) _captureFlutterErrors() {
  final errors = <Object>[];
  final previousOnError = FlutterError.onError;
  var restored = false;
  void restore() {
    if (!restored) {
      restored = true;
      FlutterError.onError = previousOnError;
    }
  }

  addTearDown(restore);
  FlutterError.onError = (details) {
    errors.add(details.exception);
  };
  return (errors: errors, restore: restore);
}

void _setAttributeValue(
  Storybook<StatefulWidget> state,
  String name,
  dynamic value,
) {
  final attr = state.attributes.firstWhere((a) => a.name == name);
  attr.selectedValue = value == null ? null : VariableOption(value: value);
  state.controller.attributes = List<AttributeModel>.from(state.attributes);
}

void main() {
  testWidgets(
    'CT-001: TrButtonStorybook monta e expõe construtores e knobs',
    (tester) async {
      _configureDesktopViewport(tester);
      final captured = _captureFlutterErrors();

      await tester.pumpWidget(_wrapWithTramaApp(const TrButtonStorybook()));
      await tester.pump(const Duration(milliseconds: 200));

      final state = tester.state<Storybook<TrButtonStorybook>>(
        find.byType(TrButtonStorybook),
      );
      final attributeNames = state.attributes.map((a) => a.name).toSet();
      final builders = state.attributes.expand((a) => a.builders).toSet();
      captured.restore();

      expect(captured.errors, isEmpty);
      expect(find.byType(TrButton), findsOneWidget);
      expect(
        attributeNames,
        containsAll(<String>['variant', 'label', 'isLoading', 'enabled']),
      );
      expect(builders, containsAll(<String>['', 'icon']));
    },
  );

  testWidgets(
    'CT-002: TrButtonStorybook bloqueia ação com enabled=false ou isLoading=true',
    (tester) async {
      _configureDesktopViewport(tester);
      final captured = _captureFlutterErrors();

      await tester.pumpWidget(_wrapWithTramaApp(const TrButtonStorybook()));
      await tester.pump(const Duration(milliseconds: 200));

      final state = tester.state<Storybook<TrButtonStorybook>>(
        find.byType(TrButtonStorybook),
      );

      // enabled = false
      _setAttributeValue(state, 'enabled', false);
      await tester.pump(const Duration(milliseconds: 100));
      final disabledButton = tester.widget<TrButton>(find.byType(TrButton));

      // enabled = true, isLoading = true
      _setAttributeValue(state, 'enabled', true);
      _setAttributeValue(state, 'isLoading', true);
      await tester.pump(const Duration(milliseconds: 100));
      final loadingButton = tester.widget<TrButton>(find.byType(TrButton));
      captured.restore();

      expect(disabledButton.enabled, isFalse);
      expect(loadingButton.enabled, isTrue);
      expect(loadingButton.isLoading, isTrue);
      expect(captured.errors, isEmpty);
    },
  );

  testWidgets(
    'CT-003: TrButtonStorybook alterna para .icon e edita label atualizando widget e snippet',
    (tester) async {
      _configureDesktopViewport(tester);
      final captured = _captureFlutterErrors();

      await tester.pumpWidget(_wrapWithTramaApp(const TrButtonStorybook()));
      await tester.pump(const Duration(milliseconds: 200));

      final state = tester.state<Storybook<TrButtonStorybook>>(
        find.byType(TrButtonStorybook),
      );

      state.selectedConstructor = 'icon';
      _setAttributeValue(state, 'label', 'Confirmar envio');
      await tester.pump(const Duration(milliseconds: 100));

      // ignore: invalid_use_of_protected_member
      final snippet = state.updatePreviewCode(
        state.attributes,
        selectedConstructor: state.selectedConstructor,
      );
      captured.restore();

      expect(
        find.descendant(
          of: find.byType(TrButton),
          matching: find.text('Confirmar envio'),
        ),
        findsOneWidget,
      );
      expect(snippet, contains('TrButton.icon'));
      expect(snippet, contains('Confirmar envio'));
      expect(captured.errors, isEmpty);
    },
  );

  testWidgets(
    'CT-004: TrButtonStorybook com label vazio renderiza sem exceção',
    (tester) async {
      _configureDesktopViewport(tester);
      final captured = _captureFlutterErrors();

      await tester.pumpWidget(_wrapWithTramaApp(const TrButtonStorybook()));
      await tester.pump(const Duration(milliseconds: 200));

      final state = tester.state<Storybook<TrButtonStorybook>>(
        find.byType(TrButtonStorybook),
      );

      _setAttributeValue(state, 'label', '');
      await tester.pump(const Duration(milliseconds: 100));
      captured.restore();

      expect(find.byType(TrButton), findsOneWidget);
      expect(captured.errors, isEmpty);
    },
  );

  testWidgets(
    'CT-005: TrTextFieldStorybook alterna entre padrão e factories (.cpf, .phone, .email, .password)',
    (tester) async {
      _configureDesktopViewport(tester);
      final captured = _captureFlutterErrors();

      await tester.pumpWidget(_wrapWithTramaApp(const TrTextFieldStorybook()));
      await tester.pump(const Duration(milliseconds: 200));

      final state = tester.state<Storybook<TrTextFieldStorybook>>(
        find.byType(TrTextFieldStorybook),
      );
      final attributeNames = state.attributes.map((a) => a.name).toSet();

      final snippetsByConstructor = <String, String>{};
      final countByConstructor = <String, int>{};

      for (final constructor in const [
        '',
        'cpf',
        'phone',
        'email',
        'password'
      ]) {
        state.selectedConstructor = constructor;
        await tester.pump(const Duration(milliseconds: 100));

        countByConstructor[constructor] =
            find.byType(TrTextField).evaluate().length;
        // ignore: invalid_use_of_protected_member
        snippetsByConstructor[constructor] = state.updatePreviewCode(
          state.attributes,
          selectedConstructor: state.selectedConstructor,
        );
      }
      captured.restore();

      expect(
        attributeNames,
        containsAll(<String>['label', 'hint', 'error', 'clearable', 'enabled']),
      );
      expect(captured.errors, isEmpty);

      for (final constructor in const [
        '',
        'cpf',
        'phone',
        'email',
        'password'
      ]) {
        expect(countByConstructor[constructor], equals(1));
        final expectedPrefix =
            constructor.isEmpty ? 'TrTextField(' : 'TrTextField.$constructor(';
        expect(
          snippetsByConstructor[constructor],
          contains(expectedPrefix),
          reason: 'Snippet deve conter "$expectedPrefix".',
        );
      }
    },
  );

  testWidgets(
    'CT-006: TrTextFieldStorybook exibe erro e bloqueia digitação com enabled=false',
    (tester) async {
      _configureDesktopViewport(tester);
      final captured = _captureFlutterErrors();

      await tester.pumpWidget(_wrapWithTramaApp(const TrTextFieldStorybook()));
      await tester.pump(const Duration(milliseconds: 200));

      final state = tester.state<Storybook<TrTextFieldStorybook>>(
        find.byType(TrTextFieldStorybook),
      );

      // Passo 1: preencher knob 'error' com 'CPF inválido'
      _setAttributeValue(state, 'error', 'CPF inválido');
      await tester.pump(const Duration(milliseconds: 100));
      final errorCountWhileEnabled = find
          .descendant(
            of: find.byType(TrTextField),
            matching: find.text('CPF inválido'),
          )
          .evaluate()
          .length;

      // Passo 2: alternar knob 'enabled' para false e tentar digitar '123456'
      _setAttributeValue(state, 'enabled', false);
      await tester.pump(const Duration(milliseconds: 100));

      final innerTextField = find.descendant(
        of: find.byType(TrTextField),
        matching: find.byType(TextField),
      );
      await tester.enterText(innerTextField.first, '123456');
      await tester.pump(const Duration(milliseconds: 100));
      captured.restore();

      expect(errorCountWhileEnabled, equals(1));
      expect(find.text('123456'), findsNothing);
      expect(captured.errors, isEmpty);
    },
  );
}
