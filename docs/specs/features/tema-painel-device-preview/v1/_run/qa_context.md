> Gerado em 2026-12-05 a partir de `intent.md` + `scope.md`. Se o `scope.md` for editado
> após esta data (ex.: via /agent-spec-challenge-spec), este arquivo está STALE — regenere-o
> ou consulte INTENT/SCOPE diretamente.

# QA Context — tema-painel-device-preview/v1

## Critérios de aceite (condensados)
1. Sem preferência persistida, os dois painéis abrem no tema **claro** (`DevicePreviewSettingsData.toolbarTheme == light`); o branch `light` de `DevicePreviewToolBarThemeData.asThemeData()` produz AppBar/fundo claros (sem `0xFF303030`).
2. `StorybookToolPanelTheme` exportado em `lib/storybook_ds.dart`; `Storybook<T>` expõe `StorybookToolPanelTheme? get toolPanelTheme => null;`.
3. `toolPanelTheme` aplica fundo, `textColor`, `iconColor`, borda (cor/espessura/raio), `textStyle` base e `appBarTitle`/`titleStyle` aos **dois** painéis.
4. `showDivider: true` exibe divisórias internas (abaixo do AppBar e entre seções) com `dividerColor`/`dividerThickness`; `false` não exibe nenhuma divisória nova.
5. Precedência: campo não-nulo do model vence; nulos herdam do `ThemeData` base; `appBarTitle`/`titleStyle` ausentes caem para `StorybookTheme`.
6. Item "Model" (seção Device) expande/recolhe inline a lista de dispositivos (sem `Navigator.push` para `DeviceModelPicker`); tocar num dispositivo chama `store.selectDevice` e recolhe; estado não persiste.
7. Escuro acessível pelo toggle "Tools theme" (Settings) e/ou overrides explícitos do model, sem regressão.
8. `README.md` com seção de uso do `toolPanelTheme` + tabela "propriedade → efeito" de todas as opções.
9. `flutter analyze` e `flutter test` sem erros/warnings novos (inclui `state_test.dart` atualizado para o default claro).

## Decisões técnicas herdadas (SCOPE)
- Model plano e imutável `StorybookToolPanelTheme` em `lib/src/theme/` (ADR-0003), com `defaults`, `copyWith`, `==`/`hashCode` e helper de merge sobre `ThemeData` base.
- `StorybookToolPanelThemeScope` (InheritedWidget) em `lib/src/theme/`, padrão de `StorybookThemeScope`; `maybeOf` retorna `defaults` quando ausente.
- Aplicação nos dois painéis pelo `ToolPanel` compartilhado (`lib/src/device_preview/views/tool_panel/tool_panel.dart`), que já lê `DevicePreviewSettingsData.toolbarTheme` e `StorybookThemeScope`.
- Precedência: campo não-nulo do model > `StorybookTheme` (só título/estilo) > `ThemeData` base do `toolbarTheme`.
- Default escuro→claro: `DevicePreviewSettingsData` (construtor e fallback `fromJson`) passa a `light`; branch `light` de `asThemeData()` deixa de pintar AppBar `0xFF303030`.
- Item "Model": `DeviceSection` (hoje Stateless) torna-se stateful com `bool _modelsExpanded`; reutiliza `DeviceTile` de `subsections/device_model.dart`; lista inline com altura limitada; mantém `Key('model')`.
- Borda via `DecoratedBox` (cor/espessura/raio); divisórias internas condicionadas a `showDivider`.
- Sem persistência nova: estado do seletor é efêmero; `shared_preferences` não é estendido.

## Componentes / arquivos
- `StorybookToolPanelTheme` (model) — novo, público via `lib/storybook_ds.dart`.
- `StorybookToolPanelThemeScope` — novo, interno (não exportado).
- `Storybook<T>` (`lib/src/widgets/storybook/storybook.dart`) — getter `toolPanelTheme` e envolve `DevicePreview` com o scope.
- `ToolPanel` (`tool_panel.dart`) — compõe `ThemeData` final, fundo, borda, título e divisórias.
- `DeviceSection` (`sections/device.dart`) — seletor inline recolhível.
- `DeviceTile` (`subsections/device_model.dart`) — reutilizado (sem alteração).
- `DevicePreviewSettingsData` / `DevicePreviewToolBarThemeData.asThemeData()` — default claro.
- Testes: `test/src/theme/storybook_tool_panel_theme_test.dart` (novo), `test/src/device_preview/tool_panel_theme_test.dart` (novo), `test/src/device_preview/state_test.dart` (modificar).
- `README.md` — seção "Tool panel theme".

## Fatos do código relevantes
- `state_test.dart:411` espera `toolbarTheme == dark` como default (quebrará → atualizar para `light`); `fromJson` fallback em `state.dart:480/482` também é `dark`.
- `views/theme.dart:56` define `barColor = Color(0xFF303030)` no branch `light` (remover; appBar claro).
- `ToolPanel` já envolve o conteúdo em `Theme(data: toolbarTheme.asThemeData())` (`tool_panel.dart:42-52`) e usa `StorybookThemeScope.of(context)` para `appBarTitle`/`appBarTitleStyle` (`tool_panel.dart:77,93-105`).
- `DeviceSection` hoje é `StatelessWidget`; item "Model" usa `Key('model')` e `Navigator.push(DeviceModelPicker)` (`device.dart:90-122`).
- `DeviceTile` é pública e chama `state.selectDevice(info.identifier)` (`device_model.dart:190-215`).
- Testes usam `flutter_test` (`testWidgets`, `find.byKey`, `tester.view.physicalSize`); `SharedPreferences.setMockInitialValues({})` no setUp; sem mocktail/mockito.
