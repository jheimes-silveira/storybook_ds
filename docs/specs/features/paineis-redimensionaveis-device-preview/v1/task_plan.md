# TASK PLAN – MiniStack

## 1. Identificação
- **Feature**: Painéis Redimensionáveis no Preview de Dispositivo (`paineis-redimensionaveis-device-preview`)
- **Intent**: `docs/specs/features/paineis-redimensionaveis-device-preview/v1/intent.md`
- **Scope**: `docs/specs/features/paineis-redimensionaveis-device-preview/v1/scope.md`
- **Responsável**: Usuário
- **Data**: 2026-12-05
- **Status**: Concluído

---

## 2. Objetivo Técnico
Integrar o componente interno `TrResizable` (`lib/ds/resizable/`) no layout de telas largas (`>= 700px`) do `DevicePreview` para redimensionamento responsivo de ambos os painéis laterais com mínimos funcionais de segurança, convivência com colapsar/expandir, persistência em cache via `DevicePreviewStorage`, duplo clique para reset dos painéis visíveis, novo model público `StorybookPanelsConfig` (`fullScreen` default `true`) e documentação no `README.md`.

---

## 3. Macro-Fases (alto nível)
- **Fase 1 – Fundamentos**
  - Objetivo: Criar o model público `StorybookPanelsConfig`, estender `TrResizable`/`TrResizableController` com `maxExtents`/`setRatios`/`onHandleDoubleTap` e adicionar campos persistíveis `leftPanelRatio`/`rightPanelRatio` em `DevicePreviewData`.
  - Tasks: T1, T2, T3
- **Fase 2 – Implementação Principal**
  - Objetivo: Integrar `TrResizable`, cache, colapso, `StorybookPanelsConfig` e responsividade em `DevicePreview`, `DevicePreviewLargeLayout`, `ToolPanel`, `ContentWidget` e `Storybook<T>`.
  - Tasks: T4
- **Fase 3 – Documentação**
  - Objetivo: Documentar `StorybookPanelsConfig`, `panelsConfig` e `fullScreen` no `README.md`.
  - Tasks: T5

---

## 4. Lista de Tasks (visão macro)

| ID | Nome da Task | Arquivo | Fase | Dependências | Pode Rodar em Paralelo? (derivado) | Status |
|----|-------------|---------|------|-------------|------------------------------------|--------|
| T1 | Criar `StorybookPanelsConfig` e exportar na API pública | [T1](tasks/T1.md) | Fase 1 | — | Sim | Concluído |
| T2 | Estender `TrResizable` e `TrResizableController` com `maxExtents`, `setRatios` e `onHandleDoubleTap` | [T2](tasks/T2.md) | Fase 1 | — | Sim | Concluído |
| T3 | Persistir proporções dos painéis em `DevicePreviewData` | [T3](tasks/T3.md) | Fase 1 | — | Sim | Concluído |
| T4 | Integrar `TrResizable`, cache, colapso, `StorybookPanelsConfig` e responsividade no `DevicePreview` e `Storybook` | [T4](tasks/T4.md) | Fase 2 | T1, T2, T3 | Não | Concluído |
| T5 | Documentar `StorybookPanelsConfig` e `fullScreen` no `README.md` | [T5](tasks/T5.md) | Fase 3 | T4 | Não | Concluído |

---

## 5. Ordem de Execução

```
T1 (paralelo) ──┐
T2 (paralelo) ──┼──> T4 ──> T5
T3 (paralelo) ──┘
```

### Grafo de Dependências
| Task | Depende de | Status |
|------|------------|--------|
| T1 | — | Concluído |
| T2 | — | Concluído |
| T3 | — | Concluído |
| T4 | T1, T2, T3 | Concluído |
| T5 | T4 | Concluído |

---

## 6. Arquivos / Áreas Impactadas (visão consolidada)

| Área | Arquivos | Ação |
|------|----------|------|
| `lib/src/models/` | `lib/src/models/storybook_panels_config.dart` | criar |
| `lib/` | `lib/storybook_ds.dart` | modificar |
| `lib/ds/resizable/` | `lib/ds/resizable/tr_resizable_controller.dart`, `lib/ds/resizable/tr_resizable.dart` | modificar |
| `lib/src/device_preview/state/` | `lib/src/device_preview/state/state.dart` | modificar |
| `lib/src/device_preview/` | `lib/src/device_preview/device_preview.dart`, `lib/src/device_preview/views/large.dart`, `lib/src/device_preview/views/tool_panel/tool_panel.dart` | modificar |
| `lib/src/widgets/` | `lib/src/widgets/content_widget.dart`, `lib/src/widgets/storybook/storybook.dart` | modificar |
| `docs/` | `README.md` | modificar |
| `test/src/models/` | `test/src/models/storybook_panels_config_test.dart` | criar |
| `test/src/ds/` | `test/src/ds/resizable_test.dart` | criar |
| `test/src/device_preview/` | `test/src/device_preview/state_test.dart` | modificar |
| `test/src/device_preview/` | `test/src/device_preview/resizable_panels_test.dart` | criar |

> **Legenda de Ações:** `criar` | `modificar` | `remover`

---

## 7. Critérios de Conclusão Geral
- [x] Todas as tasks (T1..T5) concluídas
- [x] Objetivo técnico atingido conforme `intent.md` e `scope.md`
- [x] `flutter analyze` sem erros nem warnings novos
- [x] Testes unitários passando (`storybook_panels_config_test.dart`, `resizable_test.dart`, `state_test.dart`)
- [x] Testes de integração e widget passando (`resizable_panels_test.dart` + suíte existente completa)
- [x] `README.md` atualizado e coerente com a API implementada

---

## 8. Notas para a LLM Executora
- **Stack**: Flutter / Dart — executar `flutter analyze` e `flutter test` para validação.
- **ADR-0003**: usar `DevicePreviewStore` via `Provider` e tema isolado do shell (`StorybookThemeScope` / `toolbarTheme`).
- **ADR-0004**: manter `lib/ds/resizable/` **não exportado** em `lib/storybook_ds.dart`; exportar apenas `StorybookPanelsConfig` (`lib/src/models/`).
- **Testes**: implementar literalmente todos os CTs da Seção 5 de cada task, drenando timers de debounce (`500ms`) com `tester.pump(const Duration(milliseconds: 550))` e restaurando viewport com `addTearDown`.
