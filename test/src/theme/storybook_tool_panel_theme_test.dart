import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storybook_ds/src/theme/storybook_tool_panel_theme.dart';
import 'package:storybook_ds/src/theme/storybook_tool_panel_theme_scope.dart';

import 'package:storybook_ds/storybook_ds.dart' as public_api;

void main() {
  group('StorybookToolPanelTheme', () {
    test('CT-001: defaults expoe overrides nulos', () {
      const t = StorybookToolPanelTheme.defaults;

      expect(t.backgroundColor, isNull);
      expect(t.textColor, isNull);
      expect(t.iconColor, isNull);
      expect(t.borderColor, isNull);
      expect(t.textStyle, isNull);
      expect(t.titleStyle, isNull);
      expect(t.appBarTitle, isNull);
      expect(t.dividerColor, isNull);

      expect(t.borderWidth, 0.0);
      expect(t.borderRadius, BorderRadius.zero);
      expect(t.showDivider, isFalse);
      expect(t.dividerThickness, 1.0);

      expect(t, const StorybookToolPanelTheme());
    });

    test('CT-002: construtor armazena valores fornecidos', () {
      const textStyle = TextStyle(fontSize: 14);
      const titleStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w700);
      const borderRadius = BorderRadius.all(Radius.circular(12));

      const t = StorybookToolPanelTheme(
        backgroundColor: Color(0xFF112233),
        textColor: Color(0xFF445566),
        iconColor: Color(0xFF778899),
        borderColor: Color(0xFFAABBCC),
        borderWidth: 2.5,
        borderRadius: borderRadius,
        textStyle: textStyle,
        titleStyle: titleStyle,
        appBarTitle: 'Painel',
        showDivider: true,
        dividerColor: Color(0xFF010203),
        dividerThickness: 3.0,
      );

      expect(t.backgroundColor, const Color(0xFF112233));
      expect(t.textColor, const Color(0xFF445566));
      expect(t.iconColor, const Color(0xFF778899));
      expect(t.borderColor, const Color(0xFFAABBCC));
      expect(t.borderWidth, 2.5);
      expect(t.borderRadius, borderRadius);
      expect(t.textStyle, textStyle);
      expect(t.titleStyle, titleStyle);
      expect(t.appBarTitle, 'Painel');
      expect(t.showDivider, isTrue);
      expect(t.dividerColor, const Color(0xFF010203));
      expect(t.dividerThickness, 3.0);
    });

    test('CT-003: copyWith substitui apenas campos informados', () {
      const original = StorybookToolPanelTheme(
        backgroundColor: Color(0xFF112233),
        textColor: Color(0xFF445566),
        iconColor: Color(0xFF778899),
        borderColor: Color(0xFFAABBCC),
        borderWidth: 2.5,
        borderRadius: BorderRadius.all(Radius.circular(12)),
        textStyle: TextStyle(fontSize: 14),
        titleStyle: TextStyle(fontSize: 18),
        appBarTitle: 'Painel',
        showDivider: true,
        dividerColor: Color(0xFF010203),
        dividerThickness: 3.0,
      );

      final copied = original.copyWith(
        backgroundColor: Colors.blue,
        borderWidth: 5.0,
      );

      expect(copied.backgroundColor, Colors.blue);
      expect(copied.borderWidth, 5.0);

      expect(copied.textColor, original.textColor);
      expect(copied.iconColor, original.iconColor);
      expect(copied.borderColor, original.borderColor);
      expect(copied.borderRadius, original.borderRadius);
      expect(copied.textStyle, original.textStyle);
      expect(copied.titleStyle, original.titleStyle);
      expect(copied.appBarTitle, original.appBarTitle);
      expect(copied.showDivider, original.showDivider);
      expect(copied.dividerColor, original.dividerColor);
      expect(copied.dividerThickness, original.dividerThickness);
    });

    test('CT-004: copyWith sem argumentos reproduz objeto igual', () {
      const original = StorybookToolPanelTheme(
        backgroundColor: Color(0xFF112233),
        borderWidth: 2.0,
        showDivider: true,
      );

      final copied = original.copyWith();

      expect(copied, original);
      expect(copied.hashCode, original.hashCode);
    });

    test('CT-005: == e hashCode iguais para valores iguais', () {
      // ignore: prefer_const_constructors
      final a = StorybookToolPanelTheme(
        backgroundColor: const Color(0xFF112233),
        borderWidth: 2.0,
      );
      // ignore: prefer_const_constructors
      final b = StorybookToolPanelTheme(
        backgroundColor: const Color(0xFF112233),
        borderWidth: 2.0,
      );

      expect(identical(a, b), isFalse);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('CT-006: qualquer campo diferente torna instancias desiguais', () {
      const base = StorybookToolPanelTheme(
        backgroundColor: Color(0xFF112233),
        textColor: Color(0xFF445566),
        iconColor: Color(0xFF778899),
        borderColor: Color(0xFFAABBCC),
        borderWidth: 2.5,
        borderRadius: BorderRadius.all(Radius.circular(12)),
        textStyle: TextStyle(fontSize: 14),
        titleStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        appBarTitle: 'Painel',
        showDivider: true,
        dividerColor: Color(0xFF010203),
        dividerThickness: 3.0,
      );

      final variants = <StorybookToolPanelTheme>[
        base.copyWith(backgroundColor: const Color(0xFF000000)),
        base.copyWith(textColor: const Color(0xFF000000)),
        base.copyWith(iconColor: const Color(0xFF000000)),
        base.copyWith(borderColor: const Color(0xFF000000)),
        base.copyWith(borderWidth: 9.0),
        base.copyWith(borderRadius: BorderRadius.zero),
        base.copyWith(textStyle: const TextStyle(fontSize: 99)),
        base.copyWith(titleStyle: const TextStyle(fontSize: 99)),
        base.copyWith(appBarTitle: 'Outro'),
        base.copyWith(showDivider: false),
        base.copyWith(dividerColor: const Color(0xFFFFFFFF)),
        base.copyWith(dividerThickness: 9.0),
      ];

      expect(variants, hasLength(12));
      for (final variant in variants) {
        expect(base, isNot(equals(variant)));
      }
    });

    test('CT-007: applyTo aplica backgroundColor nao-nulo', () {
      final base = ThemeData.light();
      final result = StorybookToolPanelTheme.defaults
          .copyWith(backgroundColor: const Color(0xFF112233))
          .applyTo(base);

      expect(result.scaffoldBackgroundColor, const Color(0xFF112233));
      expect(result.appBarTheme.backgroundColor, const Color(0xFF112233));
    });

    test('CT-008: defaults.applyTo preserva o base', () {
      final base = ThemeData.light();
      final result = StorybookToolPanelTheme.defaults.applyTo(base);

      expect(result.scaffoldBackgroundColor, base.scaffoldBackgroundColor);
      expect(
        result.appBarTheme.backgroundColor,
        base.appBarTheme.backgroundColor,
      );
    });

    test('CT-009: campos nulos preservam o base', () {
      final base = ThemeData.light();
      final result = StorybookToolPanelTheme.defaults
          .copyWith(textColor: const Color(0xFF445566))
          .applyTo(base);

      expect(result.scaffoldBackgroundColor, base.scaffoldBackgroundColor);
    });
  });

  group('StorybookToolPanelThemeScope', () {
    testWidgets('CT-010: scope.of fornece theme do scope mais proximo', (
      tester,
    ) async {
      const theme = StorybookToolPanelTheme(backgroundColor: Color(0xFF112233));

      await tester.pumpWidget(
        MaterialApp(
          home: StorybookToolPanelThemeScope(
            theme: theme,
            child: Builder(
              builder: (context) {
                final retrievedTheme = StorybookToolPanelThemeScope.of(context);
                expect(retrievedTheme, theme);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
    });

    testWidgets('CT-011: scope.of retorna o scope mais interno', (
      tester,
    ) async {
      const outer = StorybookToolPanelTheme(backgroundColor: Color(0xFF111111));
      const inner = StorybookToolPanelTheme(backgroundColor: Color(0xFF222222));

      await tester.pumpWidget(
        MaterialApp(
          home: StorybookToolPanelThemeScope(
            theme: outer,
            child: StorybookToolPanelThemeScope(
              theme: inner,
              child: Builder(
                builder: (context) {
                  final retrievedTheme = StorybookToolPanelThemeScope.of(
                    context,
                  );
                  expect(retrievedTheme, inner);
                  expect(retrievedTheme, isNot(outer));
                  return const SizedBox();
                },
              ),
            ),
          ),
        ),
      );
    });

    testWidgets('CT-012: maybeOf sem scope retorna defaults', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              final retrievedTheme = StorybookToolPanelThemeScope.maybeOf(
                context,
              );
              expect(retrievedTheme, StorybookToolPanelTheme.defaults);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('CT-013: maybeOf sem scope retorna defaultTheme fornecido', (
      tester,
    ) async {
      const custom = StorybookToolPanelTheme(
        backgroundColor: Color(0xFFABCDEF),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              final retrievedTheme = StorybookToolPanelThemeScope.maybeOf(
                context,
                defaultTheme: custom,
              );
              expect(retrievedTheme, custom);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('CT-014: maybeOf dentro de scope ignora defaultTheme', (
      tester,
    ) async {
      const scoped = StorybookToolPanelTheme(
        backgroundColor: Color(0xFF112233),
      );
      const fallback = StorybookToolPanelTheme(
        backgroundColor: Color(0xFF667788),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: StorybookToolPanelThemeScope(
            theme: scoped,
            child: Builder(
              builder: (context) {
                final retrievedTheme = StorybookToolPanelThemeScope.maybeOf(
                  context,
                  defaultTheme: fallback,
                );
                expect(retrievedTheme, scoped);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
    });

    testWidgets('CT-015: updateShouldNotify true para themes diferentes', (
      tester,
    ) async {
      const theme1 = StorybookToolPanelTheme(
        backgroundColor: Color(0xFF112233),
      );
      const theme2 = StorybookToolPanelTheme(
        backgroundColor: Color(0xFF445566),
      );

      const scope1 = StorybookToolPanelThemeScope(
        theme: theme1,
        child: SizedBox(),
      );
      const scope2 = StorybookToolPanelThemeScope(
        theme: theme2,
        child: SizedBox(),
      );

      expect(scope1.updateShouldNotify(scope2), isTrue);
    });

    testWidgets('CT-016: updateShouldNotify false para themes iguais', (
      tester,
    ) async {
      const theme = StorybookToolPanelTheme(backgroundColor: Color(0xFF112233));

      const scope1 = StorybookToolPanelThemeScope(
        theme: theme,
        child: SizedBox(),
      );
      const scope2 = StorybookToolPanelThemeScope(
        theme: theme,
        child: SizedBox(),
      );

      expect(scope1.updateShouldNotify(scope2), isFalse);
    });
  });

  group('StorybookToolPanelTheme - integracao', () {
    test('CT-017: StorybookToolPanelTheme exportado no barrel', () {
      const defaults = public_api.StorybookToolPanelTheme.defaults;

      expect(defaults, const public_api.StorybookToolPanelTheme());
    });

    testWidgets('CT-018: applyTo pinta MaterialApp real', (tester) async {
      final theme = StorybookToolPanelTheme.defaults
          .copyWith(backgroundColor: const Color(0xFF112233))
          .applyTo(ThemeData.light());

      late Color? resolvedScaffoldColor;

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              resolvedScaffoldColor = Theme.of(context).scaffoldBackgroundColor;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(resolvedScaffoldColor, const Color(0xFF112233));
    });
  });
}
