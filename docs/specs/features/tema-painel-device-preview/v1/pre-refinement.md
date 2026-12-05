# Pré-Refinamento — Brainstorm de Produto

> Artefato **intermediário** (anterior ao PRD / INTENT / TaskCard), produto de um brainstorm em **Tree of Thought**: divergir os rumos possíveis, podar com o usuário e convergir.
>
> **Legenda:**
> - Linhas sem marcação = **FATO** (afirmado pelo usuário).
> - `[HIPÓTESE]` = inferência da skill que precisa ser validada.
> - `[DÚVIDA]` = ponto em aberto, detalhado na seção 13.
> - `[fora do escopo do projeto]` = rumo que extrapola o que este projeto se propõe a ser.

---

## 1. Metadados

- **Nome da Ideia / Feature**: Tema customizável da janela de opções do Device Preview (`tema-painel-device-preview`)
- **Fonte da ideia**: texto livre
- **Autor**: Usuário + Product Discovery Partner
- **Data**: 2026-12-05
- **Versão**: v1
- **Status**: Pronto para próxima etapa
- **Relacionados**: feature `paineis-redimensionaveis-device-preview/v1` (mesma área de painéis laterais, mas sobre redimensionamento); ADR-0003 (`docs/adr/0003-estado-interno-com-provider-e-escopo-de-tema-isolado.md`); ADR-0004 (`docs/adr/0004-mini-design-system-interno-e-preview-via-device-frame.md`); `lib/src/theme/storybook_theme.dart`; `lib/src/device_preview/views/tool_panel/tool_panel.dart`

---

## 2. Ideia Resumida (uma frase)

Tornar a janela de opções do DevicePreview tematizável por um model público dedicado — cores, bordas, estilo/tipografia, cor de fundo e linha divisória liga/desliga —, abrindo no tema claro por padrão, com o campo de seleção de dispositivo recolhível ao clique e a documentação do model (com o efeito de cada opção) no `README.md`.

---

## 3. Esqueleto do Tema (Fase 1 — ramos da árvore)

> Os 3-5 rumos de alto nível que enquadram a feature do ponto de vista de produto. Cada ramo é uma dimensão a explorar, não um requisito fechado. Marque o status definido com o usuário na Fase 1.

| # | Ramo | Status (Fase 1) |
|---|------|-----------------|
| A | Tema padrão (claro vs. escuro) — qual estado inicial e como alternar para escuro | explorar |
| B | Model de tema da janela de opções — quais propriedades expor e documentar | explorar |
| C | Superfície do modelo — onde vive (estender `StorybookTheme` vs. model dedicado) e alcance (painel direito vs. ambos) | explorar |
| D | Campo seletor do Device preview — recolher/expandir opções ao clicar + personalização visual | explorar |
| E | Documentação no README — como usar e criar o model, com o efeito de cada opção | explorar |

---

## 4. Árvore de Rumos (Fase 2 — Tree of Thought)

> Para cada ramo aprovado: as direções candidatas exploradas (com exemplo concreto e viabilidade), a direção escolhida e as podadas/adiadas. Esta é a memória do brainstorm — mostra o caminho percorrido, não só o destino.

### Ramo A — Tema padrão (claro vs. escuro)

**Direções candidatas:**

- **A1 — Claro fixo como default**: a janela de opções abre sempre no tema claro; escuro só quando o consumidor aplica `StorybookThemePresets.dark`.
  - _Exemplo:_ ao abrir o showroom, o painel de ferramentas já vem claro; quem preferir escuro escolhe o preset.
  - _Viabilidade:_ baixa — reusa `StorybookThemePresets.light` já existente; hoje o default efetivo puxa escuro via `toolbarTheme`.
- **A2 — Claro default, seguindo o brilho do app**: se o app consumidor estiver em dark mode, o painel acompanha.
  - _Exemplo:_ app em `ThemeMode.system` + SO escuro → painel escuro; caso contrário, claro.
  - _Viabilidade:_ média — exige ler `Theme.brightness` no shell do Storybook.
- **A3 — Claro default + toggle no model**: o estado inicial fica configurável (`defaultMode`).
  - _Exemplo:_ `StorybookToolPanelTheme(defaultMode: light)`.
  - _Viabilidade:_ baixa, porém amplia a superfície pública do model.

