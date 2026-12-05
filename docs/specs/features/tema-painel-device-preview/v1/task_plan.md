# TASK PLAN – tema-painel-device-preview

## 1. Identificação
- **Feature**: tema-painel-device-preview
- **Intent**: `docs/specs/features/tema-painel-device-preview/v1/intent.md`
- **Scope**: `docs/specs/features/tema-painel-device-preview/v1/scope.md`
- **Responsável**: Pipeline agent-spec (miniSpec)
- **Data**: 2026-12-05
- **Status**: Rascunho

---

## 2. Objetivo Técnico
Entregar ao consumidor do `storybook_ds` controle total do tema dos dois painéis laterais via `Storybook<T>.toolPanelTheme` (`StorybookToolPanelTheme`): default claro (sem AppBar `0xFF303030`), fundo/cores de texto/ícone, título/estilo com precedência, borda externa opcional e divisórias internas opcionais; o item "Model" da seção Device passa a ser recolhível inline; os dois READMEs (`README.md` e `README_pt_BR.md`) documentam a API e ficam sincronizados.

---

## 3. Macro-Fases (alto nível)
- **Fase 1 – Preparação / Fundamentos**
  - Objetivo: criar o model + escopo de tema (T1) e corrigir o default claro/`asThemeData` (T2).
  - Tasks: T1, T2 (paralelizáveis entre si).
- **Fase 2 – Implementação Principal**
  - Objetivo: aplicar o tema nos dois painéis e fiar o getter em `Storybook<T>` (T3).
  - Tasks: T3.
- **Fase 3 – Ajustes de Interação**
  - Objetivo: seletor "Model" recolhível inline (T4).
  - Tasks: T4.
- **Fase 4 – Documentação**
  - Objetivo: documentar a API nos dois READMEs (inglês + pt-BR) e restaurar a paridade entre eles (T5).
  - Tasks: T5.

---

## 4. Lista de Tasks (visão macro)

<!-- LLM-ONLY: A coluna "Pode Rodar em Paralelo?" é DERIVADA, nunca autorada por intuição, e esta é a sua
  ÚNICA fonte no documento. Calcule-a a partir do grafo de Dependências + Símbolos criados/consumidos de
  cada TN.md, aplicando o "Invariante de Paralelismo" de .agents/plugins/agent-spec/rules/agent-spec-workflow-*.md (Regra
  10d). Default na incerteza: Não. A fonte única das dependências é a seção 1 de cada tasks/TN.md. -->

| ID | Nome da Task | Arquivo | Fase | Dependências | Pode Rodar em Paralelo? (derivado) | Status |
|----|-------------|---------|------|-------------|------------------------------------|--------|
| T1 | Model `StorybookToolPanelTheme` + scope + export | [T1](tasks/T1.md) | 1 | — | Sim | A Fazer |
| T2 | Default claro + fix branch `light` | [T2](tasks/T2.md) | 1 | — | Sim | A Fazer |
| T3 | Aplicar tema nos dois painéis + fiação `Storybook<T>` | [T3](tasks/T3.md) | 2 | T1, T2 | Não | A Fazer |
| T4 | Item "Model" recolhível inline | [T4](tasks/T4.md) | 3 | T3 | Não | A Fazer |
| T5 | Documentar `toolPanelTheme` nos READMEs (`README.md` + `README_pt_BR.md`) e sincronizar | [T5](tasks/T5.md) | 4 | T1, T3, T4 | Não | A Fazer |

---

## 5. Ordem de Execução

```
Fase 1:  T1 ∥ T2   (paths e símbolos disjuntos)
Fase 2:  T3        (consome T1 e T2)
Fase 3:  T4        (depende de T3)
Fase 4:  T5        (depende de T1, T3, T4)
```

