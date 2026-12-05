---
trigger: glob
globs: "**/docs/specs/**, **/docs/prds/**, **/docs/adr/**, **/.agents/plugins/agent-spec/skills/agent-spec-*/**"
description: Regras comuns do agent-spec (parte 3/4): Critical Paths (áreas sensíveis), escalação de modelos no Antigravity IDE e classificação requires_qa_revalidation.
---
# agent-spec — Critical Paths e Gates

> **Mapeamento de Modelos (Antigravity IDE):** ao delegar subagentes via `invoke_subagent`, use `Model: "inherit"` como padrão (equivalente a `sonnet`), `Model: "pro"` em auto-escalação / Critical Paths / `risk: high` (equivalente a `opus`), e `Model: "flash_lite"` / `"flash"` apenas para tarefas triviais de classificação (equivalente a `haiku`).

## Critical Paths — Heurística de Áreas Sensíveis

> Usada por `agent-spec-sdd-run-tasks`, `agent-spec-minispec-run-tasks` e `agent-spec-taskcard-run` para detectar áreas sensíveis e escalar modelo (executor e gates). **Agnóstica de linguagem/stack** — categorização por **semântica do path**, não por layout específico (Go `internal/`, Java `src/main/`, JS `src/`, Python `app/`, Dart `lib/`).

### Categorias Canônicas

| Categoria | Exemplos de match (qualquer linguagem/stack) |
|---|---|
| **auth** | `**/auth/**`, `**/authentication/**`, `**/login/**`, `**/sessions/**`, `**/oauth/**` |
| **security** | `**/security/**`, `**/permissions/**`, `**/authorization/**`, `**/access-control/**`, `**/rbac/**` |
| **crypto** | `**/crypto/**`, `**/encryption/**`, `**/hashing/**`, `**/jwt/**`, `**/tokens/**`, `**/keys/**` |
| **db_migrations** | `**/migrations/**`, `**/migrate/**`, `**/db/migrations/**`, `**/schema/migrations/**`, arquivos `*.sql` em pastas de migração |
| **secrets/config** | `**/secrets/**`, `**/credentials/**`, arquivos `.env*`, `secrets.*` |
| **api_contracts** | `**/openapi*`, `**/swagger*`, `**/proto/**`, `**/graphql/schema*`, `**/contracts/**` |
| **payments** | `**/payment/**`, `**/billing/**`, `**/checkout/**`, `**/transaction/**` |

### Como aplicar (runtime)

1. Para a task em execução, examine os arquivos declarados nas seções de impacto e o `git diff --name-only`.
2. Faça match de cada path contra as categorias acima (case-insensitive, semântico).
3. Se QUALQUER path bater com QUALQUER categoria → `diff_touches_critical_path = true`.
4. Use o resultado para escalar modelo (gates e executor) conforme regras de cada skill.

### Executor model rules (compartilhadas — aplicadas quando frontmatter NÃO declara `model:`)

```
- match: path em categoria "auth"           → opus
- match: path em categoria "security"       → opus
- match: path em categoria "crypto"         → opus
- match: path em categoria "db_migrations"  → opus
- match: path em categoria "secrets/config" → opus
- match: task_risk == "ALTO"                → opus
- match: files_to_create_count >= 10        → opus
- default                                   → sonnet
```

### Gates inference rules (compartilhadas — aplicadas quando frontmatter NÃO declara `gates:`)

> **Motivação**: o post-mortem `cadastro-pratos-franquia` mostrou que rodar Tech Review por default em **todas** as 10 tasks gastou ~30-50min em wiring/config triviais que o TR jamais reprovaria. Inferir `gates` por tipo de task elimina esse overhead.
>
> **Filosofia**: Tech Review é caro (modelo Sonnet/Opus + leitura de ADRs + diff completo). Aplique apenas onde adiciona valor — área crítica, refactor cross-module, padrão novo. Para CRUD/wiring/config seguindo pattern existente, **QA basta**.

Ordem de avaliação (primeira que casar vence; ausência → `[qa, tech_review]`):

```
- match: tipo == "docs" OU "config_isolada" OU "constantes_isoladas"
         (sem código executável de domínio)                            → none

- match: tipo == "wiring/registry" puro
         (apenas Wire/DI providers, rotas em router, barrel exports,
         registro em init)                                              → [qa]

- match: tipo == "crud_handler" SOBRE pattern_existente
         (handler/route/controller seguindo padrão do projeto, repositorio
         sem regra de domínio nova, DTO trivial)                        → [qa]

- match: tipo == "service_simples"
         (service que delega ao repository com 0-1 sentinela; nenhuma
         regra de negócio complexa, nenhum side-effect externo)         → [qa]

- match: path em "auth" | "security" | "crypto" | "secrets/config"      → [qa, tech_review]
- match: path em "db_migrations"                                        → [qa, tech_review]
- match: tipo == "padrao_novo" OU "candidato_adr"                       → [qa, tech_review]
- match: tipo == "refactor_cross_module" (≥ 3 módulos/pacotes)          → [qa, tech_review]
- match: tipo == "service_complexo" (≥ 2 sentinelas, side-effects ext.) → [qa, tech_review]
- match: task_risk == "ALTO"                                            → [qa, tech_review]
- match: files_to_create_count >= 10                                    → [qa, tech_review]
- default                                                                → [qa, tech_review]
```

