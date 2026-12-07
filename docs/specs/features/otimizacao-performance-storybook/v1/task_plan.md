# TASK PLAN – Otimização de Performance e Fluidez do Storybook

## 1. Identificação
- **Feature**: Otimização de Performance e Fluidez do Storybook
- **Intent**: `docs/specs/features/otimizacao-performance-storybook/v1/intent.md`
- **Scope**: `docs/specs/features/otimizacao-performance-storybook/v1/scope.md`
- **Responsável**: Usuário
- **Data**: 2026-12-07
- **Status**: Concluído

---

## 2. Objetivo Técnico
Executar integralmente as 3 etapas do refinamento de performance do `storybook_ds` mantendo 100% de compatibilidade com a API pública (`lib/storybook_ds.dart`): eliminar tempestades de rebuilds e cascatas de construtor, filtrar notificações no `AttributeChangeBus`, adicionar debounce em `ItemAttributeString`, eliminar flood de `notifyListeners()` no redimensionamento de painéis, virtualizar listas extensas (`LocalePicker`, `_PlatformModelPicker`), remover scroll aninhado e `Navigator`s duplicados/ocultos, cachear `ThemeData`, corrigir 6 vazamentos de recursos (`dispose()`/`remove()`), unificar o `DevicePreviewStorage` sem duplo debounce nem `dart:html`, remover `Opacity` desnecessário em ícones/controles e otimizar decodificação de imagem em `example/lib/custom_card.dart`.

---

## 3. Macro-Fases (alto nível)
- **Fase 1 – Estado, Store, Bus e Mini DS Interno (Fundamentos)**
  - Objetivo: Otimizar as fundações reativas (`DevicePreviewStore`, `DevicePreviewStorage`, `AttributeChangeBus`, editores de atributo e `lib/ds/`) expondo os novos pontos de extensão retrocompatíveis (`updatePanelRatiosSilent`, `lastChangedAttributeName`, `onResizeEnd`).
  - Tasks: T1, T2, T3
- **Fase 2 – Otimização do Shell `Storybook` e `DevicePreview`**
  - Objetivo: Isolar `ValueListenableBuilder` no `Storybook`, eliminar cascata de construtor e scroll aninhado, conectar `onResizeEnd` + `updatePanelRatiosSilent`, cachear `ThemeData`, consolidar seletores de `_mediaQuery` e remover `Navigator`s duplicados/ocultos.
  - Tasks: T4, T5
- **Fase 3 – Virtualização de Seções de Painel, GPU e Polimento**
  - Objetivo: Corrigir `context.select` em loop (`SystemSection`), virtualizar `LocalePicker` e `_PlatformModelPicker`, descartar `TextEditingController` em `custom_device.dart`, remover `Opacity` em ícones e adicionar `cacheHeight` em `example/lib/custom_card.dart`.
  - Tasks: T6

---

## 4. Lista de Tasks (visão macro)

| ID | Nome da Task | Arquivo | Fase | Dependências | Pode Rodar em Paralelo? (derivado) | Status |
|----|-------------|---------|------|-------------|------------------------------------|--------|
| T1 | Otimizar `DevicePreviewStore` e Unificar `DevicePreviewStorage` | [T1](tasks/T1.md) | Fase 1 | — | Sim | Concluído |
| T2 | Corrigir `AttributeChangeBus`, Debounce de String e Filtro por Atributo | [T2](tasks/T2.md) | Fase 1 | — | Sim | Concluído |
| T3 | Corrigir Ciclo de Vida e Performance no Mini DS Interno (`lib/ds/`) | [T3](tasks/T3.md) | Fase 1 | — | Sim | Concluído |
| T4 | Isolar Rebuilds no `Storybook`, Eliminar Cascata de Construtor e Scroll Aninhado | [T4](tasks/T4.md) | Fase 2 | T2 | Sim | Concluído |
| T5 | Otimizar `DevicePreview`, `ToolPanel`, `LargeLayout` e Cache de `ThemeData` | [T5](tasks/T5.md) | Fase 2 | T1, T3 | Sim | Concluído |
| T6 | Virtualizar Pickers (`Locale`/`Device`), Corrigir `SystemSection`, Remover `Opacity` e Otimizar `CustomCard` | [T6](tasks/T6.md) | Fase 3 | T5 | Não | Concluído |

