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

- **Nome da Ideia / Feature**: Painéis Redimensionáveis no Device Preview (`paineis-redimensionaveis-device-preview`)
- **Fonte da ideia**: texto livre
- **Autor**: Usuário + Product Discovery Partner
- **Data**: 2026-12-05
- **Versão**: v1
- **Status**: Pronto para próxima etapa
- **Relacionados**: ADR-0003 (`docs/adr/0003-estado-interno-com-provider-e-escopo-de-tema-isolado.md`), ADR-0004 (`docs/adr/0004-mini-design-system-interno-e-preview-via-device-frame.md`)

---

## 2. Ideia Resumida (uma frase)

Permitir que o usuário redimensione responsivamente ambos os painéis laterais de configuração em torno do Device Preview usando o componente `lib/ds/resizable`, com persistência em cache, reset rápido e configuração programática opcional via API pública documentada no `README.md`.

---

## 3. Esqueleto do Tema (Fase 1 — ramos da árvore)

> Os 3-5 rumos de alto nível que enquadram a feature do ponto de vista de produto. Cada ramo é uma dimensão a explorar, não um requisito fechado. Marque o status definido com o usuário na Fase 1.

| # | Ramo | Status (Fase 1) |
|---|------|-----------------|
| A | Escopo e limites do redimensionamento — quais painéis podem ser ajustados, proporções iniciais e limites mínimos/máximos | explorar |
| B | Convivência com colapsar e expandir — como as larguras se comportam ao recolher e reabrir cada painel lateral | explorar |
| C | Memória e restauração de layout — se o tamanho ajustado é lembrado entre sessões e se há reset rápido | explorar |
| D | Comportamento ao redimensionar a janela — como os painéis reagem em telas mais estreitas ou ao mudar o tamanho do viewport | explorar |
| E | Controle para quem consome o pacote — expor opções de proporção/limites via model, flag de tela completa e documentação no `README.md` | explorar |

---

## 4. Árvore de Rumos (Fase 2 — Tree of Thought)

> Para cada ramo aprovado: as direções candidatas exploradas (com exemplo concreto e viabilidade), a direção escolhida e as podadas/adiadas. Esta é a memória do brainstorm — mostra o caminho percorrido, não só o destino.

### Ramos A & D — Limites de redimensionamento e responsividade

**Direções candidatas:**

- **1A — Sem mínimo rígido (arrasta até a borda) + layout mobile atual `< 700px`**: o usuário pode arrastar as divisórias até o limite da tela; abaixo de 700px continua o comportamento compacto atual (barra inferior).
  - _Exemplo:_ o usuário arrasta o painel esquerdo até quase zerar ou ocupar 90% da tela; se a janela cair abaixo de 700px, os painéis viram o menu inferior atual.
  - _Viabilidade:_ reusa `TrResizable` com `minExtent: 0` e o breakpoint de 700px já existente no `DevicePreview`.
- **1B — Mínimo funcional de segurança nos 3 blocos + layout mobile atual `< 700px`**: cada painel lateral e o preview central têm um mínimo discreto para evitar controles cortados ou o preview sumir sem querer; para ocultar totalmente, usa-se o botão de colapsar; as opções internas se ajustam responsivamente ao tamanho do painel.
  - _Exemplo:_ o usuário deixa o painel de atributos estreito (ex.: ~180–200px) ou bem largo aproveitando o que a tela permitir, mas nunca esmaga o preview por acidente ao arrastar.
  - _Viabilidade:_ reusa `minExtents` já suportado pelo `TrResizable` e o breakpoint atual de 700px.
- **1C — Mínimo funcional + recolher automaticamente ao arrastar (snap-to-collapse)**: igual ao 1B, mas continuar arrastando abaixo do mínimo recolhe o painel automaticamente (como no VS Code).
  - _Exemplo:_ arrastar a borda do painel esquerdo abaixo de ~140px recolhe o painel para a barra lateral compacta.
  - _Viabilidade:_ exige lógica nova de transição entre arraste e estado colapsado acima do `TrResizable`.

**Direção escolhida**: **1B** — entrega liberdade quase total de redimensionamento mantendo usabilidade segura dos controles e preservando o layout mobile existente em telas `< 700px`.
**Podadas / adiadas**: **1A** (descartada por risco de overflow nos controles e de sumir com o preview sem querer); **1C** (adiada para v2 por adicionar complexidade de interação não essencial agora).

### Ramos B & C — Colapsar/expandir, cache e reset

**Direções candidatas:**