**Como o gerador de tasks classifica `tipo`** (heurística textual sobre o nome + arquivos da task):

| Sinais textuais | `tipo` inferido |
|---|---|
| `wire`, `provider`, `register`, `routes`, `swag`, `barrel`, `index.ts`, `mod.rs`, `__init__.py` | `wiring/registry` |
| `migration`, `schema`, `.sql` em pasta de migração, `prisma/migrations/` | `db_migrations` |
| `handler`, `controller`, `route`, `endpoint` + sem palavra-chave "novo padrão" + segue exemplo de outro handler do projeto | `crud_handler` |
| `service` + ≤ 1 sentinela declarada + sem integração externa nova | `service_simples` |
| `service` + ≥ 2 sentinelas OU upload/S3/HTTP externo OU race-condition tratada | `service_complexo` |
| `constante`, `const`, `enum` em arquivo isolado | `constantes_isoladas` |
| `config`, `env`, `viper`, `.env` em arquivo isolado | `config_isolada` |
| `docs`, `.md`, `swagger.yaml` puro | `docs` |
| Toca ≥ 3 pacotes / módulos distintos | `refactor_cross_module` |
| Decide algo que vira ADR (sinalizado pelo hook ADR do gerador) | `padrao_novo` |

> **Default conservador**: na dúvida entre `[qa]` e `[qa, tech_review]`, escolha `[qa, tech_review]`. Pular Tech Review indevidamente em área crítica é mais caro do que rodá-lo num CRUD trivial.

**Log obrigatório**: o orquestrador de execução (`*-run-tasks` e `agent-spec-taskcard-run`) DEVE logar a fonte de `gates` antes de invocar:

```
[T5] gates: [qa] (inferido: tipo=crud_handler, sem critical_paths)     model: sonnet
[T6] gates: [qa, tech_review] (declarado no frontmatter)                model: sonnet
[T1] gates: [qa, tech_review] (inferido: tipo=refactor_cross_module)    model: opus
```

---

## Tech Review Correction — Classificação `requires_qa_revalidation`

> Usada por `agent-spec-sdd-run-tasks`, `agent-spec-minispec-run-tasks` e `agent-spec-taskcard-run` no loop de correção do Tech Review (Gate 2). Decide se a re-rodada após correção precisa **passar pelo QA novamente** (re-validar lógica/comportamento) ou pode **pular o QA e ir direto a um novo Tech Review** (apenas conformidade técnica/code-review). Otimiza tokens e tempo evitando re-QA quando nada mudou no comportamento do código.

### Quando o algoritmo se aplica

- **Rejeição do QA (Gate 1)** → a próxima rodada **SEMPRE re-passa pelo QA** (o gate que reprovou precisa re-aprovar a correção). O algoritmo abaixo **não** se aplica.
- **Rejeição do Tech Review (Gate 2)** (`PARCIAL`/`REJEITADO`) → aplique o algoritmo sobre `problems[]` do JSON do Tech Review para decidir se o re-QA pode ser pulado.

### Categorias do JSON do Tech Review (Gate 2)

O `agent-spec-staff-architecture-review` retorna **`problems[]`** (lista única) onde cada item tem `severity` (`CRITICO|ALTO|MEDIO|BAIXO`) e `category`. Vocabulário canônico do TR e classificação:

| Categoria (TR) | Tipo | Justificativa |
|---|---|---|
| `architecture` | **revalidation_required** | Mudança estrutural altera fluxo, dependências e contratos — refazer testes |
| `security` | **revalidation_required** | Correção de vulnerabilidade afeta lógica de validação/autorização — re-QA mandatório |
| `technical_requirement` | **revalidation_required** | Implementar requisito técnico faltante muda comportamento |
| `testability` | **revalidation_required** | Implica mudar/criar testes — QA precisa re-executar a suíte |
| `error_handling` | **revalidation_required** | Mudança em tratamento de erro altera fluxo de exceções e respostas |
| `performance` | **revalidation_required** | Otimização que muda algoritmo/estrutura pode quebrar casos limite |
| `adr_compliance` | **revalidation_required** | Conformidade com ADR pode exigir mudança estrutural — conservador |
| `scope_deviation` | **revalidation_required** | Remover mudança fora de escopo altera surface area |
| `speculative_complexity` | **revalidation_required** | Remoção de abstração/feature especulativa altera surface area e pode quebrar usos inadvertidos — conservador |
| `code_quality` | code_review_only | Refactor sem mudança de comportamento (naming, legibilidade, magic numbers, duplicação local) |
| `project_pattern` | code_review_only | Adequar convenção do projeto (naming, estrutura, idioma, organização) sem mudar comportamento |
| `best_practices` | code_review_only | Clean code localizado (extrair função, coesão) sem mudança de comportamento — correções que mudem a forma do diff são capturadas pelos overrides abaixo |