### Grafo de Dependências
<!-- LLM-ONLY: Este grafo registra APENAS a topologia (Task → Depende de). O flag "Pode Rodar em Paralelo?"
  NÃO é repetido aqui — sua fonte única é a seção 4 (evita duas cópias derivadas divergirem). Em caso de
  divergência entre este grafo e a seção 1 do TN.md, o executor reconcilia pela UNIÃO das dependências
  (mais conservador). -->
| Task | Depende de | Status |
|------|------------|--------|
| T1 | — | A Fazer |
| T2 | — | A Fazer |
| T3 | T1, T2 | A Fazer |
| T4 | T3 | A Fazer |
| T5 | T1, T3, T4 | A Fazer |

---

## 6. Arquivos / Áreas Impactadas (visão consolidada)

| Área | Arquivos | Ação |
|------|----------|------|
| `lib/src/theme/` | `lib/src/theme/storybook_tool_panel_theme.dart` | criar |
| `lib/src/theme/` | `lib/src/theme/storybook_tool_panel_theme_scope.dart` | criar |
| `lib/` | `lib/storybook_ds.dart` | modificar |
| `lib/src/device_preview/state/` | `lib/src/device_preview/state/state.dart` | modificar |
| `lib/src/device_preview/views/` | `lib/src/device_preview/views/theme.dart` | modificar |
| `lib/src/widgets/storybook/` | `lib/src/widgets/storybook/storybook.dart` | modificar |
| `lib/src/device_preview/views/tool_panel/` | `lib/src/device_preview/views/tool_panel/tool_panel.dart` | modificar |
| `lib/src/device_preview/views/tool_panel/sections/` | `lib/src/device_preview/views/tool_panel/sections/device.dart` | modificar |
| `test/src/theme/` | `test/src/theme/storybook_tool_panel_theme_test.dart` | criar |
| `test/src/device_preview/` | `test/src/device_preview/state_test.dart` | modificar |
| `test/src/device_preview/` | `test/src/device_preview/tool_panel_theme_test.dart` | criar (T3) / modificar (T4) |
| `README.md` | `README.md` | modificar |
| `README` (pt-BR) | `README_pt_BR.md` | modificar |

> **Legenda de Ações:** `criar` | `modificar` | `remover`

---

## 7. Critérios de Conclusão Geral
- [ ] Todas as tasks concluídas
- [ ] Objetivo técnico atingido
- [ ] Código compila sem erros
- [ ] Testes unitários passando
- [ ] Testes de integração passando (se aplicável)
- [ ] Testes e2e passando (se aplicável)

---

## 8. Notas para a LLM Executora
- **Paralelismo (derivado, Regra 10d)**: apenas T1 e T2 são paralelos (Fase 1) — paths disjuntos, símbolos disjuntos e nenhum arquivo de alta contenção em comum (T1 toca o barrel `lib/storybook_ds.dart`; T2 não). T3/T4/T5 são fases de task única → sequenciais. Qualquer incerteza → sequencial.
- **Precedência de tema (canônica)**: campo não-nulo do `StorybookToolPanelTheme` > `StorybookTheme` (apenas `appBarTitle`/`appBarTitleStyle`) > `ThemeData` base (`toolbarTheme.asThemeData()`). Default = claro.
- **ADRs aplicáveis**: ADR-0003 (model em `lib/src/theme/`, escopo + Provider/estado) e ADR-0004; ambas em `docs/adr/`. Não criar ADR nova.
- **Testes**: `flutter_test` puro (sem mocktail/mockito); `SharedPreferences.setMockInitialValues({})`; viewport `1280x800`; `DevicePreviewStorage.none()`/`preferences()` como no `resizable_panels_test.dart`.
- **Escopo**: o `StorybookToolPanelTheme` é exportado; `StorybookToolPanelThemeScope` permanece interno. Não persistir estado do seletor "Model" (D3 fora de escopo).
- **Idioma**: specs e comentários em pt-BR; `README.md` em inglês e `README_pt_BR.md` em pt-BR — os dois devem ficar em paridade estrutural (mesmas seções/tabelas/itens).
