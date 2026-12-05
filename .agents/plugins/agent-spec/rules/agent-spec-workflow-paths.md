---
trigger: glob
globs: "**/docs/specs/**, **/docs/prds/**, **/docs/adr/**, **/.agents/plugins/agent-spec/skills/agent-spec-*/**"
description: Regras comuns do agent-spec (parte 1/4): Paths compartilhados (run_report, workflow_report, temp_memory, pre_refinement, tech_alignment, glossário).
---
# agent-spec — Regras Comuns dos Workflows

> Carregada automaticamente quando o Claude está operando qualquer workflow do framework agent-spec (SDD, miniSpec, TaskCard, ADR) ou skills compartilhadas (agent-spec-pre-refinement, tech-alignment).
> Centraliza Critical Paths, paths compartilhados e convenções. Paths específicos de cada workflow estão em arquivos separados (`agent-spec-sdd-workflow-rules.md`, `agent-spec-minispec-workflow-rules.md`, `agent-spec-taskcard-workflow-rules.md`, `agent-spec-adr-workflow-rules.md`).

---

## Paths Compartilhados

> Variáveis dinâmicas: `{feature}`, `{version}`, `{task_id}` (ex.: `T1`, `T2`, `TC-001`). Substitua antes de ler/salvar.
> **NUNCA** use paths hardcoded — use os templates abaixo.

### Pré-Refinamento (entrada opcional do discovery — compartilhado entre SDD e miniSpec)
- **pre_refinement.path**: `/docs/specs/features/{feature}/{version}/pre-refinement.md`

### Tech Alignment (compartilhado entre SDD e miniSpec)
- **tech_alignment.path**: `/docs/specs/features/{feature}/{version}/tech-alignment.md`

### Handoff Backend → Frontend (gerado por `agent-spec-backend-contract-handoff`)
- **shared.handoff_frontend.path**: `/docs/specs/features/{feature}/{version}/handoff-frontend.md`  <!-- para TaskCard e entrada genérica, ver a tabela de outputs no SKILL.md da skill -->

### Design — Dois Níveis (compartilhado entre SDD e miniSpec — **opcional**, só frentes web/mobile)

O design é dividido em **dois níveis**, espelhando o glossário de domínio:

- **design_system.global.path**: `/docs/specs/design-system.md`
- **design.feature.path**: `/docs/specs/features/{feature}/{version}/design.md`

#### Quando vai pro GLOBAL vs FEATURE

| Vai pro **GLOBAL** (`design-system.md`) se… | Fica no **FEATURE** (`design.md`) se… |
|---|---|
| Tokens (cores, tipografia, espaçamento, raios, sombras) | Layout e composição das telas desta feature |
| Componentes da biblioteca visual reutilizáveis entre features | Estados visuais (loading/erro/vazio/sucesso) das telas desta feature |
| Breakpoints, grid, tema/dark mode do produto | Interações, motion e assets específicos da feature |
| Padrões de feedback visual canônicos (toasts, skeletons, empty states padrão) | Variações pontuais de um padrão global (sinalizar a sobrescrita) |

**Default em caso de dúvida**: FEATURE. Promover um padrão para o global é decisão explícita (afeta todas as features) — o inverso do glossário, porque design global impõe consistência visual imediata em todo o produto.

#### Por que dois níveis (e por que o global não tem `{version}`)

- **GLOBAL**: tokens e biblioteca de componentes têm vida útil maior que qualquer feature — são a fonte canônica da identidade visual do produto. Sem ele, cada feature redesenha botões/estados e a UI diverge silenciosamente.
- **FEATURE**: telas, jornadas visuais e estados são específicos da feature e mudam por versão — por isso `design.feature.path` é versionado (`{version}`), enquanto o global não.

#### Precedência na leitura

Consumidores (tech-spec, scope, tasks de UI, QA) leem **os dois**, nesta ordem:

1. `design_system.global.path` — padrões visuais canônicos do produto.
2. `design.feature.path` (se existir) — design específico da feature.
3. **Conflito**: o FEATURE sobrescreve. Raro e intencional — a skill consumidora deve sinalizar a sobrescrita ao usuário.

#### Lifecycle e quem escreve

