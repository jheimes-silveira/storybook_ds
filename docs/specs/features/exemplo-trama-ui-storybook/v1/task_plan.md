# TASK PLAN – MiniStack

## 1. Identificação
- **Feature**: Showroom de Exemplo com Biblioteca de Design System (`exemplo-trama-ui-storybook`)
- **Intent**: `docs/specs/features/exemplo-trama-ui-storybook/v1/intent.md`
- **Scope**: `docs/specs/features/exemplo-trama-ui-storybook/v1/scope.md`
- **Responsável**: Engenheiro de Software Sênior / Agente Executor (`flutter-developer`)
- **Data**: 2026-12-07
- **Status**: Concluído

---

## 2. Objetivo Técnico
Transformar o aplicativo demonstrativo em `example/` em um showroom navegável integrado à `trama_ui: ^0.1.0`, entregando:
1. Sistema de 3 temas distintos (**Trama Padrão**, **Oceano** e **Terracota**), cada um em modo claro e escuro, sincronizados com `TrTheme`, `StorybookTheme` e `StorybookToolPanelThemeScope`, controlado via `ShowroomThemePickerDialog`.
2. 5 stories ricas de componentes da `trama_ui` (`TrButton`, `TrTextField`, `TrCard`, `TrAlert` e `TrBadge`) + preservação de `CustomCardStorybook` em grupo secundário **Referência**.
3. `ShowroomShell` com `TrSidebar` (ocultável com botão discreto de reabertura em `>= 700px` e drawer em `< 700px`) integrado no `example/lib/main.dart`, com cobertura completa em `flutter test`.

---

## 3. Macro-Fases (alto nível)
- **Fase 1 – Fundação e Temas**
  - Objetivo: Instalar `trama_ui: ^0.1.0` em `example/` e implementar os 3 temas claro/escuro sincronizados + diálogo de seleção.
  - Tasks: T1
- **Fase 2 – Stories da `trama_ui`**
  - Objetivo: Criar as 5 stories de componentes da `trama_ui` em paralelo, com paths e testes disjuntos.
  - Tasks: T2, T3
- **Fase 3 – Shell, Integração e Testes Finais**
  - Objetivo: Criar `ShowroomStoryRegistry` e `ShowroomShell` com `TrSidebar`, integrar no `main.dart` + `CustomCardStorybook` e validar ponta a ponta em `example/test/widget_test.dart`.
  - Tasks: T4

---

## 4. Lista de Tasks (visão macro)

| ID | Nome da Task | Arquivo | Fase | Dependências | Pode Rodar em Paralelo? (derivado) | Status |
|----|-------------|---------|------|-------------|------------------------------------|--------|
| T1 | Configurar `trama_ui` e criar presets de 3 temas claro/escuro sincronizados | [T1](tasks/T1.md) | Fase 1 – Fundação e Temas | — | Não | Concluído |
| T2 | Criar stories de ação e formulário (`TrButton`, `TrTextField`) | [T2](tasks/T2.md) | Fase 2 – Stories da `trama_ui` | T1 | Sim | Concluído |
| T3 | Criar stories de superfície, feedback e status (`TrCard`, `TrAlert`, `TrBadge`) | [T3](tasks/T3.md) | Fase 2 – Stories da `trama_ui` | T1 | Sim | Concluído |
| T4 | Criar `ShowroomStoryRegistry`, `ShowroomShell` com `TrSidebar` e integrar no `main.dart` | [T4](tasks/T4.md) | Fase 3 – Shell, Integração e Testes Finais | T1, T2, T3 | Não | Concluído |

---

## 5. Ordem de Execução

```
T1 -> T2 (paralelo) \
   -> T3 (paralelo)  -> T4
```

### Grafo de Dependências
| Task | Depende de | Status |
|------|------------|--------|
| T1 | — | A Fazer |
| T2 | T1 | A Fazer |
| T3 | T1 | A Fazer |
| T4 | T1, T2, T3 | A Fazer |

---

## 6. Arquivos / Áreas Impactadas (visão consolidada)

| Área | Arquivos | Ação |
|------|----------|------|
| `example/` | `example/pubspec.yaml` | modificar |
| `example/lib/` | `example/lib/main.dart`, `example/lib/custom_card_storybook.dart` | modificar |
| `example/lib/theme/` | `showroom_theme_preset.dart`, `showroom_theme_picker_dialog.dart` | criar |
| `example/lib/shell/` | `showroom_shell.dart` | criar |
| `example/lib/stories/` | `showroom_story_registry.dart`, `tr_button_storybook.dart`, `tr_text_field_storybook.dart`, `tr_card_storybook.dart`, `tr_alert_storybook.dart`, `tr_badge_storybook.dart` | criar |
| `example/test/` | `showroom_theme_preset_test.dart`, `tr_form_stories_test.dart`, `tr_display_stories_test.dart` | criar |
| `example/test/` | `example/test/widget_test.dart` | modificar |

> **Legenda de Ações:** `criar` | `modificar` | `remover`

---

## 7. Critérios de Conclusão Geral
- [ ] Todas as 4 tasks concluídas (T1–T4)
- [ ] Objetivo técnico atingido sem alterações em `lib/` do pacote raiz `storybook_ds`
- [ ] `flutter pub get` e `flutter analyze` em `example/` passam sem erros
- [ ] Todos os testes unitários, de componente, integração e E2E em `example/test/` passam via `flutter test`

---

## 8. Notas para a LLM Executora
- Escopo estritamente confinado a `example/`; não alterar arquivos em `lib/` do pacote `storybook_ds`.
- Executar comandos Flutter (`flutter pub get`, `flutter analyze`, `flutter test`) dentro do diretório `example/`.
- Respeitar `ADR-0001` (manter `CustomCard` e `@StorybookModel` intactos) e `ADR-0003` (`StatefulWidget` local no `example/`, usando `StorybookTheme` e `StorybookToolPanelThemeScope`).
- Conferir as assinaturas reais de `TrTheme`, `TrSidebar`, `TrButton`, `TrTextField`, `TrCard`, `TrAlert` e `TrBadge` diretamente no código instalado de `trama_ui ^0.1.0` após `flutter pub get` em T1.
