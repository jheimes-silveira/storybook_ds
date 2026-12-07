> Gerado em 2026-12-07 a partir de `intent.md` + `scope.md`. Se o `scope.md` for editado
> após esta data (ex.: via /agent-spec-challenge-spec), este arquivo está STALE — regenere-o
> ou consulte INTENT/SCOPE diretamente.

# QA Context — `exemplo-trama-ui-storybook` (v1)

## Critérios de Aceite (INTENT + SCOPE)
1. `flutter pub get` em `example/` resolve `trama_ui: ^0.1.0` (`sdk: ^3.11.4`) sem conflitos.
2. App inicia em `TrButtonStorybook` com `TrSidebar` visível à esquerda (`>= 700px`), contendo grupo **Trama UI** (`TrButton`, `TrTextField`, `TrCard`, `TrAlert`, `TrBadge`) e grupo **Referência** (`CustomCard`).
3. Botão na sidebar esconde totalmente a `TrSidebar` em `>= 700px` e exibe botão discreto para reabri-la; clicar novamente restaura a sidebar.
4. Em telas estreitas (`< 700px`), a sidebar não comprime o storybook e abre sob demanda via drawer.
5. Botão de temas na sidebar abre `ShowroomThemePickerDialog` com 3 temas (**Trama Padrão**, **Oceano**, **Terracota**) + alternador **Claro / Escuro** (6 combinações); cada combinação sincroniza `TrTheme`, `StorybookTheme` e `StorybookToolPanelThemeScope`.
6. Cada uma das 5 stories renderiza sem exceções, responde à edição de atributos no painel e gera snippet coerente.
7. `CustomCardStorybook` continua acessível no grupo **Referência** e funcional com `@StorybookModel`.
8. `flutter analyze` e `flutter test` em `example/` passam sem erros.

## Decisões Técnicas e Padrões
- **Stack**: Flutter / Dart (`flutter_test`, `testWidgets`, `test`). Escopo restrito a `example/` (zero alteração em `lib/`).
- **Estado**: `StatefulWidget` local em `StorybookDemoApp`/`ShowroomShell` (obedece ADR-0003; sem conflito com `Provider` interno do `storybook_ds`).
- **i18n**: `TrLocalizations.delegate` + `DefaultMaterialLocalizations.delegate` + `DefaultWidgetsLocalizations.delegate` (`pt_BR` padrão, `en`).
- **Tema sincronizado**: `buildShowroomThemeBundle(preset, brightness)` retorna `ThemeData` (com `TrTheme` + `StorybookTheme`) e `StorybookToolPanelTheme`.

## Componentes e Paths Envolvidos
- `example/pubspec.yaml` [M] — `trama_ui: ^0.1.0`, `sdk: ^3.11.4`
- `example/lib/theme/showroom_theme_preset.dart` [N] — enum `ShowroomThemePreset`, `ShowroomThemeBundle`, `buildShowroomThemeBundle`
- `example/lib/theme/showroom_theme_picker_dialog.dart` [N] — `ShowroomThemePickerDialog`
- `example/lib/stories/tr_button_storybook.dart` [N] — `TrButtonStorybook`
- `example/lib/stories/tr_text_field_storybook.dart` [N] — `TrTextFieldStorybook`
- `example/lib/stories/tr_card_storybook.dart` [N] — `TrCardStorybook`
- `example/lib/stories/tr_alert_storybook.dart` [N] — `TrAlertStorybook`
- `example/lib/stories/tr_badge_storybook.dart` [N] — `TrBadgeStorybook`
- `example/lib/stories/showroom_story_registry.dart` [N] — `ShowroomStoryEntry`, `ShowroomStoryGroup`, `showroomStories`
- `example/lib/shell/showroom_shell.dart` [N] — `ShowroomShell`
- `example/lib/custom_card_storybook.dart` [M] — `CustomCardStorybook` integrado ao tema global
- `example/lib/main.dart` [M] — `StorybookDemoApp`
- `example/test/widget_test.dart` [M] — suíte principal de testes de widget do `example/`
