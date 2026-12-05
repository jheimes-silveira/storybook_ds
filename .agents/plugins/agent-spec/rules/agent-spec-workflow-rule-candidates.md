---
trigger: glob
globs: "**/docs/specs/**, **/docs/prds/**, **/docs/adr/**, **/.agents/plugins/agent-spec/skills/agent-spec-*/**"
description: Regras comuns do agent-spec (parte 2/4): Coleta e formato de rule_candidates.
---
# agent-spec — Rule Candidates

### Candidatos a Regra (rule mining — append-only durante o run)
- **shared.rule_candidates.path**: `/docs/specs/features/{feature}/{version}/_run/rule-candidates.md`

> **Para que serve**: log append-only de **sinais** que podem virar regra de projeto. Cada agente do framework (executores via os orquestradores de execução — `*-run-tasks` e `agent-spec-taskcard-run` —, `agent-spec-qa-validator`, `agent-spec-staff-architecture-review`) emite linhas conforme detecta sinais canônicos durante o run. **Nenhum agente decide se vira regra** — a skill `agent-spec-mine-rule-candidates` consolida sinais de múltiplos runs e entrega clusters para `agent-spec-curate-project-rules` aplicar teste de fricção e definir colocação.
>
> **Por que separar de `workflow_report`**: o `_run/workflow-report.md` é log de **decisão de pipeline** (retry classification, lote paralelo, gates pulados); é consumido pelo eval de pipeline. `_run/rule-candidates.md` é log de **convenção/decisão repetida**; é consumido pela mineração offline. Misturar polui ambos os consumidores. (Nenhum dos dois é o `_run/run-report.md`, que é o relatório humano.)
>
> **Lifecycle**: criado lazy (só na primeira emissão), versionado normalmente (commitado junto com a feature), nunca apagado pelo orquestrador. Mineração lê histórico cross-feature.

#### Vocabulário canônico de sinais

| Sinal | Quem emite | O que captura |
|---|---|---|
| `executor_askquestion` | `*-run-tasks` / `agent-spec-taskcard-run` | Executor disparou `ask_question` (convenção ausente forçou pergunta). |
| `pre_refinement_decision` | `*-run-tasks` / `agent-spec-taskcard-run` | Decisão registrada na subseção "Decisões já tomadas (fora de negociação)" do agent-spec-pre-refinement (seção 11). |
| `exemplar_file_read` | `*-run-tasks` / `agent-spec-taskcard-run` | Executor leu arquivo "exemplar" para imitar estilo (convenção não escrita). |
| `repeated_fixture` | `agent-spec-qa-validator` | Mesma fixture/mock/setup usado em ≥2 testes do run. |
| `repeated_assertion_shape` | `agent-spec-qa-validator` | Padrão de assert idêntico em ≥3 lugares. |
| `convention_drift` | `agent-spec-staff-architecture-review` | Finding categoria `project_pattern` cuja causa-raiz é convenção não escrita — o Tech Review mapeia para o sinal `convention_drift`. |
| `scope_deviation` | `agent-spec-staff-architecture-review` | Finding categoria `scope_deviation`. |
| `speculative_complexity` | `agent-spec-staff-architecture-review` | Finding categoria `speculative_complexity`. |

> **Vocabulário fechado**: não invente novos sinais. Se um padrão recorrente não cabe em nenhum dos 8, é candidato a expansão do vocabulário — abra discussão antes de emitir.

#### Schema do arquivo (formato "tópico por candidato")

> **Por que NÃO é tabela**: uma tabela `timestamp | signal | evidence` é compacta mas ilegível — não diz **que regra** o sinal sugere nem **o que ela faria**. O formato abaixo é **um tópico (`##`) por sinal emitido**, com a regra sugerida e uma explicação em linguagem simples, para que qualquer pessoa (ou a `agent-spec-mine-rule-candidates`) entenda o candidato sem decifrar a evidência crua.

Cada emissão **anexa uma seção** (nunca reescreve as anteriores):