- **2A — Cache apenas em memória da sessão + restaura largura ao reabrir (sem gesto de reset)**: recolher um painel libera espaço para o preview; ao reabrir, volta na última largura ajustada; ao recarregar o app, volta ao padrão.
  - _Exemplo:_ usuário ajusta atributos para 480px, recolhe para inspecionar o device, reabre e volta em 480px; ao reiniciar o app, volta ao padrão.
  - _Viabilidade:_ simples, usa apenas estado em memória sem mexer em persistência.
- **2B — Cache persistente (sobrevive a F5/restart) + duplo clique na divisória para resetar**: grava as proporções no mecanismo de storage do `DevicePreview` para manter a preferência entre sessões/recarregamentos e oferece duplo clique no divisor para restaurar o padrão, mantendo convivência responsiva ao colapsar/expandir.
  - _Exemplo:_ dev ajusta o painel no navegador, dá F5 ou hot restart e o layout continua exatamente como deixou; ao recolher um painel, o espaço livre se redistribui responsivamente; duplo clique na divisória volta às proporções iniciais.
  - _Viabilidade:_ reusa `DevicePreviewStorage` já existente no projeto (`lib/src/device_preview/storage/`).
- **2C — Cache apenas em memória da sessão + duplo clique na divisória para resetar**: não persiste entre restarts, mas oferece duplo clique no divisor para voltar ao padrão.
  - _Exemplo:_ bagunçou as larguras durante o teste e dá duplo clique na divisória para voltar às proporções iniciais.
  - _Viabilidade:_ baixo esforço, sem impacto em storage de preferências.

**Direção escolhida**: **2B** — preserva o conforto de uso durante o desenvolvimento (especialmente em Flutter Web com recarregamentos frequentes) e oferece um atalho natural de reset.
**Podadas / adiadas**: **2A** e **2C** (descartadas porque perder o ajuste a cada F5/restart reduz o valor da personalização do layout).

### Ramo E — Controle para quem consome o pacote (`bool` tela completa vs. model de dimensões)

**Direções candidatas:**

- **5A — `bool` `true` = layout fluido padrão em tela inteira; `false` = aplica proporções e limites do model**: com `true` (default), o layout ocupa toda a tela de forma fluida usando as proporções base atuais e arraste livre; com `false`, respeita as proporções iniciais e limites configurados programaticamente no model, tudo documentado no `README.md`.
  - _Exemplo:_ sem configurar nada, o consumidor recebe o storybook responsivo em tela cheia; se quiser personalizar em um portal de Design System, passa `false` e um model definindo proporções e limites.
  - _Viabilidade:_ segue o mesmo padrão de propriedades opcionais já expostas em `Storybook<T>` (como `storybookTheme`) + seção dedicada no `README.md`.
- **5B — `bool` `true` = Storybook ocupa viewport inteira; `false` = Storybook inteiro usa largura/altura fixas do model**: controla o container externo do Storybook inteiro (para embutir em uma página de docs).
  - _Exemplo:_ embutir o Storybook em um bloco fixo de 1000×600px passando `false` e dimensões no model.
  - _Viabilidade:_ amplia o escopo para o container externo do `Storybook`, além do redimensionamento dos painéis.
- **5C — `bool` `true` = arraste livre sem trava máxima; `false` = aplica min/max do model, mantendo proporção inicial sempre configurável**: o model sempre define proporções iniciais e o `bool` apenas liga/desliga o limite máximo.
  - _Exemplo:_ dev define proporção inicial 25%/50%/25% no model e escolhe se libera ou trava o máximo com o `bool`.
  - _Viabilidade:_ direto de usar, mas adiciona duas superfícies de comportamento simultâneas.

**Direção escolhida**: **5A** — mantém o padrão zero-config fluido (`true` por default) e concentra no model as dimensões/proporções customizadas quando `false`, com documentação clara no `README.md`.
**Podadas / adiadas**: **5B** (descartada por sair do foco dos painéis laterais para o container externo do Storybook); **5C** (descartada para manter o contrato do `bool` mais simples e previsível).

---

## 5. Problema

- **Qual é a dor real hoje?** Os dois painéis laterais de configuração em torno do Device Preview (atributos à esquerda e ferramentas do Device Preview à direita) têm larguras fixas (`400px` à esquerda e padrão fixo à direita). O usuário não consegue redimensioná-los conforme a necessidade do componente ou do tamanho da tela.
- **Como o problema aparece no dia a dia?** Ao inspecionar componentes com muitos atributos longos (strings, objetos aninhados, seletores), o painel lateral fica apertado ou obriga rolagem excessiva; por outro lado, ao inspecionar telas largas no Device Preview (tablet/desktop), os painéis laterais fixos roubam espaço precioso do preview central.
- **Quem sente o impacto?** Desenvolvedores e designers de Design System que usam o `storybook_ds` para validar componentes, e times consumidores do pacote que desejam controlar como o showroom se apresenta.
- **Por que resolver agora?** O projeto já possui o componente `TrResizable` pronto no mini Design System interno (`lib/ds/resizable/`), faltando conectá-lo à experiência principal do Device Preview.