**Direção escolhida**: **A1** — resolve a dor literal ("o padrão deve vir claro") sem inflar a API pública.
**Podadas / adiadas**: **A2** (adiada — depende de decisão de seguir o brilho do app, que amplia o comportamento); **A3** (adiada para v2 — toggle de estado inicial não é necessário enquanto claro fixo atende).

### Ramo B — Model de tema da janela de opções (propriedades)

**Direções candidatas:**

- **B1 — Mínimo literal**: cor de fundo + liga/desliga linha divisória + cor da linha.
  - _Exemplo:_ `background: white, showDivider: false`.
  - _Viabilidade:_ baixa, mas não cumpre "incluir todas as opções".
- **B2 — Conjunto completo plano do painel**: fundo, cores (texto/ícones), borda (cor/largura/raio), tipografia dos textos, divisórias (on/off + cor/espessura) e título do AppBar, tudo num model plano.
  - _Exemplo:_ tabela "propriedade → efeito" documentada no `README.md`.
  - _Viabilidade:_ média — parte já existe em `StorybookTheme` (bordas, tipografia do título, cores de ícone); faltam explicitamente **cor de fundo** e **linha divisória liga/desliga**.
- **B3 — Granular por subseção** (AppBar / lista de dispositivos / seletor / divisórias), cada grupo com seu submodel.
  - _Exemplo:_ `ToolPanelAppBarTheme`, `DeviceListTheme`, `SelectorTheme`.
  - _Viabilidade:_ média-alta — mais organizado, porém com mais superfície pública e mais difícil de documentar de forma enxuta.

**Direção escolhida**: **B2** — "incluir todas as opções e documentar os seus efeitos" pede o conjunto completo, mas em um model plano (mais simples de documentar e de usar que B3).
**Podadas / adiadas**: **B1** (descartada — não cobre "todas as opções"); **B3** (adiada — granularidade por subseção pode virar refactor futuro se o model crescer demais).

### Ramo C — Superfície do modelo (onde vive + alcance)

**Direções candidatas:**

- **C1 — Estender o `StorybookTheme` existente**: adicionar os campos novos (fundo do painel, divisória) no tema atual.
  - _Exemplo:_ `StorybookTheme(toolPanelBackground: ...)`.
  - _Viabilidade:_ baixa esforço, mas engorda um tema que já cobre o "chrome" todo e mistura responsabilidades.
- **C2 — Novo model dedicado `StorybookToolPanelTheme`**: separa o tema do painel de opções do tema geral.
  - _Exemplo:_ `Storybook<T>` ganha um getter `toolPanelTheme`.
  - _Viabilidade:_ média — separação limpa e alinhada ao pedido "model da janela de opções"; segue o padrão de models públicos já adotado (`StorybookPanelsConfig` em `lib/src/models/`).
- **C3 — Novo model composto dentro do `StorybookTheme`**: `storybookTheme.toolPanel` agrupa os campos do painel.
  - _Exemplo:_ `storybookTheme.copyWith(toolPanel: ...)`.
  - _Viabilidade:_ média, mas amarra o tema do painel ao ciclo de vida do `StorybookTheme` geral.

**Direção escolhida**: **C2 — model dedicado, aplicado aos DOIS painéis laterais** (esquerdo de atributos e direito de ferramentas do DevicePreview), mantendo o `StorybookTheme` geral para o restante do chrome.
**Podadas / adiadas**: **C1** (descartada — mistura responsabilidades no tema geral); **C3** (descartada — compor dentro do `StorybookTheme` acopla desnecessariamente).

### Ramo D — Campo seletor do Device preview

**Direções candidatas:**

- **D1 — Só visual**: customizar cores/borda/texto do seletor via model, sem mudar comportamento.
  - _Exemplo:_ mudar a cor de fundo do dropdown de dispositivos.
  - _Viabilidade:_ baixa.
- **D2 — Recolhível + visual**: clicar no campo mostra/oculta a lista de opções, e o visual é personalizável pelo model.
  - _Exemplo:_ clicar no seletor de dispositivo abre/fecha o menu em vez de ficar sempre aberto.
  - _Viabilidade:_ média — atende ao pedido "quando é clicado ele oculta ou mostra as opções".
