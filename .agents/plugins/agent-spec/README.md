# AgentSpec Framework (Adaptado para Antigravity IDE)

Plugin de workspace instalado em `.agents/plugins/agent-spec/` a partir de [jheimes-silveira/agent-spec](https://github.com/jheimes-silveira/agent-spec), adaptado para descoberta e execução nativas no **Antigravity IDE**.

## O que foi adaptado para o Antigravity IDE

| Aspecto | Original (Claude Code) | Adaptado (Antigravity IDE) |
| :--- | :--- | :--- |
| **Localização do framework** | `.claude/{agents,rules,skills}` | `.agents/plugins/agent-spec/{agents,rules,skills}` |
| **Manifesto de plugin** | — | `.agents/plugins/agent-spec/plugin.json` |
| **Instruções do projeto** | `CLAUDE.md` | `AGENTS.md` (ou `GEMINI.md`) |
| **Regras do projeto** | `.claude/rules/*.md` (`paths:`) | `.agents/rules/*.md` (`trigger: glob` + `globs:`) |
| **Limite de 24 KB por rule** | `agent-spec-workflow-rules.md` (56 KB) | Dividido em 4 rules (`paths`, `rule-candidates`, `gates`, `parallel`), todas `< 24 KB` |
| **Subagentes** | `model` / `color` | `subagent: true`, `mainAgent: false`, `tools: [...]` nativos |
| **Ferramentas** | `AskUserQuestion`, `Agent(...)`, `Bash`, `Read`/`Write`/`Edit` | `ask_question`, `invoke_subagent(...)`, `run_command`, `read_file`/`write_file`/`edit_file` |
| **Escalação de modelos** | `sonnet` / `opus` / `haiku` | `inherit` / `pro` / `flash_lite` |
| **Executor da stack** | Agnóstico (sem executor) | `flutter-developer` pré-configurado para `storybook_ds` |

## Componentes incluídos

- **36 Skills** em `skills/agent-spec-*/SKILL.md` (SDD, miniSpec, TaskCard, ADR, Discovery, QA, Rules, Design System, Docs Sync, Semantic Commit).
- **4 Subagentes** em `agents/`:
  - `flutter-developer` — Executor Flutter/Dart do `storybook_ds`.
  - `agent-spec-qa-validator` — Gate 1 (validação funcional e execução de testes).
  - `agent-spec-qa-test-generator` — Gerador de casos de teste.
  - `agent-spec-staff-architecture-review` — Gate 2 (revisão arquitetural e conformidade com ADRs).
- **9 Rules** em `rules/*.md` (todas dentro do limite de 24 KB do Antigravity).

## Como começar no Antigravity IDE

1. **Planejar uma nova feature** (Strategy Selector → TaskCard / miniSpec / SDD):
   Peça no chat: `Use a skill agent-spec-pre-refinement para ...`
2. **Executar tasks com o executor Flutter**:
   Use `agent-spec-taskcard-run`, `agent-spec-minispec-run-tasks` ou `agent-spec-sdd-run-tasks` informando `flutter-developer` como executor.
3. **Configurar a rule de testes do projeto**:
   Peça no chat: `Use a skill agent-spec-testing-stack-bootstrap` (gera `.agents/rules/testing-stack.md`).