---

## 6. Objetivo Principal

- **Qual é o resultado esperado ao final?** O usuário pode redimensionar ambos os painéis laterais de configuração em torno do Device Preview de forma fluida e responsiva usando `lib/ds/resizable`, com convivência harmoniosa ao colapsar/expandir, persistência em cache das proporções, reset por duplo clique e opção de configuração programática para quem consome o pacote.
- **Qual mudança de comportamento/estado deve acontecer?** O layout de telas largas deixa de ter larguras laterais rígidas e passa a se adaptar dinamicamente tanto ao arraste do usuário quanto ao redimensionamento da janela, lembrando a preferência do usuário entre sessões e permitindo que consumidores do pacote escolham entre o modo tela completa fluido (padrão) ou dimensões configuradas via model.

---

## 7. Público / Usuário Envolvido

- **Persona primária**: Desenvolvedor / Designer de Design System que utiliza o Storybook em execução (desktop/web) para explorar atributos, temas e dispositivos de um componente.
- **Persona secundária**: Desenvolvedor consumidor do pacote `storybook_ds` que integra o Storybook em seu projeto Flutter e pode querer configurar proporções/limites programaticamente consultando o `README.md`.
- **Contexto de uso**: Aplicações Flutter (principalmente Web e Desktop com janelas redimensionáveis) em ambiente de desenvolvimento ou showroom publicado de Design System.

---

## 8. Escopo Inicial (resultado da convergência)

Direções escolhidas na árvore de rumos que entram na primeira versão:

- [ ] Redimensionamento interativo de ambos os painéis laterais (configurações/atributos à esquerda e configurações do Device Preview à direita) ao redor do preview central, utilizando o componente interno `lib/ds/resizable` (`TrResizable`).
- [ ] Proporções iniciais baseadas nos tamanhos atuais dos painéis, com mínimos funcionais de segurança nos 3 blocos para evitar quebra dos controles ou sumiço acidental do preview, e máximo livre conforme o que a tela permitir.
- [ ] Responsividade ao redimensionar a janela e ajuste dos conteúdos internos ao tamanho atual de cada painel, mantendo o layout compacto atual (`DevicePreviewSmallLayout`) em telas estreitas (`< 700px`).
- [ ] Convivência responsiva com colapsar e expandir cada painel lateral (ao recolher, o espaço é redistribuído; ao reabrir, retoma a proporção salva).
- [ ] Persistência em cache das proporções ajustadas pelo usuário (sobrevivendo a recarregamentos/restarts) e gesto de duplo clique na divisória para restaurar as proporções padrão.
- [ ] Novo model público na API do pacote para configurar programaticamente proporções e limites, acompanhado de um `bool` que define o uso fluido em tela completa (padrão `true`; quando `false`, aplica as dimensões/limites do model).
- [ ] Atualização do `README.md` documentando como usar e configurar esse model e o `bool` de tela completa.

> Ponto de partida para o PRD/INTENT/TaskCard — não é definitivo.

---

## 9. Fora do Escopo (podado / adiado)

Direções **explicitamente** fora desta primeira versão (com motivo):

- Redimensionamento sem mínimo rígido (arrastar até 0px) — _descartado por risco de overflow nos controles internos e desaparecimento acidental do preview_.
- Colapso automático por arraste (snap-to-collapse estilo VS Code) — _adiado para v2 por adicionar complexidade de interação não essencial nesta entrega_.
- Modo container externo com largura/altura fixas para o Storybook inteiro (`5B`) — _descartado por extrapolar o foco de redimensionamento dos painéis internos do Device Preview_.
- Redimensionamento vertical da área do snippet de código abaixo do preview — _fora do escopo pedido (foco nos 2 painéis laterais do Device Preview)_.

---

## 10. Ancoramento no Projeto (guarda de escopo)

> O que foi consultado no projeto para manter o brainstorm dentro do escopo e reaproveitar o existente.

