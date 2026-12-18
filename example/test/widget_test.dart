import 'package:example/custom_card_storybook.dart';
import 'package:example/main.dart';
import 'package:example/stories/showroom_story_registry.dart';
import 'package:example/stories/tr_button_storybook.dart';
import 'package:example/stories/tr_card_storybook.dart';
import 'package:example/stories/tr_icon_button_storybook.dart';
import 'package:example/stories/tr_text_field_storybook.dart';
import 'package:example/stories/tr_tooltip_storybook.dart';
import 'package:example/theme/showroom_theme_picker_dialog.dart';
import 'package:example/theme/showroom_theme_preset.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: implementation_imports
import 'package:storybook_ds/src/theme/storybook_tool_panel_theme_scope.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('CustomCardStorybook monta sem exceção', (tester) async {
    final errors = <Object>[];
    final previousOnError = FlutterError.onError;
    addTearDown(() => FlutterError.onError = previousOnError);

    FlutterError.onError = (details) {
      errors.add(details.exception);
    };

    await tester.pumpWidget(
      const MaterialApp(home: CustomCardStorybook()),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 300));

    expect(errors, isEmpty, reason: 'Nenhum erro esperado no build inicial.');
  });

  testWidgets(
    'T1 CT-003: ShowroomThemePickerDialog exibe as 3 opções de tema e alternador Claro/Escuro, dispara callbacks e fecha sem exceção',
    (tester) async {
      final errors = <Object>[];
      final previousOnError = FlutterError.onError;
      addTearDown(() => FlutterError.onError = previousOnError);
      FlutterError.onError = (details) {
        errors.add(details.exception);
      };

      final presetChanges = <ShowroomThemePreset>[];
      final brightnessChanges = <Brightness>[];
      final bundle = buildShowroomThemeBundle(
        ShowroomThemePreset.tramaDefault,
        Brightness.light,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: bundle.themeData,
          localizationsDelegates: const [TrLocalizations.delegate],
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    showDialog<void>(
                      context: context,
                      builder: (_) => ShowroomThemePickerDialog(
                        initialPreset: ShowroomThemePreset.tramaDefault,
                        initialBrightness: Brightness.light,
                        onPresetChanged: presetChanges.add,
                        onBrightnessChanged: brightnessChanges.add,
                      ),
                    );
                  },
                  child: const Text('Abrir tema'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir tema'));
      await tester.pumpAndSettle();

      expect(find.text('Trama Padrão'), findsOneWidget);
      expect(find.text('Oceano'), findsOneWidget);
      expect(find.text('Terracota'), findsOneWidget);
      expect(find.text('Claro'), findsOneWidget);
      expect(find.text('Escuro'), findsOneWidget);

      await tester.tap(find.text('Oceano'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Escuro'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Fechar'));
      await tester.pumpAndSettle();

      expect(presetChanges, equals([ShowroomThemePreset.ocean]));
      expect(brightnessChanges, equals([Brightness.dark]));
      expect(find.byType(ShowroomThemePickerDialog), findsNothing);
      expect(errors, isEmpty);
    },
  );

  testWidgets(
    'T1 CT-004: ShowroomThemePickerDialog fechado sem alterações não dispara callbacks de tema ou brightness',
    (tester) async {
      final errors = <Object>[];
      final previousOnError = FlutterError.onError;
      addTearDown(() => FlutterError.onError = previousOnError);
      FlutterError.onError = (details) {
        errors.add(details.exception);
      };

      final presetChanges = <ShowroomThemePreset>[];
      final brightnessChanges = <Brightness>[];
      final bundle = buildShowroomThemeBundle(
        ShowroomThemePreset.ocean,
        Brightness.dark,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: bundle.themeData,
          localizationsDelegates: const [TrLocalizations.delegate],
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    showDialog<void>(
                      context: context,
                      builder: (_) => ShowroomThemePickerDialog(
                        initialPreset: ShowroomThemePreset.ocean,
                        initialBrightness: Brightness.dark,
                        onPresetChanged: presetChanges.add,
                        onBrightnessChanged: brightnessChanges.add,
                      ),
                    );
                  },
                  child: const Text('Abrir tema'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir tema'));
      await tester.pumpAndSettle();

      expect(find.byType(ShowroomThemePickerDialog), findsOneWidget);

      await tester.tap(find.byTooltip('Fechar'));
      await tester.pumpAndSettle();

      expect(presetChanges.length, equals(0));
      expect(brightnessChanges.length, equals(0));
      expect(find.byType(ShowroomThemePickerDialog), findsNothing);
      expect(errors, isEmpty);
    },
  );

  test(
    'CT-001: showroomStories expõe 10 stories em 4 grupos com TrButton como inicial',
    () {
      expect(showroomStories.length, equals(10));
      expect(showroomStories.first.label, equals('TrButton'));

      final formsLabels = showroomStories
          .where((e) => e.group == ShowroomStoryGroup.forms)
          .map((e) => e.label)
          .toList();
      final surfaceLabels = showroomStories
          .where((e) => e.group == ShowroomStoryGroup.surface)
          .map((e) => e.label)
          .toList();
      final indicationLabels = showroomStories
          .where((e) => e.group == ShowroomStoryGroup.indication)
          .map((e) => e.label)
          .toList();
      final referenceLabels = showroomStories
          .where((e) => e.group == ShowroomStoryGroup.reference)
          .map((e) => e.label)
          .toList();

      expect(
        formsLabels,
        equals(['TrButton', 'TrTextField', 'TrIconButton']),
      );
      expect(
        surfaceLabels,
        equals(['TrCard', 'TrAlert', 'TrBadge']),
      );
      expect(
        indicationLabels,
        equals(['TrTooltip', 'TrSkeleton', 'TrStepIndicator']),
      );
      expect(referenceLabels, equals(['CustomCard']));
    },
  );

  test(
    'CT-002: showroomStories impede IDs duplicados/vazios e faz fallback seguro',
    () {
      final ids = showroomStories.map((e) => e.id).toList();
      expect(ids.toSet().length, equals(10));
      for (final id in ids) {
        expect(id.trim().isNotEmpty, isTrue);
      }

      final resolved = resolveShowroomStory('story_inexistente_xyz');
      expect(resolved.label, equals('TrButton'));
      expect(resolved.id, equals(showroomStories.first.id));
    },
  );

  testWidgets(
    'CT-003: StorybookDemoApp inicia em tela larga com TrSidebar fixa e TrButtonStorybook',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));

      await tester.pumpWidget(const StorybookDemoApp());
      await tester.pumpAndSettle();

      expect(find.byType(TrSidebar), findsOneWidget);
      final sidebar = find.byType(TrSidebar);
      expect(
        find.descendant(of: sidebar, matching: find.text('Formulário')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sidebar, matching: find.text('Superfície')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sidebar, matching: find.text('Indicação')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sidebar, matching: find.text('Referência')),
        findsOneWidget,
      );
      expect(find.byType(TrButtonStorybook), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'CT-004: Em tela estreita (< 700px) TrSidebar não fica fixa e botão de drawer aparece',
    (tester) async {
      for (final width in [390.0, 699.0]) {
        _setViewport(tester, Size(width, 844));

        await tester.pumpWidget(const StorybookDemoApp());
        await tester.pumpAndSettle();

        expect(find.byType(TrSidebar), findsNothing);
        expect(find.byType(TrButtonStorybook), findsOneWidget);
        expect(find.byTooltip('Abrir menu'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'CT-005: Botão de esconder oculta totalmente TrSidebar e botão discreto a restaura',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));

      await tester.pumpWidget(const StorybookDemoApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Ocultar barra lateral'));
      await tester.pumpAndSettle();

      expect(find.byType(TrSidebar), findsNothing);
      expect(find.byTooltip('Abrir barra lateral'), findsOneWidget);

      await tester.tap(find.byTooltip('Abrir barra lateral'));
      await tester.pumpAndSettle();

      expect(find.byType(TrSidebar), findsOneWidget);
      expect(find.byTooltip('Abrir barra lateral'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'CT-006: Exclusividade mútua entre TrSidebar visível e botão discreto de reabertura',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));

      await tester.pumpWidget(const StorybookDemoApp());
      await tester.pumpAndSettle();

      expect(find.byType(TrSidebar), findsOneWidget);
      expect(find.byTooltip('Abrir barra lateral'), findsNothing);

      await tester.tap(find.byTooltip('Ocultar barra lateral'));
      await tester.pumpAndSettle();

      expect(find.byType(TrSidebar), findsNothing);
      expect(find.text('Referência'), findsNothing);
      expect(find.byTooltip('Abrir barra lateral'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'CT-007: Em tela estreita abrir drawer exibe TrSidebar e selecionar TrCard troca story e fecha drawer',
    (tester) async {
      _setViewport(tester, const Size(390, 844));

      await tester.pumpWidget(const StorybookDemoApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Abrir menu'));
      await tester.pumpAndSettle();

      expect(find.byType(Drawer), findsOneWidget);
      expect(find.byType(TrSidebar), findsOneWidget);

      await tester.tap(find.descendant(
        of: find.byType(TrSidebar),
        matching: find.text('TrCard'),
      ));
      await tester.pumpAndSettle();

      expect(find.byType(TrCardStorybook), findsOneWidget);
      expect(find.byType(Drawer), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'CT-008: Selecionar Oceano + Escuro sincroniza ThemeData, TrTheme, StorybookTheme e StorybookToolPanelThemeScope',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));

      await tester.pumpWidget(const StorybookDemoApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Alterar tema'));
      await tester.pumpAndSettle();

      expect(find.byType(ShowroomThemePickerDialog), findsOneWidget);

      await tester.tap(find.text('Oceano'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Escuro'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Fechar'));
      await tester.pumpAndSettle();

      expect(find.byType(ShowroomThemePickerDialog), findsNothing);

      final expectedBundle = buildShowroomThemeBundle(
        ShowroomThemePreset.ocean,
        Brightness.dark,
      );
      final storyContext = tester.element(find.byType(TrButtonStorybook));
      final innerStoryContext = tester.element(find.byType(TrButton));
      final theme = Theme.of(storyContext);

      expect(theme.brightness, equals(Brightness.dark));
      expect(
        theme.colorScheme.primary,
        equals(expectedBundle.themeData.colorScheme.primary),
      );
      expect(theme.extension<TrTheme>(), isNotNull);
      expect(theme.extension<StorybookTheme>(), isNotNull);
      expect(
        StorybookThemeScope.of(innerStoryContext),
        equals(expectedBundle.themeData.extension<StorybookTheme>()),
      );
      expect(
        StorybookToolPanelThemeScope.of(innerStoryContext),
        equals(expectedBundle.toolPanelTheme),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'CT-009: Fechar ShowroomThemePickerDialog sem alterar preserva tema inicial',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));

      await tester.pumpWidget(const StorybookDemoApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Alterar tema'));
      await tester.pumpAndSettle();

      expect(find.byType(ShowroomThemePickerDialog), findsOneWidget);

      await tester.tap(find.byTooltip('Fechar'));
      await tester.pumpAndSettle();

      expect(find.byType(ShowroomThemePickerDialog), findsNothing);

      final initialBundle = buildShowroomThemeBundle(
        ShowroomThemePreset.tramaDefault,
        Brightness.light,
      );
      final storyContext = tester.element(find.byType(TrButtonStorybook));
      final theme = Theme.of(storyContext);

      expect(theme.brightness, equals(Brightness.light));
      expect(
        theme.colorScheme.primary,
        equals(initialBundle.themeData.colorScheme.primary),
      );
      expect(
        StorybookToolPanelThemeScope.of(storyContext),
        equals(initialBundle.toolPanelTheme),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'CT-010: Navegação sequencial por stories do menu troca componente sem exceções',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));

      await tester.pumpWidget(const StorybookDemoApp());
      await tester.pumpAndSettle();

      final steps = <(String, Type)>[
        ('TrTextField', TrTextFieldStorybook),
        ('TrIconButton', TrIconButtonStorybook),
        ('TrCard', TrCardStorybook),
        ('TrTooltip', TrTooltipStorybook),
        ('CustomCard', CustomCardStorybook),
        ('TrButton', TrButtonStorybook),
      ];

      for (final (label, expectedType) in steps) {
        final itemFinder = find.descendant(
          of: find.byType(TrSidebar),
          matching: find.text(label),
        );
        await tester.ensureVisible(itemFinder);
        await tester.tap(itemFinder);
        await tester.pumpAndSettle();

        expect(
          find.byType(expectedType),
          findsOneWidget,
          reason: 'Esperava $expectedType após selecionar $label.',
        );
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'AppBar exibe controles da sidebar, seletor de tema e alternância direta Claro/Escuro',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));

      await tester.pumpWidget(const StorybookDemoApp());
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byTooltip('Ocultar barra lateral'), findsOneWidget);
      expect(find.byTooltip('Alterar tema'), findsOneWidget);
      expect(find.byTooltip('Alternar para modo escuro'), findsOneWidget);

      await tester.tap(find.byTooltip('Alternar para modo escuro'));
      await tester.pumpAndSettle();

      var storyContext = tester.element(find.byType(TrButtonStorybook));
      expect(Theme.of(storyContext).brightness, equals(Brightness.dark));
      expect(find.byTooltip('Alternar para modo claro'), findsOneWidget);

      await tester.tap(find.byTooltip('Alternar para modo claro'));
      await tester.pumpAndSettle();

      storyContext = tester.element(find.byType(TrButtonStorybook));
      expect(Theme.of(storyContext).brightness, equals(Brightness.light));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'StorybookDemoApp renderiza AppBar e TrSidebar sem erro em locale pt_BR',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      tester.platformDispatcher.localeTestValue = const Locale('pt', 'BR');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);

      await tester.pumpWidget(const StorybookDemoApp());
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byType(TrSidebar), findsOneWidget);
      expect(find.byType(TrButtonStorybook), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Trocar de componente exibe indicador de loading e revela a nova story após carregar',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));

      await tester.pumpWidget(const StorybookDemoApp());
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(
        of: find.byType(TrSidebar),
        matching: find.text('TrCard'),
      ));
      await tester.pump();

      expect(find.text('Carregando TrCard...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.text('Carregando TrCard...'), findsNothing);
      expect(find.byType(TrCardStorybook), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