---

## 5. Ordem de Execução

```
Fase 1 (paralelo): T1, T2, T3
                     │   │   │
                     │   └───┼──> Fase 2 (paralelo): T4 (dep: T2)
                     └───────┴──>                    T5 (dep: T1, T3)
                                                       │
                                                       └──> Fase 3: T6 (dep: T5)
```

### Grafo de Dependências
| Task | Depende de | Status |
|------|------------|--------|
| T1 | — | Concluído |
| T2 | — | Concluído |
| T3 | — | Concluído |
| T4 | T2 | Concluído |
| T5 | T1, T3 | Concluído |
| T6 | T5 | Concluído |

---

## 6. Arquivos / Áreas Impactadas (visão consolidada)

| Área | Arquivos | Ação |
|------|----------|------|
| `lib/src/device_preview/state/` | `store.dart` | modificar |
| `lib/src/device_preview/storage/` | `preferences/preferences_io.dart`, `preferences/preferences_web.dart`, `file/file_io.dart` | modificar |
| `lib/src/device_preview/` | `device_preview.dart`, `views/theme.dart`, `views/large.dart`, `views/tool_panel/tool_panel.dart` | modificar |
| `lib/src/device_preview/views/tool_panel/sections/` | `system.dart`, `accessibility.dart`, `device.dart`, `subsections/locale.dart`, `subsections/device_model.dart`, `subsections/custom_device.dart` | modificar |
| `lib/src/widgets/storybook/` | `storybook.dart`, `storybook_component/storybook_component.dart` | modificar |
| `lib/src/widgets/` | `content_widget.dart`, `attributes_theme_widget.dart` | modificar |
| `lib/src/widgets/attributes_variant/` | `attribute_variant.dart`, `attributes_variant_widget.dart`, `item_attribute_string.dart`, `item_attribute_number.dart`, `strategies/attribute_change_bus.dart` | modificar |
| `lib/ds/` | `resizable/tr_resizable.dart`, `dropdown/ds_dropdown_button.dart`, `dropdown/ds_dropdown_container.dart` | modificar |
| `example/lib/` | `custom_card.dart` | modificar |
| `test/src/device_preview/` | `theme_cache_test.dart`, `tool_panel_pickers_test.dart` | criar |
| `test/src/` | `device_preview/store_test.dart`, `device_preview/storage_test.dart`, `device_preview/resizable_panels_test.dart`, `ds/resizable_test.dart`, `ds/dropdown_test.dart`, `widgets/strategies/attribute_change_bus_test.dart`, `widgets/realtime_reactivity_test.dart`, `widgets/all_attributes_reactivity_test.dart`, `widgets/attributes_theme_reactivity_test.dart`, `widgets/content_widget_test.dart` | modificar |

> **Legenda de Ações:** `criar` | `modificar` | `remover`

---

## 7. Critérios de Conclusão Geral
- [x] Todas as 6 tasks concluídas (`T1` a `T6`)
- [x] Objetivo técnico atingido com 100% de compatibilidade com `lib/storybook_ds.dart`
- [x] `flutter analyze` passa sem novos warnings ou erros
- [x] `flutter test` passa integralmente (suíte existente + 29 casos de teste adicionados)
- [x] Todos os gates declarados (`[qa]` / `[qa, tech_review]`) aprovados

---

## 8. Notas para a LLM Executora
- **Compatibilidade pública (ADR-0002):** Nenhuma assinatura pública exportada em `lib/storybook_ds.dart` pode ser quebrada; toda adição (`lastChangedAttributeName`) deve ser estritamente aditiva.
- **Provider e Tema isolado (ADR-0003):** Manter `provider` (`^6.1.2`) e o isolamento de `StorybookThemeScope`.
- **Mini DS isolado (ADR-0004):** Não exportar componentes de `lib/ds/` em `lib/storybook_ds.dart`.
- **Debounce em `ItemAttributeString` (T2):** Atualizar testes existentes que digitam em `ItemAttributeString` para avançar `tester.pump(const Duration(milliseconds: 200))` quando apropriado, mantendo 100% da suíte verde.
- **Validação final:** Executar `flutter test` e `flutter analyze` após cada task.