- **O que o projeto É** (`README.md`, `docs/adr/INDEX.md`): `storybook_ds` é um pacote Flutter para construir um storybook de Design System com painel de atributos à esquerda, preview ao vivo no centro com `DevicePreview` (`device_frame`), ferramentas do Device Preview à direita e snippet de código gerado.
- **PRDs / specs existentes consultados** (`/docs/specs/**/*.md` + `/docs/prds/**/*.md`):
  - Nenhum PRD ou spec existente encontrado em `/docs/specs/` ou `/docs/prds/`.
  - `docs/adr/0003-estado-interno-com-provider-e-escopo-de-tema-isolado.md` — define `Provider` para estado interno e `StorybookThemeScope`.
  - `docs/adr/0004-mini-design-system-interno-e-preview-via-device-frame.md` — define o mini Design System interno em `lib/ds/` (não exportado publicamente) e o preview baseado em `device_frame`.
- **Capacidades reutilizáveis** (apenas para viabilidade):
  - **Persistência**: `DevicePreviewStorage` (`lib/src/device_preview/storage/`) já persiste preferências do `DevicePreview` (inclui suporte a Web e IO).
  - **Autenticação / autorização**: não se aplica (pacote de UI/ferramenta de desenvolvimento).
  - **Outros módulos internos**: `lib/ds/resizable/` (`TrResizable`, `TrResizableController`, `TrResizableStyle`) já suporta múltiplos painéis, proporções normalizadas somando 1.0, `initialRatios`, `minExtents`/`minExtent`, arraste e acessibilidade por teclado; `lib/src/device_preview/device_preview.dart` já gerencia breakpoint `< 700px` e estado de colapso dos painéis laterais; `lib/src/widgets/storybook/storybook.dart` já expõe configurações opcionais como `storybookTheme`.
- **Conflitos / sobreposições detectados**: nenhum.

---

## 11. Premissas e Decisões já tomadas

**Premissas** — suposições assumidas para que a ideia faça sentido:

- [HIPÓTESE] Os valores exatos de largura mínima funcional de segurança (ex.: ~180–200px para painéis laterais e preview) serão calibrados na especificação técnica testando os widgets atuais sem causar overflow — inferido porque o usuário pediu mínimos funcionais sem fixar pixels exatos.
- [HIPÓTESE] O cache persistente reaproveitará o mesmo ciclo de vida do `DevicePreviewStorage` (ou seja, se o consumidor configurar `DevicePreviewStorage.none()`, o cache cai graciosamente para memória da sessão) — inferido a partir da capacidade já existente no projeto.
- [HIPÓTESE] O componente `lib/ds/resizable` permanece interno (`lib/ds/`, conforme ADR-0004), sendo exportado publicamente apenas o model de configuração de proporções/limites — inferido para manter consistência com a ADR-0004.

**Decisões já tomadas (fora de negociação)**:

- O redimensionamento dos painéis de edição deve ser redirecionado a partir do componente `lib/ds/resizable`.
- Ambos os painéis laterais de configuração (esquerdo e direito) devem ser redimensionáveis, usando como base inicial o tamanho atual.
- Deve haver mínimo funcional de segurança nos 3 blocos, mantendo o layout mobile atual abaixo de 700px.
- O layout deve permanecer responsivo ao colapsar/expandir painéis e ao redimensionar a janela, com os controles internos ajustáveis ao tamanho do painel.
- As proporções ajustadas devem ser persistidas em cache (sobrevivendo a F5/restart) e permitir reset por duplo clique na divisória.
- Deve existir um model público para editar programaticamente proporções/limites e um `bool` definindo o uso fluido em tela completa (default `true`; quando `false`, aplica as dimensões/limites do model), documentado no `README.md`.

---

## 12. Riscos e Pontos de Atenção

- **Risco de produto / aceitação**: controles internos do painel de atributos (`ContentWidget`, dropdowns, campos de texto) ou do painel direito (`ToolPanel`) podem sofrer overflow ou corte visual quando o painel for reduzido ao mínimo → mitigação: definir mínimos funcionais seguros e garantir que os filhos internos sejam responsivos ao espaço disponível.
- **Risco de escopo**: tentar redesenhar o layout mobile (`< 700px`) ou adicionar gestos avançados (como snap-to-collapse) pode inflar a entrega → mitigação: manter o `DevicePreviewSmallLayout` intacto e adiar snap-to-collapse para v2.
- **Risco técnico ou operacional**: valores salvos em cache de uma janela muito grande (ou proporções inválidas após mudança de configuração no model) podem quebrar o layout ao reabrir em uma janela menor → mitigação: normalizar e validar proporções contra os limites ativos da tela atual ao restaurar do cache.
- **Risco de privacidade / segurança / compliance**: não aplicável (apenas preferências locais de layout de UI sem dados sensíveis).