> **Default conservador**: categoria desconhecida ou ausente → `revalidation_required = true`. Nunca pule QA por dúvida.

### Algoritmo de Classificação (sobre `problems[]` do Tech Review)

```
problemas_corrigir = [p for p in problems[] if p.severity in (CRITICO, ALTO, MEDIO)]

para cada p em problemas_corrigir:
    se p.category está em revalidation_required → return requires_qa_revalidation = true
    se p.category está ausente/desconhecida    → return requires_qa_revalidation = true (default conservador)

# Chegou aqui: TODOS os problemas bloqueantes estão em code_review_only
return requires_qa_revalidation = false
```

> Baixos não entram no cálculo: pela política débito-controlado só os baixos não disparam loop de correção — viram débito anotado. Críticos, altos e médios são todos bloqueantes e entram no cálculo.

### Sinais Adicionais (override)

Independente da categoria, FORÇAR `requires_qa_revalidation = true` se QUALQUER:

- `tocou_area_critica == true` (path em categoria sensível — ver "Critical Paths" acima).
- `qa_security_flags_not_empty` (QA original já reportou flags de segurança).
- `task_risk == "ALTO"` no frontmatter.
- O patch sugerido pelo Tech Review **adiciona/remove arquivos** ou muda a forma do diff (`git diff --stat` muda nº de arquivos vs. iteração anterior).

### Aplicação no Loop de Correção

Após receber o JSON do Tech Review com `status: REJEITADO`/`PARCIAL`:

1. Calcule `requires_qa_revalidation` (algoritmo + overrides).
2. Persista o resultado na memória lazy (`shared.temp_memory.dir`/`{task_id}.md`) sob `requires_qa_revalidation:` e log do motivo.
3. Aplique a correção do executor.
4. **Próxima rodada de validação**:
   - Se `requires_qa_revalidation == true` → volte ao Gate 1 (QA) → depois Gate 2 (Tech Review).
   - Se `requires_qa_revalidation == false` → **PULE QA**, vá direto para Gate 2 (Tech Review).
5. Logue em `shared.workflow_report.path` qual caminho foi tomado e a contagem de problemas por categoria.

> **Por que economizar QA aqui**: correções estritamente de code-review (renomear, formatar, extrair função sem mudar comportamento) **não alteram o comportamento testado pelo QA**. Re-rodar QA nesse caso queima tokens e tempo sem ganho. A classificação é determinística e conservadora (default re-QA), garantindo que mudanças de lógica nunca pulem o QA.

### Log Obrigatório da Decisão (auditoria)

Para cada aplicação do algoritmo, o orquestrador DEVE persistir em `shared.workflow_report.path` o bloco abaixo (substitua valores):

```markdown
### {task_id} — retry classification
- attempt: {N}
- problemas_por_categoria: { architecture: 0, code_quality: 2, project_pattern: 1, adr_compliance: 0, ... }
- overrides_ativos: [tocou_area_critica: false, task_risk: low, qa_security_flags: [], diff_stat_changed: false]
- requires_qa_revalidation: false
- decisao: PULE QA (próxima rodada vai direto a Tech Review)
- justificativa: "todos os problemas bloqueantes em code_review_only (code_quality + project_pattern)"
```

> **Por que log obrigatório**: o post-mortem `cadastro-pratos-franquia` levantou suspeita de que T10 (`naming/style`) foi re-QA indevidamente. Sem log auditável, impossível distinguir bug no algoritmo de execução correta. Com o log, o eval pode validar cada decisão.

### Categorias do `agent-spec-qa-validator` (Gate 1)

> **Importante**: o QA tem vocabulário **próprio**, distinto do Tech Review. Ele retorna `problemas.criticos[]/altos[]/medios[]/baixos[]`, cada item com campo `categoria` entre: `architecture`, `security`, `tests`, `logic`, `data_handling`, `error_handling`, `performance`, `concurrency`, `code_quality`, `naming`, `style`, `documentation`, `dead_code`, `imports`, `adr_compliance`.
>
> Esse campo serve para **classificação de débito e auditoria do loop de correção** — ele NÃO alimenta o algoritmo de skip de QA: quando a rejeição vem do QA, a próxima rodada sempre re-passa pelo QA (ver "Quando o algoritmo se aplica").

---

