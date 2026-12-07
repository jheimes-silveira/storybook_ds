> Gerado em 2026-12-07 a partir de `intent.md` + `scope.md`. Se o `scope.md` for editado
> após esta data (ex.: via /agent-spec-challenge-spec), este arquivo está STALE — regenere-o
> ou consulte INTENT/SCOPE diretamente.

# QA Context — Otimização de Performance e Fluidez do Storybook (v1)

## Objetivo (INTENT)
Eliminar gargalos de renderização, rebuilds excessivos, listas não virtualizadas, vazamentos de recursos e duplo debounce na persistência do pacote Flutter `storybook_ds` (cobrindo integralmente as 3 etapas do refinamento), mantendo **100% de compatibilidade com a API pública** (`lib/storybook_ds.dart`) e preservando o comportamento visual/funcional atual.

## Critérios de Aceite (SCOPE)
1. Editar atributo reconstrói apenas o `AttributeVariant` afetado, `buildComponentWidget` e `_StoryCodeView` (não `DevicePreview` nem outros `AttributeVariant`).
2. Trocar construtor dispara no máximo 1 notificação efetiva em `StoryBookComponentController`.
3. Arrastar divisória em `TrResizable` não dispara `DevicePreviewStore.notifyListeners()` a cada frame; ratios são persistidos ao fim do arraste (`onResizeEnd`) / atualização silenciosa (`updatePanelRatiosSilent`).
4. `LocalePicker` e `_PlatformModelPicker` usam `ListView.builder` e não reconstroem/reordenam em mudanças não relacionadas da store.
5. `SystemSection.build` não chama `context.select` dentro de `firstWhere`.
6. `ThemeBackgroundExtension.asThemeData()` e `ThemeToolbarExtension.asThemeData()` retornam instâncias cacheadas.
7. Recursos possuem `dispose()`/`remove()` corretos: `Storybook.internalController`, `DevicePreviewStore._saveDebounceTimer`, `ui.Image` em `screenshot()`, `TextEditingController` em `custom_device.dart`, `DSDropdownButton._controller` e `DSDropdownContainer._floatingDropdown`.
8. `DevicePreviewStorage` sem delay duplicado (debounce único de 500ms na store); Web usa `shared_preferences` respeitando `preferenceKey` sem `dart:html`.
9. `flutter analyze` e `flutter test` 100% verdes; 100% retrocompatibilidade pública.

## Decisões Arquiteturais & ADRs
- **Stack de teste**: `flutter_test` (Dart/Flutter). Comando: `flutter test`.
- **ADR-0002**: `AttributeChangeBus` é exportado em `lib/storybook_ds.dart` → `lastChangedAttributeName` é estritamente aditivo.
- **ADR-0003**: `provider` (`^6.1.2`) mantido para `DevicePreviewStore` e escopo isolado `StorybookThemeScope`.
- **ADR-0004**: `lib/ds/` permanece interno; persistência via `shared_preferences` (`^2.5.0`).

## Suítes de Teste Existentes Relevantes
- `test/src/device_preview/store_test.dart`
- `test/src/device_preview/storage_test.dart`
- `test/src/device_preview/screenshot_test.dart`
- `test/src/device_preview/resizable_panels_test.dart`
- `test/src/ds/resizable_test.dart`
- `test/src/ds/dropdown_test.dart`
- `test/src/widgets/strategies/attribute_change_bus_test.dart`
- `test/src/widgets/realtime_reactivity_test.dart`
- `test/src/widgets/all_attributes_reactivity_test.dart`
- `test/src/widgets/attributes_theme_reactivity_test.dart`
- `test/src/widgets/content_widget_test.dart`