- **Opcional por natureza**: features `backend` **nunca** têm design; features web/mobile triviais (ajuste sem impacto visual novo) podem pular. Ausência dos arquivos NÃO é erro — consumidores seguem o fluxo normal (a tech spec/scope especifica a UI nas próprias seções, como sempre fez).
- **Quem escreve**: duas skills user-invocable, com papéis distintos. **`agent-spec-generate-design`** é a dona do **FEATURE** (`design.md`) e faz updates **cirúrgicos** no global (promoção confirmada de tokens/componentes ao longo das features — crescimento lazy). **`agent-spec-design-system-bootstrap`** é a dona da **consolidação standalone do GLOBAL** (`design-system.md`): estrutura definições espalhadas (codebase, Figma, docs do time) sem precisar de feature como gatilho — bootstrap inicial ou enriquecimento. Skills consumidoras (tech-spec, scope, task-plan) **leem e referenciam** — nunca escrevem.
- **Quem consome**: `agent-spec-sdd-generate-tech-spec` (seções de Fluxos de Interface e Comportamento Visual viram referência ao design em vez de redefinição), `agent-spec-minispec-generate-scope`, geradores de tasks (design entra como arquivo de referência nas tasks de camada UI) e `agent-spec-qa-validator` (Camada 4 — completude dos estados visuais contra o design declarado).

### Domain Glossary — Dois Níveis (Global + Feature)

O glossário de domínio é dividido em **dois níveis** para acomodar termos que atravessam features (entidades de negócio) e termos restritos a uma única feature (regras operacionais específicas):

- **domain_glossary.global.path**: `/docs/specs/domain-glossary.md`
- **domain_glossary.feature.path**: `/docs/specs/features/{feature}/domain-glossary.md`

#### Quando vai pro GLOBAL vs FEATURE

| Vai pro **GLOBAL** se… | Fica no **FEATURE** se… |
|---|---|
| O termo é uma entidade de negócio que aparece (ou vai aparecer) em ≥ 2 features | É um conceito operacional restrito a essa feature |
| Existe relacionamento entre entidades de domínio | É uma regra/política específica da feature |
| Ex.: entidades centrais do produto (substantivos referenciados por múltiplas features) | Ex.: parâmetros/limites operacionais, estados de máquina internos, regras específicas do fluxo desta feature |

**Default em caso de dúvida**: GLOBAL. É mais fácil descer um termo do global pro feature do que descobrir depois que duas features divergiram silenciosamente.

#### Por que dois níveis (e não um só)

- **Por que ter GLOBAL**: entidades centrais do produto (substantivos que representam coisas do mundo real do negócio) tendem a aparecer em múltiplas features ao longo do tempo. Sem glossário cross-feature, cada feature redefine os termos e diverge ao longo do tempo. O global garante uma única fonte canônica para o vocabulário do **projeto/produto**.
- **Por que ter FEATURE também**: nem todo termo é compartilhado. Regras operacionais e conceitos transitórios poluiriam o global se fossem registrados lá. O glossário-feature preserva esse nível de detalhe sem inflar o canônico.
- **Por que SEM `/{version}/` em ambos**: tanto o global quanto o feature são fontes canônicas de **terminologia**, com vida útil maior do que uma versão específica. v1, v2, v3 da mesma feature compartilham o mesmo glossário-feature; todas as features compartilham o mesmo glossário-global.

#### Precedência na leitura

Skills consumidoras leem **os dois**, nesta ordem:

1. `domain_glossary.global.path` — termos canônicos do domínio.
2. `domain_glossary.feature.path` (se existir) — termos específicos da feature.
3. **Conflito** (mesmo termo nos dois): o FEATURE sobrescreve. Raro e intencional — só faz sentido quando a feature redefine deliberadamente um termo do domínio. Quando isso acontecer, a skill consumidora deve sinalizar a sobrescrita ao usuário.

#### Quando criar

Lazy — só quando alguma skill de spec (PRD, Intent, Tech Spec, Scope) ou de challenge (`/agent-spec-challenge-spec`) identificar terminologia que merece registro canônico. Features triviais ou puramente técnicas podem nunca ter glossário-feature, e projetos pequenos podem rodar muito tempo sem glossário-global.

#### Estrutura mínima (idêntica para ambos os níveis)

```md
# Glossário de Domínio — {Escopo}   ← {Escopo} = "Projeto" no global, ou "{Feature}" no feature

## Termos

**{Termo Canônico}**:
Definição em 1 frase do que o termo É (não o que faz).
_Evitar_: {alias1}, {alias2}

## Relacionamentos
- Uma **{TermoA}** produz uma ou mais **{TermoB}**
- Um **{TermoB}** pertence a exatamente um **{TermoC}**

## Ambiguidades resolvidas
- "{termo ambíguo}" era usado tanto para **{TermoX}** quanto **{TermoY}** — resolvido: são conceitos distintos.
```

#### Quem escreve

- Skills de geração (PRD / Intent / Tech Spec / Scope): **leem** ambos os níveis e validam terminologia contra eles. **Não escrevem** — apenas sinalizam termos novos ao final.
- Skill `/agent-spec-challenge-spec`: **dona** da criação/atualização. Durante o stress-test, ao canonizar um termo, decide com o usuário se ele vai pro **global** (cross-feature) ou **feature** (local) seguindo o critério acima.

### Relatório do Run (humano) + Workflow Report (telemetria)