- **D3 — Recolhível com estado lembrado**: além do D2, lembra aberto/fechado entre sessões (via storage existente).
  - _Exemplo:_ reabrir o showroom mantém o seletor no estado anterior.
  - _Viabilidade:_ média — reusa `DevicePreviewStorage`, mas adiciona persistência de estado de UI do seletor.

**Direção escolhida**: **D2** — cobre o comportamento pedido (recolher/expandir ao clique) somado à personalização visual via model.
**Podadas / adiadas**: **D1** (descartada — não resolve o "oculta ou mostra as opções"); **D3** (adiada para v2 — lembrar o estado entre sessões não é essencial agora).

### Ramo E — Documentação no README

**Direções candidatas:**

- **E1 — Seção no `README.md`**: exemplo mínimo de uso + tabela "propriedade → efeito" de todas as opções do model.
  - _Exemplo:_ seção "Personalizando a janela de opções" com snippet e tabela completa.
  - _Viabilidade:_ baixa — atende ao pedido "incluir no readme ... documentar os seus efeitos".
- **E2 — Documento à parte** (`docs/tool-panel-theme.md`) com link no README.
  - _Viabilidade:_ baixa, mas exige um clique extra para o consumidor.
- **E3 — Documentação via dartdoc + exemplo em `example/lib/`**: comentários no código mais um tema customizado no exemplo.
  - _Viabilidade:_ baixa — útil como complemento, mas não cumpre o "incluir no README".

**Direção escolhida**: **E1** — o pedido cita explicitamente "incluir no `README.md` ... documentar os seus efeitos"; a tabela garante o efeito de cada opção.
**Podadas / adiadas**: **E2** (descartada — o README já é o ponto de entrada do pacote); **E3** (mantida como complemento opcional, não substitui E1).

---

## 5. Problema

- **Qual é a dor real hoje?** A janela de opções do DevicePreview abre com aparência escura por padrão e não expõe um model dedicado para customizar sua identidade visual (fundo, bordas, tipografia, divisórias). Além disso, o campo de seleção de dispositivo não pode ser recolhido/expandido pelo usuário.
- **Como o problema aparece no dia a dia?** Times que publicam um showroom de Design System querem que o painel de opções combine com a identidade visual do produto (ex.: fundo branco, sem divisórias), mas hoje não têm como fazê-lo sem editar código interno do pacote; e o seletor de dispositivo sempre aberto ocupa espaço e não oferece controle.
- **Quem sente o impacto?** Desenvolvedores/designers que operam o Storybook e, principalmente, desenvolvedores consumidores do pacote `storybook_ds` que querem apresentar o showroom com a cara do seu Design System.
- **Por que resolver agora?** O pacote já possui a base de tema (`StorybookTheme`/`StorybookThemeScope`) e a feature anterior de painéis redimensionáveis consolidou a área dos painéis laterais; falta a camada de customização visual e a documentação correspondente.

---

## 6. Objetivo Principal

- **Qual é o resultado esperado ao final?** Existe um model público dedicado (`StorybookToolPanelTheme`) que permite customizar a janela de opções dos dois painéis laterais — cores, bordas, estilo/tipografia, cor de fundo e linha divisória liga/desliga —, o painel abre no tema claro por padrão, o campo de seleção de dispositivo recolhe/expande ao clique com visual personalizável, e o `README.md` documenta como usar e criar o model com o efeito de cada opção.
- **Qual mudança de comportamento/estado deve acontecer?** O default visual do painel de opções passa de escuro para claro; consumidores ganham controle programático do visual do painel via model; e o seletor de dispositivo passa a ser recolhível.

---

## 7. Público / Usuário Envolvido

- **Persona primária**: Desenvolvedor / Designer de Design System que usa o Storybook em execução (desktop/web) e quer que a janela de opções reflita a identidade visual do produto.
- **Persona secundária**: Desenvolvedor consumidor do pacote `storybook_ds` que integra o Storybook e configura o tema do painel programaticamente lendo o `README.md`.
- **Contexto de uso**: Aplicações Flutter (Web e Desktop principalmente) em desenvolvimento ou em showroom publicado de Design System.

---

## 8. Escopo Inicial (resultado da convergência)

Direções escolhidas na árvore de rumos que entram na primeira versão:

