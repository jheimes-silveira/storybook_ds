> Gerado em 2026-12-05 a partir de `intent.md` + `scope.md`. Se o `scope.md` for editado
> após esta data (ex.: via /agent-spec-challenge-spec), este arquivo está STALE — regenere-o
> ou consulte INTENT/SCOPE diretamente.

# QA Context — paineis-redimensionaveis-device-preview (v1)

## Critérios de Aceite (INTENT + SCOPE)
1. Em telas `>= 700px` com ambos painéis abertos, `DevicePreview` renderiza painel esquerdo, preview central e painel direito via `TrResizable` horizontal (2 divisórias arrastáveis e acessíveis por teclado).
2. Arraste respeita mínimos funcionais (`200px` esquerda, `240px` centro, `200px` direita por padrão) e mantém soma normalizada das proporções `== 1.0`.
3. `ContentWidget` e `ToolPanel` renderizam sem `RenderFlex overflow` na largura mínima funcional (`200px`).
4. Colapsar um painel redistribui espaço entre os blocos visíveis mantendo faixa colapsada de `64px`; reabrir restaura a última proporção salva.
5. Proporções ajustadas (`leftPanelRatio`, `rightPanelRatio`) persistem em `DevicePreviewData` via `DevicePreviewStorage` (debounce `500ms`) e restauram após reinício; JSON legado sem esses campos desserializa sem erro.
6. Duplo clique na divisória (`onHandleDoubleTap`) restaura proporções padrão apenas dos painéis visíveis (mantendo eventual painel recolhido no estado colapsado) e atualiza o cache.
7. `StorybookPanelsConfig(fullScreen: true)` (default, inclusive quando `panelsConfig == null`) mantém layout fluido em tela completa sem limites máximos rígidos.
8. `StorybookPanelsConfig(fullScreen: false, ...)` aplica proporções iniciais e limites min/max configurados; valor prévio em cache é respeitado se dentro dos limites, ou ajustado ao limite/padrão configurado caso contrário.
9. Telas `< 700px` preservam `DevicePreviewSmallLayout` intacto.
10. `lib/ds/resizable/` permanece interno (não exportado em `lib/storybook_ds.dart`); `StorybookPanelsConfig` é exportado em `lib/storybook_ds.dart` e documentado no `README.md`.

## Decisões Arquiteturais & ADRs
- **Stack**: Flutter / Dart, `flutter_test`, `provider` (`^6.1.2`), `device_frame` (`^1.4.0`), `shared_preferences` (`^2.5.0`).
- **ADR-0003**: Estado interno via `Provider` (`DevicePreviewStore`) e tema do shell isolado (`StorybookThemeScope`).
- **ADR-0004**: `lib/ds/` (incluindo `lib/ds/resizable/`) é interno e NÃO exportado em `lib/storybook_ds.dart`; persistência usa `DevicePreviewStorage`.

## Componentes & Paths Envolvidos
- `lib/src/models/storybook_panels_config.dart` (criar) + `lib/storybook_ds.dart` (exportar): model imutável `StorybookPanelsConfig`.
- `lib/ds/resizable/tr_resizable_controller.dart` + `lib/ds/resizable/tr_resizable.dart` (modificar): `maxExtents`, `setRatios`, `onHandleDoubleTap`.
- `lib/src/device_preview/state/state.dart` (modificar): `DevicePreviewData.leftPanelRatio` e `rightPanelRatio` (`copyWith`, `toJson`, `fromJson`).
- `lib/src/device_preview/views/large.dart`, `lib/src/device_preview/device_preview.dart`, `lib/src/device_preview/views/tool_panel/tool_panel.dart`, `lib/src/widgets/content_widget.dart`, `lib/src/widgets/storybook/storybook.dart` (modificar): integração do `TrResizable`, colapso, cache, duplo clique, `panelsConfig` e responsividade.
- `README.md` (modificar): documentação de `StorybookPanelsConfig` / `fullScreen`.

## Testes Alvo
- `test/src/models/storybook_panels_config_test.dart` (criar)
- `test/src/ds/resizable_test.dart` (criar)
- `test/src/device_preview/state_test.dart` (modificar)
- `test/src/device_preview/resizable_panels_test.dart` (criar)