> **Dois arquivos, dois públicos.** O `_run/run-report.md` é para **leitura humana** (o que foi feito, que débito sobrou, o que travou). O `_run/workflow-report.md` é o **log de telemetria de pipeline** consumido pela LLM (resume, eval de pipeline, rule mining). **Nunca misture telemetria no relatório humano** — foi exatamente essa mistura que tornava o `_run/run-report.md` ilegível.

- **shared.run_report.path**: `/docs/specs/features/{feature}/{version}/_run/run-report.md`
- **shared.workflow_report.path**: `/docs/specs/features/{feature}/{version}/_run/workflow-report.md`

> **Pasta `_run/` — artefatos gerados pelo pipeline.** Tudo que o run/geração **produz** (não autorado por humano) vive em `{version}/_run/`, separado da spec autorada (`prd`/`intent`, `tech_spec`/`scope`, `task_plan`, `tasks/`, `design`): `run-report.md` (relatório humano), `workflow-report.md` (telemetria), `rule-candidates.md`, `test-cases.json`, `qa_context.md`, `{sdd,minispec}_state.yaml` e `tmp/T{N}.md` (memória lazy efêmera). O orquestrador **cria `_run/` (e `_run/tmp/`) lazy**, na primeira escrita. Invariante: *se não foi autorado por humano, vive em `_run/`*.
>
> **Back-compat de leitura (OBRIGATÓRIA)**: features geradas **antes** desta migração têm o layout plano antigo (`{version}/qa-observations.md`, `.workflow-report.md`, `{sdd,minispec}_state.yaml`, `tasks/.tmp/`, etc.). Todo **leitor** (resume na FASE 0, `/agent-spec-debt-resolution`, mineração) DEVE tolerar ausência em `_run/` e cair no path plano antigo. **Escritores** sempre usam `_run/`; ao reescrever um snapshot/estado de uma feature legada, migra-se para `_run/` (não se mantém o arquivo antigo em paralelo).

#### `_run/run-report.md` — relatório humano (snapshot regenerável)

**NÃO é append-only.** É um **snapshot** reescrito por inteiro pelo orquestrador a cada task concluída/bloqueada e ao fim do run — sempre um retrato limpo do estado atual, nunca um log que cresce. Versionado (entra no Git). Estrutura canônica fixa (4 seções, sempre nesta ordem):

```markdown
# Relatório do Run — {feature}/{version}

> Relatório para revisão humana. Telemetria de pipeline (base_sha, retries, paralelismo, rule mining) vive em `_run/workflow-report.md`.

## 1. Resumo do Run

Status: {N}/{M} tasks concluídas · {testes verdes} · {análise estática}

| Task | Nome | Modelo | Arquivos | QA | Tech Review |
|------|------|--------|----------|-----|-------------|
| T1 | Infraestrutura JWT | opus | 2 criados, 5 mod | ✅ APROVADO | ✅ APROVADO |
| T2 | Base auth | opus | 6 criados | ✅ APROVADO | ✅ APROVADO_COM_OBSERVACOES |

## 2. Débitos Técnicos Não Resolvidos

> Anotados pela política débito-controlado (severidade baixa não bloqueia). Resolva tudo de uma vez com `/agent-spec-debt-resolution docs/specs/features/{feature}/{version}/`.

### D1 · baixo · project_pattern · T2 · Tech Review
- **Onde:** `lib/features/auth/model/authenticated_user.dart:4`
- **Problema:** `AuthenticatedUser` usa parâmetro posicional em vez de named required.
- **Impacto:** inconsistência com o padrão do projeto; o construtor fica frágil de evoluir (call sites quebram ao adicionar um campo).
- **O que fazer:** trocar para `const AuthenticatedUser({required this.id})`.

(Se não houver débito: `✅ Nenhum débito técnico anotado neste run.`)

## 3. Tasks Bloqueadas

(Se nenhuma: `✅ Nenhuma task bloqueada.` — senão, um bloco por task:)

### T{N} — BLOQUEADA após {k} tentativas
- **O que falhou:** {categoria + título do problema persistente do último gate}
- **Próximo passo:** revisar manualmente, ajustar a task/tech_spec e re-rodar.
- **Detalhe técnico:** ver `_run/workflow-report.md` (JSON dos gates preservado em `_run/tmp/T{N}.md` até cleanup).

## 4. Notas para Revisão Humana

(Apenas o que um humano precisa saber para julgar o run — NÃO telemetria. Ex.: escalação de modelo que sugere heurística inicial errada; decisão tomada interativamente; observação não-bloqueante relevante, como colisão de ID de caso de teste para limpeza futura. Se nada relevante: `Nada a destacar.`)
```