- [ ] Painel de opções (dois painéis laterais) abre no **tema claro por padrão**; escuro disponível via escolha explícita (preset/model).
- [ ] Novo model público dedicado `StorybookToolPanelTheme` (conjunto completo plano) cobrindo: cor de fundo, cores de texto/ícones, borda (cor/largura/raio), estilo/tipografia dos textos, título do AppBar e **linha divisória liga/desliga** (com cor/espessura).
- [ ] Aplicação do model aos **dois painéis laterais** (esquerdo de atributos e direito de ferramentas do DevicePreview), com precedência definida em relação ao `toolbarTheme` e ao `StorybookTheme` existentes.
- [ ] Campo de seleção do DevicePreview **recolhível ao clique** (mostra/oculta as opções) com visual personalizável pelo model.
- [ ] Atualização do `README.md` com seção de uso do model, exemplo mínimo e tabela "propriedade → efeito" de todas as opções.

> Ponto de partida para o PRD/INTENT/TaskCard — não é definitivo.

---

## 9. Fora do Escopo (podado / adiado)

Direções **explicitamente** fora desta primeira versão (com motivo):

- Tema claro seguindo automaticamente o brilho do app (`A2`) — _adiado; amplia comportamento e exige decisão sobre precedência de dark mode._
- Toggle de `defaultMode` no model (`A3`) — _adiado para v2; claro fixo atende a dor atual._
- Model granular por subseção / submodels (`B3`, `C3`) — _adiado; o conjunto plano (B2) é suficiente e mais simples de documentar._
- Persistir o estado aberto/fechado do seletor entre sessões (`D3`) — _adiado para v2; recolher/expandir já entrega o valor imediato._
- Documento de tema em arquivo separado (`E2`) — _descartado; o README é o ponto de entrada canônico._

---

## 10. Ancoramento no Projeto (guarda de escopo)

> O que foi consultado no projeto para manter o brainstorm dentro do escopo e reaproveitar o existente.

- **O que o projeto É** (`README.md`, `docs/adr/INDEX.md`): `storybook_ds` é um pacote Flutter para construir um storybook de Design System com painel de atributos à esquerda, preview ao vivo no centro com `DevicePreview` (`device_frame`), ferramentas do DevicePreview à direita e snippet de código gerado.
- **PRDs / specs existentes consultados** (`/docs/specs/**/*.md` + `/docs/prds/**/*.md`):
  - `paineis-redimensionaveis-device-preview/v1` — **adjacente**: atua nos mesmos painéis laterais, mas trata de redimensionamento/`StorybookPanelsConfig`, não de tema/customização visual. Não conflita.
  - `/docs/prds/` — nenhum PRD encontrado.
- **Capacidades reutilizáveis** (apenas para viabilidade):
  - **Tema**: `StorybookTheme` (`ThemeExtension`) e `StorybookThemePresets` (`light`, `dark`, `cupertino`, `material3`) já existem em `lib/src/theme/storybook_theme.dart`, com bordas, tipografia do título, cores de ícone, `collapsiblePanelWidth`; `StorybookToolbarColors` (`lib/src/theme/storybook_toolbar_colors.dart`) define cores de toolbar clara/escura.
  - **Escopo de tema**: `StorybookThemeScope` (`lib/src/theme/storybook_theme_scope.dart`) provê o tema aos descendentes; `ToolPanel` (`tool_panel.dart:77`) já lê `StorybookThemeScope.of(context)` e aplica `toolbarTheme.asThemeData()`.
  - **Persistência** (caso necessário): `DevicePreviewStorage` (`lib/src/device_preview/storage/`, `shared_preferences`) — reutilizável se for preciso persistir estado.
  - **Padrão de model público**: `StorybookPanelsConfig` (`lib/src/models/`) e getters opcionais em `Storybook<T>` (`panelsConfig`, `storybookTheme`) já estabelecem o padrão para adicionar `toolPanelTheme`.
  - **Autenticação / autorização**: não se aplica (pacote de UI/ferramenta de desenvolvimento).
- **Conflitos / sobreposições detectados**: sobreposição parcial com o `StorybookTheme` existente (bordas/tipografia já modeladas) — resolvida ao optar por um **model dedicado** (C2) que referencia/reaproveita valores, em vez de duplicar tudo no tema geral. Também requer definir a **precedência** entre `StorybookToolPanelTheme`, `toolbarTheme` (ThemeData) e `StorybookTheme`.