```markdown
# Rule candidates — {feature}/{version}

> Append-only. Cada tópico abaixo é um candidato a regra detectado durante um run.
> Consumido por `/agent-spec-mine-rule-candidates` (agrupa por tema) e `/agent-spec-curate-project-rules` (decide se vira regra).

## [executor_askquestion] Status HTTP para recurso ausente

**Regra que isto sugere:** padronizar o status de "recurso não encontrado" (404 vs 422) nos handlers.

**O que ela faria (simples):** sem essa regra o executor não sabe qual status usar e PARA para perguntar; com ela, todo handler responde igual para recurso inexistente.

- Evidência: "Devo retornar 404 ou 422 em pedido inexistente?" — `T03 / handler de pedido`
- Sinal: `executor_askquestion` · Origem: `agent-spec-sdd-run-tasks` · 2026-05-29T14:30:00Z

---

## [convention_drift] Logging estruturado inconsistente

**Regra que isto sugere:** todo log usa `zap.Field`, nunca struct literal solta.

**O que ela faria (simples):** uniformiza os logs para a ingestão/parse não quebrar; hoje há mistura dos dois estilos entre serviços.

- Evidência: struct vs `zap.Field` — `services/payments/processor.go:48`
- Sinal: `convention_drift` · Origem: `staff-review` · 2026-05-29T14:40:48Z
```

**Regras de emissão**:
- **Uma seção `##` por sinal.** O título segue `[<signal>] <tema curto>` — `tema` é o assunto em 3-6 palavras (vira o cabeçalho navegável).
- **`Regra que isto sugere`**: 1 linha, o que a regra diria (substantivo + decisão; o imperativo final é da `curate`). Não invente — derive do que foi observado.
- **`O que ela faria (simples)`**: 1-2 frases em linguagem de quem não viu o run — qual erro/atrito aconteceu e o que a regra garantiria na próxima vez. É o campo que torna o arquivo legível; nunca omita.
- **`Evidência`**: texto curto + (quando possível) `path:linha` clicável. Sem evidência verificável → não emita. **O `path:linha` aqui é prova factual do que ocorreu no run (rastreabilidade) — não confundir com o exemplo da regra**: quando este candidato virar regra, a `agent-spec-curate-project-rules` gera um **exemplo de forma inline** (✅/❌, sem `path`), nunca reaproveita este ponteiro como exemplo.
- **Linha de metadados**: `Sinal · Origem · timestamp (ISO-8601)`. O `context` (task/escopo) entra na Evidência.
- **Separe seções com `---`.** Append puro — nunca reescreva seções anteriores.

#### Persistência pelo orquestrador

Os agentes `agent-spec-qa-validator` e `agent-spec-staff-architecture-review` retornam sinais via campo `rule_candidates_emitidos[]` no JSON (não escrevem em arquivo). O orquestrador (`agent-spec-sdd-run-tasks`, `agent-spec-minispec-run-tasks`, `agent-spec-taskcard-run`) é responsável por **traduzir esses sinais em linhas append-only** no `shared.rule_candidates.path`. Além disso, o próprio orquestrador emite 3 sinais que só ele observa.

**Regra de criação lazy do arquivo**: o `_run/rule-candidates.md` só nasce quando o **primeiro sinal qualificado** é emitido no run. Se nada qualifica, **não crie** o arquivo (evita poluir o histórico da feature com arquivos vazios). Ao criar, escreva só o cabeçalho (as seções `##` vêm depois, uma por sinal):

```markdown
# Rule candidates — {feature}/{version}

> Append-only. Cada tópico abaixo é um candidato a regra detectado durante um run.
> Consumido por `/agent-spec-mine-rule-candidates` (agrupa por tema) e `/agent-spec-curate-project-rules` (decide se vira regra).
```

**Trigger points por orquestrador**:

| Momento | Ação | Sinais resultantes |
|---|---|---|
| **Após QA aprovar/rejeitar** (`agent-spec-qa-validator`) | Ler `rule_candidates_emitidos[]` do JSON e **anexar uma seção por item**, com `source: "agent-spec-qa-validator"`. | `repeated_fixture`, `repeated_assertion_shape` |
| **Após Tech Review aprovar/parcial/rejeitar** (`agent-spec-staff-architecture-review`) | Mesmo procedimento, com `source: "staff-review"`. | `convention_drift`, `scope_deviation`, `speculative_complexity` |
| **Executor disparou `ask_question`** durante a execução | Append seção com `source: "{nome-do-orquestrador}"`, `signal: "executor_askquestion"`, `evidence: <pergunta literal> — <task_id>/<escopo>`. O orquestrador **autora** `tema`/`regra_sugerida`/`explicacao` a partir da pergunta (ele tem o contexto). | `executor_askquestion` |
| **Fase 0 do orquestrador, ao carregar agent-spec-pre-refinement** | Se a subseção "Decisões já tomadas (fora de negociação)" (seção 11) tem itens, append **uma seção por decisão** com `signal: "pre_refinement_decision"`, `evidence: <decisão literal>`; `tema`/`regra_sugerida`/`explicacao` derivados da decisão. | `pre_refinement_decision` |
| **Executor leu arquivo "exemplar"** (declarado em `arquivos_referencia` da task ou citado pelo executor como modelo) | Append seção com `signal: "exemplar_file_read"`, `evidence: <path do arquivo lido> — <task_id>/<escopo>`; `regra_sugerida` ≈ "apontar `<exemplar>` como padrão de `<tipo>`". | `exemplar_file_read` |

