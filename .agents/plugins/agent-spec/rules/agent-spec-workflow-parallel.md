---
trigger: glob
globs: "**/docs/specs/**, **/docs/prds/**, **/docs/adr/**, **/.agents/plugins/agent-spec/skills/agent-spec-*/**"
description: Regras comuns do agent-spec (parte 4/4): Execução paralela de tasks e convenções gerais.
---
# agent-spec — Execução Paralela e Convenções

## Execução Paralela de Tasks (Fase de paralelismo declarado)

> Usada por `agent-spec-sdd-run-tasks` e `agent-spec-minispec-run-tasks` quando o `task_plan.md` marca tasks com `Pode Rodar em Paralelo? = Sim` na mesma fase. **NÃO se aplica a `agent-spec-taskcard-run`** — TaskCard é por definição 1 task por vez.
>
> **Motivação**: o post-mortem `cadastro-pratos-franquia` declarou T1+T2+T3+T4 paralelos no task_plan, mas o orquestrador ignorava a coluna. Rodaram sequenciais (~40min); em paralelo real seriam ~10min. Economia: ~30min por feature com fase paralela.
>
> **Correção de runs com conflito de ordem**: em várias execuções o flag `Pode Rodar em Paralelo?` foi **autorado por intuição** do gerador e os guards de execução eram **cegos a dependências de símbolo em arquivos ainda-não-criados** (o lote inclui tasks `A Criar`, então grep textual nunca acha o consumo). Resultado: tasks que dependiam entre si entravam no mesmo lote → conflito de ordem. As subseções abaixo tornam o paralelismo uma propriedade **derivada, conservadora e auditável**.

### Invariante de Paralelismo (contrato canônico — fonte única)

> Referenciado por geradores (`*-generate-task-plan` / `*-generate-tasks`, Regra 10d) e executores (`*-run-tasks`). É a definição única da semântica do flag.

**Paralelismo é DERIVADO, nunca autorado.** O autor de tasks declara apenas as **arestas** (`Dependências`) e dois conjuntos de símbolos por task (`Símbolos públicos criados`, `Símbolos consumidos de outras tasks`). O flag `Pode Rodar em Paralelo?` é **computado** a partir desses dados. **Default em qualquer incerteza: `Não`.**

Duas tasks `ti`, `tj` são **paralelo-seguras** se e somente se TODAS valem:

1. **Mesma fase** (coluna `Fase`).
2. **Independência no DAG**: nenhuma é ancestral nem descendente da outra (dependência direta OU transitiva) — calculado sobre o grafo de `Dependências`.
3. **Disjunção de símbolo**: `símbolos_consumidos(ti) ∩ símbolos_criados(tj) = ∅` E vice-versa. (Substitui o antigo grep textual em arquivos inexistentes.)
4. **Paths declarados disjuntos** (seções de arquivos a criar/modificar) — incluindo a lista de **arquivos de alta contenção** abaixo.
5. **Nenhuma toca arquivo de alta contenção** em comum.

Se qualquer condição não puder ser **provada**, o par NÃO é paralelo (conservador). Semântica do flag: "`Sim` = paralelizável com os demais pares prontos da mesma fase que também sejam paralelo-seguros entre si".

### Arquivos de Alta Contenção (agnóstico de stack)

> Arquivos de **registro compartilhado** que múltiplas tasks funcionais frequentemente tocam mesmo sem declarar (a Regra 6 manda absorver wire-up na task funcional — em lote paralelo isso converge no mesmo arquivo). Qualquer task que toque um desses é tratada como **sempre sobreposta** → força sequencial dentro da fase.

| Categoria | Exemplos de match (qualquer stack) |
|---|---|
| **DI / container / registro** | `**/container*`, `**/wire_provider*`, `**/wire_gen*`, `**/di/**`, `**/providers*`, `**/injector*`, registro de bean/IoC |
| **router / registry / menu** | `**/router*`, `**/routes*`, `**/routing*`, registro de endpoint, item de menu, tab, deeplink |
| **barrel / public exports** | `**/index.ts`, `**/index.js`, `**/mod.rs`, `**/__init__.py`, `**/library.dart`, public API agregada |
| **manifests / lockfiles** | `go.mod`, `go.sum`, `package.json`, `pyproject.toml`, `Cargo.toml`, `Cargo.lock`, `pubspec.yaml`, `pom.xml`, `build.gradle` |
| **migrations ledger** | diretório `**/migrations/**` (a ordem/numeração é estado compartilhado, mesmo que arquivos sejam distintos) |

> **Por que migrations entram aqui**: duas migrations "de arquivos distintos" compartilham a **ordem** (timestamp/sequência) — estado partilhado. Em paralelo geram colisão de numeração. Sequencial sempre.

### Reconciliação de Dependências (fonte única)

> O executor lê dependências de DOIS lugares (tabela do `task_plan.md` e seção 1 do `TN.md`). Eles podem divergir (RC de runs reais).