---

## 11. Premissas e Decisões já tomadas

**Premissas** — suposições assumidas para que a ideia faça sentido:

- [HIPÓTESE] "O campo onde ocorre a seleção do Device preview" refere-se ao seletor de dispositivo exibido na janela de ferramentas do DevicePreview — inferido do contexto da feature anterior de painéis.
- [HIPÓTESE] A "linha de divisão" liga/desliga refere-se às separações visuais internas da janela de opções (entre seções) e/ou entre painel e preview; o escopo técnico definirá o alvo exato.
- [HIPÓTESE] O novo model dedicado (`StorybookToolPanelTheme`) será exportado em `lib/storybook_ds.dart` e exposto como getter opcional em `Storybook<T>`, seguindo o padrão de `StorybookPanelsConfig` (ADR-0004 mantém `lib/ds/` interno).
- [HIPÓTESE] A mudança do default de escuro para claro é uma alteração de comportamento visual (não breaking de API), com presets escuros preservados para quem quiser mantê-los.

**Decisões já tomadas (fora de negociação)** — restrições travadas pelo usuário que limitam os rumos viáveis:

- O tema padrão da janela de opções deve vir claro.
- Deve haver, no `README.md`, como usar e como criar um model capaz de customizar o tema da janela de opções (cores, bordas, estilo e textos), incluindo todas as opções e documentando os seus efeitos.
- Deve existir o poder de edição do campo onde ocorre a seleção do Device preview: quando clicado, ele oculta ou mostra as opções.
- Deve ser possível personalizar, pelo model de tema, a cor de fundo do painel e se haverá linha de divisão ou não.

---

## 12. Riscos e Pontos de Atenção

- **Risco de produto / aceitação**: consumidores acostumados ao visual escuro podem estranhar a mudança de default → mitigação: presets escuros preservados e opção explícita de escolher escuro no model.
- **Risco de escopo**: o "conjunto completo" de propriedades (B2) pode crescer indefinidamente → mitigação: congelar a lista de propriedades no SCOPE e tratar novas propriedades como evolução.
- **Risco técnico ou operacional**: conflito de precedência entre `StorybookToolPanelTheme`, `toolbarTheme` (ThemeData) e `StorybookTheme` pode gerar visual imprevisível → mitigação: definir e documentar a ordem de precedência explicitamente.
- **Risco de privacidade / segurança / compliance**: não aplicável (apenas tema visual local, sem dados sensíveis).

---

## 13. Dúvidas em Aberto

Perguntas objetivas a responder antes da próxima etapa:

1. [DÚVIDA] Qual widget exato é "o campo onde ocorre a seleção do Device preview" (o seletor de dispositivo no topo da janela de ferramentas, ou outro controle)?
2. [DÚVIDA] A "linha de divisão" liga/desliga refere-se às separações internas entre seções da janela de opções, à divisória entre painel e preview, ou a ambas?
3. [DÚVIDA] A mudança do default de escuro para claro vale igualmente para os dois painéis laterais e para todos os consumidores, ou deve haver opt-in/opt-out explícito?

---

## 14. Síntese do Brainstorm

> Fecho da Tree of Thought: o que sobreviveu, o que caiu, o que ficou para depois.

- **Absorvido no escopo inicial (seção 8)**: A1 (tema claro fixo por padrão), B2 (conjunto completo plano de propriedades, incluindo fundo e linha divisória), C2 (model dedicado `StorybookToolPanelTheme` aplicado aos dois painéis), D2 (campo seletor recolhível ao clique + visual personalizável), E1 (seção no `README.md` com tabela de efeitos).
- **Descartado com justificativa**: B1 (mínimo literal — não cobre "todas as opções"), C1 (estender `StorybookTheme` — mistura responsabilidades), C3 (compor no `StorybookTheme` — acopla demais), D1 (só visual — não resolve recolher/expandir), E2 (doc à parte — README é o ponto de entrada).
- **Adiado para v2/v3**: A2 (seguir brilho do app), A3 (toggle `defaultMode`), B3 (model granular por subseção), D3 (lembrar estado do seletor entre sessões).
- **Provocações que mudaram o rumo**: o pedido "aplicar aos dois painéis" (em vez de só o direito) e a explicitação da "linha de divisão liga/desliga" como parte do model dedicado (e não do tema geral) definiram a superfície pública antes da especificação técnica.