**Tradução JSON → seção**:

Para cada item de `rule_candidates_emitidos[]`, anexe:

```markdown

## [{item.signal}] {item.tema}

**Regra que isto sugere:** {item.regra_sugerida}

**O que ela faria (simples):** {item.explicacao}

- Evidência: {item.evidence}{ — `item.context` se houver}
- Sinal: `{item.signal}` · Origem: `{source}` · {ISO-8601 do momento da emissão}

---
```

Gates que não retornarem `tema`/`regra_sugerida`/`explicacao` (contrato antigo): o orquestrador **deriva** os três do `evidence`+`context` (fallback best-effort) e loga a derivação — nunca grava seção sem o "O que ela faria". O `occurrences[]` do JSON **não vai para a seção** — fica no JSON original do gate (já persistido) para a `agent-spec-mine-rule-candidates` consultar as linhas exatas.

**Deduplicação intra-run**: antes de anexar, o orquestrador grepa o `_run/rule-candidates.md` pelo título da seção (`[{signal}] {tema}`, case-insensitive) **e** pela `evidence`. Se já existe seção equivalente no mesmo run, **pule** (evita duplicar quando QA + Tech Review reportam o mesmo padrão). Deduplicação cross-feature é responsabilidade da `agent-spec-mine-rule-candidates`.

**Falhas não-bloqueantes**: se o append falhar (path inválido, permissão, etc.), registre em `shared.workflow_report.path` como observação e siga. **Nunca** rejeite a task por falha de instrumentação de rule mining.

**Log do orquestrador**: emita uma linha em `shared.workflow_report.path` ao final do run com a contagem total de candidatos persistidos:

```
[run] rule_candidates: N sinais persistidos em <shared.rule_candidates.path> (qa=X, staff=Y, orquestrador=Z)
```

Se N == 0, **não** crie o arquivo nem logue (evita ruído).

### Memória Temporária (lazy — só nasce em rejeição de gate)
- **shared.temp_memory.dir**: `/docs/specs/features/{feature}/{version}/_run/tmp/`
- **shared.temp_memory.pattern**: `{task_id}.md`

> **Por que dentro da pasta da feature**: manter a memória temporária dentro de `_run/tmp/` (já gravável como qualquer arquivo da feature) evita depender de pastas protegidas de configuração e mantém a memória co-localizada com as tasks que ela descreve.
>
> **Limpeza**: o diretório `_run/tmp/` deve estar listado em `.gitignore` para evitar que arquivos efêmeros (memória lazy) sejam versionados. A skill orquestradora deleta cada arquivo após aprovação dos gates.
>
> **Contexto da execução (NÃO mais em arquivo)**: `base_sha` e sumário do executor (4-6 linhas) passam **inline em `instrucoes`** do QA e do Tech Review. A versão anterior gravava um arquivo `{task_id}-execution-summary.md` com `git diff --stat`, hashes SHA-256 pré/pós e paths consolidados — campos que QA/Tech Review na prática não consultavam (Tech Review GERA diff sozinho via `git diff <base_sha> -- <path>`). Cortado em prol de fluxo mais simples e ~300-800 tokens × 2 gates × N tasks economizados por run.

### Specs (varredura cross-feature)
- **shared.specs_root**: `/docs/specs`
- **shared.specs_glob**: `/docs/specs/**/*.md`
- **shared.prds_glob**: `/docs/prds/**/*.md`  <!-- PRDs do SDD vivem fora de /docs/specs (ver sdd.prd.path) — varreduras de duplicação/conflito devem cobrir os DOIS globs -->

---