- **Autoritativa**: `TN.md` seção 1 (`Dependências`, `Símbolos públicos criados`, `Símbolos consumidos de outras tasks`).
- **Em divergência** entre `TN.md` e a tabela do `task_plan.md`: usar a **UNIÃO** das dependências (mais conservador) e registrar em `_run/workflow-report.md`:
  ```
  [Fase N] reconciliação: T3 deps divergem (task_plan: [T1] | T3.md: [T1, T2]) → união [T1, T2]
  ```
- Parsing tolerante de texto livre: `—`, `-`, `Nenhuma`, `N/A`, vazio ⇒ sem dependências. `T1, T2` / `T1 e T2` / `T1; T2` ⇒ `{T1, T2}`. Texto não-parseável (ex.: `T1 (após migração)`) ⇒ extrair os IDs `T\d+` e logar o resíduo como observação.

### Condições para Paralelizar (TODAS obrigatórias)

Um **lote paralelizável** é um subconjunto de tasks `prontas` (deps satisfeitas) em que **todo par** satisfaz o Invariante de Paralelismo acima. Operacionalmente:

1. **Mesma fase** no task_plan.md (coluna `Fase`).
2. **Todas com flag `Pode Rodar em Paralelo? = Sim`** (já derivado pelo gerador; o executor **re-verifica** — não confia cegamente).
3. **Independência no DAG**: remova do lote qualquer task que seja ancestral/descendente (direta/transitiva) de outra do lote.
4. **Disjunção de símbolo** (substitui o antigo grep textual): para cada par,
   ```
   for ti, tj in pairs(lote):
       if (ti.consumidos ∩ tj.criados) ≠ ∅ or (tj.consumidos ∩ ti.criados) ≠ ∅:
           remova o CONSUMIDOR do lote (mantém o produtor); rode o consumidor depois
   ```
   Se uma task declara consumir símbolo SEM apontar a task produtora, e algum par do lote o cria → conservador: remova o consumidor.
5. **Paths disjuntos** (a criar/modificar) **+ arquivos de alta contenção**:
   ```
   for ti, tj in pairs(lote):
       if (ti.paths ∩ tj.paths) ≠ ∅:                      remova ti e tj; sequencial
       if ti.toca_alta_contencao and tj.toca_alta_contencao: remova ambas; sequencial
   ```
6. **Limite de paralelismo**: máximo `MAX_PARALLEL = 4` tasks por lote. Lotes maiores quebram em ondas de 4. Razão: tool limits do Claude Code + custo de coordenação cresce não-linearmente.

> **Default conservador (inviolável)**: se QUALQUER guard não conseguir **provar** independência (dado ausente, símbolo sem origem, path ambíguo), a task cai para **sequencial**. Falso-sequencial custa minutos; falso-paralelo corrompe a ordem.

### Mecânica de Execução Paralela

Para cada task `ti` do lote:

1. **`base_sha` comum** capturado UMA VEZ antes do lote: `base_sha = git rev-parse HEAD`. Todas as tasks do lote usam o MESMO `base_sha` para o filtro `git diff <base_sha> -- <paths>`.
2. **Lançamento concorrente**: numa ÚNICA mensagem do orquestrador, despachar todos os `invoke_subagent({...})` do executor das tasks do lote em paralelo (multiple tool calls no mesmo turn).
3. **Aguardar TODOS** os executores retornarem antes de prosseguir.
4. **Persistir `executor_summary[ti]` em memória** (output enxuto de cada executor) — sem arquivo intermediário. `base_sha` (comum) + `executor_summary[ti]` (por task) viajam inline no prompt dos gates.
5. **Gates em paralelo POR TASK**: cada `ti` tem seu próprio pipeline `invoke_subagent(agent-spec-qa-validator)` → `invoke_subagent(agent-spec-staff-architecture-review)` que pode rodar em paralelo com os pipelines de outras tasks do lote.
   - **Dentro de uma task**: QA → Tech Review continua **sequencial** (Tech Review precisa do sumário do QA).
   - **Entre tasks**: pipelines isolados → totalmente paralelizáveis.
   - **Guard de recursos de teste (suítes concorrentes)**: o QA é o único gate que EXECUTA testes — N QAs paralelos rodam N suítes simultâneas no MESMO working tree. Se **≥ 2 tasks do lote** têm testes de **integração ou E2E** não-vazios (seções de testes com DB/porta/fixture/filesystem compartilháveis), **serialize a etapa de QA do lote** (executores paralelos; QAs um por vez, em ordem de ID) — colisão de recursos gera flake e queima tentativas do limite de 3. Exceção: se o isolamento for provado (ex.: banco in-memory/efêmero POR suíte, portas dinâmicas), QAs podem rodar em paralelo; logue a prova. Tasks só com testes unitários puros não disparam o guard.