---

## 15. Recomendação de Framework

> Preenchida automaticamente pela skill com base na complexidade que emergiu do brainstorm (ver `SKILL.md` → "Recomendação de Framework"). **Sugestão informada, não bloqueante.**

### 15.1 Complexidade Observada

| Dimensão | Valor detectado | Confirmação |
|---|---|---|
| Amplitude — # rumos/US que sobreviveram | 3 (model de tema + default claro; seletor recolhível; documentação) | inferido |
| Personas | `dev+1` (usuário do Storybook em execução + dev consumidor do pacote) | confirmado |
| Novidade | `incremento` (novo model público e customização visual reusando `StorybookTheme`/`StorybookThemeScope` e o padrão de `StorybookPanelsConfig`) | confirmado |
| Decisão arquitetural transversal nova? | `não` (segue o padrão de models públicos existente e as ADRs 0003/0004) | inferido |

### 15.2 Framework Recomendado

**Escolhido**: `miniSpec`

**Justificativa** (2-3 frases citando 2 dimensões decisivas):

Amplitude = 3 rumos coesos (model de tema + default claro; seletor recolhível; documentação) + Novidade = incremento nos módulos de tema/painel existentes, sem decisão arquitetural transversal nova → **miniSpec**. O fluxo `INTENT → SCOPE → TASKS` especifica bem o contrato do novo model público, a mudança de default e o comportamento do seletor sem o overhead de um PRD completo.

### 15.3 Alternativas Consideradas

**Por que NÃO `TaskCard`** (vizinho mais próximo):
O escopo atravessa vários pontos acoplados — novo model público (`StorybookToolPanelTheme`) aplicado aos dois painéis, mudança de comportamento visual (default claro), interação no seletor de dispositivo e atualização do `README.md`. Numa única TaskCard haveria risco de misturar o contrato público com detalhes de comportamento visual, perdendo rastreabilidade por etapa.

**Por que NÃO `SDD`** (vizinho mais distante):
Não é greenfield, não envolve múltiplas personas de negócio nem introduz decisão arquitetural transversal nova (segue o padrão de models públicos já estabelecido). Rodar SDD adicionaria cerimônia desnecessária.

### 15.4 Próximo Passo

```bash
/agent-spec-minispec-generate-intent "docs/specs/features/tema-painel-device-preview/v1/pre-refinement.md"
# Não há decisão arquitetural transversal nova prevista; nenhuma ADR avulsa necessária antes.
```

### 15.5 Quando Reconsiderar a Recomendação

- **Upgrade para SDD** se durante o `INTENT`/`SCOPE` emergirem: necessidade de suportar dark mode automático seguindo o app com precedência complexa, criação de um sistema de tema global para o painel fora do padrão atual, ou breaking changes amplas na API pública do `storybook_ds`.
- **Downgrade para TaskCard** se: o model dedicado e o seletor recolhível saírem do escopo da v1, restando apenas trocar o default para claro e ajustar o `README.md`.

---

## 16. Checklist Final

- [x] Ideia resumida em uma frase clara
- [x] **Esqueleto (seção 3)** com 5 ramos, validado com o usuário na Fase 1
- [x] **Árvore de rumos (seção 4)**: cada ramo com direções candidatas + exemplo concreto + viabilidade + direção escolhida/podada
- [x] Rumos fora do escopo do projeto marcados / registrados na seção 9
- [x] Problema, público, escopo inicial e fora de escopo delimitados
- [x] **Ancoramento (seção 10)** preenchido com ADRs e capacidades concretas
- [x] Toda inferência marcada `[HIPÓTESE]`; dúvidas listadas como perguntas objetivas
- [x] **Síntese (seção 14)** registra absorvido / descartado / adiado
- [x] **Complexidade (15.1)** preenchida
- [x] **Framework recomendado (15.2)** justificado com 2 dimensões decisivas
- [x] **Alternativas (15.3)** explicam por que NÃO o vizinho mais próximo
- [x] **Comando exato (15.4)** escrito
- [x] **Gatilhos (15.5)** de reclassificação listados
- [x] Pronto para alimentar PRD / INTENT / TaskCard