---

## 13. Dúvidas em Aberto

Perguntas objetivas a responder antes da próxima etapa:

1. [DÚVIDA] Quando o consumidor configura `bool = false` com dimensões/limites no model e também existe um valor antigo salvo no cache do usuário, a configuração do model deve ter precedência inicial ou o cache só se aplica dentro dos limites do model?
2. [DÚVIDA] Quando apenas um dos painéis laterais está colapsado, o duplo clique na divisória restante deve resetar apenas os painéis visíveis ou também restaurar o painel colapsado?

---

## 14. Síntese do Brainstorm

> Fecho da Tree of Thought: o que sobreviveu, o que caiu, o que ficou para depois.

- **Absorvido no escopo inicial (seção 8)**: 1B (redimensionamento dos 2 painéis com mínimos funcionais seguros + responsividade + mobile atual `< 700px`), 2B (convivência responsiva com colapsar/expandir + cache persistente + duplo clique para reset), 5A (model público de proporções/limites + `bool` tela completa default `true` + documentação no `README.md`).
- **Descartado com justificativa**: 1A (sem mínimo rígido — risco de quebra visual), 2A e 2C (cache apenas em memória — perda de ajuste em recarregamentos), 5B (redimensionar container externo do Storybook — fora do foco dos painéis), 5C (dupla semântica do `bool` — contrato mais complexo).
- **Adiado para v2/v3**: 1C (colapso automático por arraste / snap-to-collapse).
- **Provocações que mudaram o rumo**: a distinção entre mínimo zero vs. mínimo funcional de segurança e a definição explícita do papel do `bool` de tela completa (`5A`) alinharam o contrato público antes de entrar em especificação técnica.

---

## 15. Recomendação de Framework

> Preenchida automaticamente pela skill com base na complexidade que emergiu do brainstorm (ver `SKILL.md` → "Recomendação de Framework"). **Sugestão informada, não bloqueante.**

### 15.1 Complexidade Observada

| Dimensão | Valor detectado | Confirmação |
|---|---|---|
| Amplitude — # rumos/US que sobreviveram | 3 (redimensionamento responsivo com `TrResizable`, colapso + cache persistente + reset, API pública + `README.md`) | confirmado |
| Personas | `dev+1` (usuário do Storybook em execução + dev consumidor do pacote) | inferido |
| Novidade | `incremento` (evolução do `DevicePreview` e API do `Storybook<T>` reusando `lib/ds/resizable` e `DevicePreviewStorage`) | confirmado |
| Decisão arquitetural transversal nova? | `não` (já coberto por ADR-0003 e ADR-0004) | inferido |

### 15.2 Framework Recomendado

**Escolhido**: `miniSpec`

**Justificativa**:
Amplitude = 3 rumos integrados + Novidade = incremento em módulos existentes sem decisão arquitetural transversal nova → **miniSpec**. O fluxo `INTENT → SCOPE → TASKS` oferece o equilíbrio ideal para especificar o contrato do novo model público, o comportamento responsivo/colapso com `TrResizable` e a persistência em cache sem o overhead de um PRD completo.

### 15.3 Alternativas Consideradas

**Por que NÃO `TaskCard`**:
O escopo atravessa múltiplos pontos acoplados (layout de 3 colunas do `DevicePreview` com `TrResizable`, interação com colapsar/expandir, persistência no `DevicePreviewStorage`, nova API pública no `Storybook<T>` e atualização do `README.md`). Em uma única TaskCard haveria risco de misturar decisões de contrato público com detalhes de layout e perder rastreabilidade por etapa.

**Por que NÃO `SDD`**:
Não se trata de produto/módulo greenfield, não envolve múltiplas personas de negócio nem introduz decisão arquitetural transversal que exija nova ADR — rodar SDD adicionaria cerimônia desnecessária.

### 15.4 Próximo Passo

```bash
/agent-spec-minispec-generate-intent "docs/specs/features/paineis-redimensionaveis-device-preview/v1/pre-refinement.md"
```

### 15.5 Quando Reconsiderar a Recomendação

- **Upgrade para SDD** se durante o `INTENT`/`SCOPE` emergirem: necessidade de redesenhar completamente o layout mobile (`< 700px`), criação de um novo sistema global de persistência fora do `DevicePreviewStorage`, ou breaking changes amplas na API pública do `storybook_ds`.
- **Downgrade para TaskCard** se: o model público e o cache persistente forem removidos do escopo da v1, restando apenas encaixar o `TrResizable` no layout atual.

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