**Regras de geração do `_run/run-report.md`**:
- **Seção 1 (tabela)**: a MESMA tabela "Tasks Concluídas" emitida no relatório final em stdout. `Arquivos` = `{X} criados, {Y} mod` (conte do diff staged da task). `QA`/`Tech Review` = veredito final de cada gate; use `—` quando o gate não se aplica (`gates: [qa]` → `Tech Review = — (gates=[qa])`; `gates: none` → ambos `— (sem gates)`).
- **Seção 2 (débitos)**: um bloco `### D{n} · {severidade} · {categoria} · {task} · {gate}` por débito anotado (baixos pela política débito-controlado; médios legados quando aplicável). Os campos `Onde`/`Problema`/`Impacto`/`O que fazer` vêm direto do item do JSON do gate (`file:line`, `title`, `description`, `suggested_fix`). **Nunca descarte `file:line` nem `suggested_fix`** — alimentam a `/agent-spec-debt-resolution`. Severidade/categoria no idioma do gate de origem (QA pt-BR `baixo`; Tech Review inglês `BAIXO`).
- **Seção 3 (bloqueios)**: uma entrada por task que esgotou as 3 tentativas.
- **Seção 4 (notas)**: curadoria — só o que ajuda um humano a julgar o run. Telemetria crua NUNCA entra aqui (vai no `_run/workflow-report.md`).
- **Fonte primária de débito**: a Seção 2 é o que a `/agent-spec-debt-resolution` consome — mantenha-a parseável (ver `debt-collection.md`).

#### `_run/workflow-report.md` — telemetria de pipeline (append-only)

Log **append-only** (cresce durante o run), versionado, consumido pela LLM. Recebe TODA a telemetria de execução que antes poluía o `_run/run-report.md`:

- `[T{N}] base_sha=<sha>` (pré-execução — fallback do resume; ver "Mecânica de Execução Paralela");
- `### {task_id} — retry classification` (loop de correção do Tech Review) e `### T{N} — escalonamento automático` (escalação de modelo);
- `[Fase N] lote paralelo: ...`, `[Fase N] reconciliação: ...`, `[Fase N] fallback: ...`, `[Fase N] T{N} removida do lote: ...`;
- `[T{N}] ADRs injetadas no executor: ...` e `[T{N}] TR consultou: ...` (audit de ADR);
- `[T{N}] scope_deviation revertido: ...`, `[T{N}] staged: ...`, `T{N} executada sem gates`;
- `[run] executor resolvido: ...`, `[run] executor_discipline injetado ...`, `[run] rule_candidates: N ...`;
- resultado bruto de cada gate por fase (critérios, security_flags) quando útil ao eval.

**Criação**: lazy, na primeira linha do run. **Resume**: a FASE 0 dos orquestradores lê o `base_sha` daqui (não mais do `_run/run-report.md`).

### Casos de Teste — Persistência Lossless (artefato de geração)
- **shared.test_cases.path**: `/docs/specs/features/{feature}/{version}/_run/test-cases.json`

> **O que é**: persistência **integral** do JSON retornado pelo `agent-spec-qa-test-generator`. Quem escreve é o **orquestrador** que invocou o agente (`agent-spec-sdd-generate-tech-spec`, `agent-spec-sdd-generate-task-plan`, `agent-spec-minispec-generate-tasks`, `agent-spec-taskcard-generate`) — o contrato do agente NÃO muda (continua retornando apenas JSON). Cada caso ganha um campo extra `task_id` (`null` na fase de tech_spec; preenchido na distribuição/geração de tasks). **Semântica de escrita por contexto**: invocações da **mesma fase de geração** (fallback, batch, consolidação por camada, atualização de `task_id` na distribuição) fazem **merge append** por (`task_id`, `id`) — nunca removem casos já gravados; **re-execução da fase geradora** (ex.: regenerar o tech_spec) é regeneração — **sobrescreve** o arquivo, invalidando distribuições anteriores (o task-plan redistribui na próxima rodada).
>
> **Fluxo forward-only (canonicidade)**: generator → `_run/test-cases.json` → destrinchamento na task (subseção "Detalhamento dos Casos de Teste"). Após o destrinchamento, **a task markdown é canônica** — edições humanas acontecem nela e nunca são sobrescritas pelo JSON. Os gates (`agent-spec-qa-validator`, `agent-spec-staff-architecture-review`) **leem a task, nunca este arquivo**. Consumidores legítimos do JSON: redistribuição heurística do SDD (task-plan lê CTs do tech_spec sem re-parse lossy de markdown), recuperação de CTs cortados por débito (`/agent-spec-debt-resolution`), auditoria e re-render explícito (que avisa que sobrescreve edições).
>
> **Tolerância a ausência (back-compat)**: tasks `N/A — task não envolve código testável` não disparam o generator → não geram entrada; features geradas antes deste artefato não têm o arquivo. Consumidores DEVEM tolerar ausência com fallback aos formatos markdown.