6. **Stage real sequencial**: após TODOS os **gates aplicáveis** do lote aprovarem (Tech Review quando declarado; apenas QA para `gates: [qa]`; nenhum gate para `gates: none`), faça `git add` numa ordem determinística (ID da task ascendente). Tasks fast-path **também são staged** — sem isso terminariam unstaged (e arquivos novos, untracked). Razão da ordem determinística: estado do index reprodutível entre runs.
7. **Falha em um membro do lote**:
   - Se UMA task falhou em QA ou Tech Review → entra em loop de correção isoladamente (não trava as outras).
   - **Guard executor×QA (correção concorrente)**: o executor de correção só pode ser despachado quando **nenhum QA de outra task do lote estiver executando suíte** (integração/E2E/suíte completa) — executor editando o working tree durante uma suíte em execução causa falha de compilação/flake em task inocente, queimando tentativa do limite de 3. Drene os QAs pendentes do lote antes de iniciar a correção. QAs de testes unitários puros e escopados não disparam o guard.
   - As demais tasks do lote que aprovaram são `staged` e marcadas concluídas normalmente.
   - A task em loop continua até esgotar 3 tentativas; se bloquear, marca `Bloqueado` e segue.

### Pseudo-algoritmo

```
fase_atual = primeira_fase_com_tasks_prontas()
tasks_fase = tasks de fase_atual com Status="A Fazer"

# Reconcilia deps (TN.md autoritativa ∪ tabela); constrói DAG
deps = reconcilia_deps(tasks_fase)        # ver "Reconciliação de Dependências"

# Detecta lote paralelizável — re-verifica o flag derivado (não confia cego)
candidatos = [t for t in tasks_fase if t.paralelo == "Sim"]
lote = aplique_guards(candidatos, deps)   # DAG independente + disjunção de símbolo
                                          # + paths disjuntos + alta contenção
lote = lote[:MAX_PARALLEL]
# Qualquer guard sem prova de independência → task removida (sequencial)

# Tasks fora do lote: sequenciais
sequenciais = tasks_fase - lote

# Execução do lote
base_sha = git rev-parse HEAD
dispatch_parallel([invoke_subagent(executor, ti) for ti in lote])
aguarde_todos()
executor_summary = {ti.id: ti.output_enxuto for ti in lote}   # em memória, não em arquivo

# Gates paralelos por task (recebem base_sha + executor_summary[ti] INLINE)
dispatch_parallel([pipeline_gates(ti) for ti in lote])
aguarde_todos()

# Stage determinístico
for ti in sorted(lote_aprovados, key=lambda t: t.id):
    git add -- <ti.paths>

# Em seguida, rode as sequenciais da mesma fase
for ti in sequenciais: ...

# Próxima fase
```

### Log Obrigatório do Lote

```
[Fase 1] lote paralelo: T1, T2, T4 (DAG independente + símbolos disjuntos + paths disjuntos)
[Fase 1] base_sha=abc1234
[Fase 1] dispatch_parallel: 3 executores em paralelo
[Fase 1] aprovados: T1, T2 | em retry: T4 (QA: CRITICO em CT-010)
[Fase 1] staged sequencial: T1 → T2
```

### Fallback Automático para Sequencial

Se QUALQUER guard não provar independência, o orquestrador remove a task do lote e faz **fallback determinístico para sequencial**, registrando o motivo **específico** em `_run/workflow-report.md`:

```
[Fase 1] T3 removida do lote: consome símbolo `service.EmailSender` criado por T2 (disjunção de símbolo)
[Fase 1] T5 removida do lote: toca arquivo de alta contenção `internal/di/container.go` (compartilhado com T2)
[Fase 1] paralelismo descartado: T2.paths ∩ T3.paths = ["internal/api/handlers/franchise_dish/wire_provider.go"]
[Fase 1] reconciliação: T3 deps divergem (task_plan: [T1] | T3.md: [T1, T2]) → união [T1, T2]
[Fase 1] fallback: sequencial T1 → T2 → T3 → T4
```

---

## Convenções

| Elemento | Convenção | Exemplo |
|----------|-----------|---------|
| Nome da feature (`{feature}`) | kebab-case, minúsculas, sem acentos | `autenticacao-oauth2`, `cardapio-digital` |
| Versão (`{version}`) | `v1`, `v2`, ... (incremental). Variante de limpeza: `v{N+1}-debits` (criada por `agent-spec-debt-resolution` para resolver débito anotado — skills que parseiam `{version}` devem aceitar o sufixo `-debits`) | `v1`, `v2-debits` |
| Diretório da feature | `/docs/specs/features/{feature}/{version}/` | `/docs/specs/features/cardapio-digital/v1/` |
| Variante (`{variant}`) | `web`, `mobile` ou `backend` — registrada em `_run/sdd_state.yaml`/`_run/minispec_state.yaml` (raiz e em `steps.<step>`) e na seção 1 do `tech_spec.md`/`scope.md`. **NÃO** entra no path (mantém-se `tech_spec.md`/`scope.md` sem sufixo). | `variant: backend` |
