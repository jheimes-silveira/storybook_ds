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

- **Nome da Ideia / Feature**: Showroom de exemplo com `trama_ui` no `storybook_ds` (`exemplo-trama-ui-storybook`)
- **Fonte da ideia**: texto livre
- **Autor**: Usuário + Product Discovery Partner
- **Data**: 2026-12-07
- **Versão**: v1
- **Status**: Pronto para próxima etapa
- **Relacionados**: `docs/specs/features/tema-painel-device-preview/v1/intent.md`, `docs/specs/features/paineis-redimensionaveis-device-preview/v1/intent.md`, `docs/specs/features/otimizacao-performance-storybook/v1/intent.md`, `https://pub.dev/packages/trama_ui`

---

## 2. Ideia Resumida (uma frase)

Transformar o app demonstrativo em `example/` em um showroom navegável usando a biblioteca `trama_ui`, com menu lateral retrátil/ocultável (`TrSidebar`), seletor de 3 temas distintos (cada um em modo claro e escuro) sincronizado com toda a interface e 5 componentes variados da `trama_ui` testáveis no `storybook_ds`.

---

## 3. Esqueleto do Tema (Fase 1 — ramos da árvore)

> Os 3-5 rumos de alto nível que enquadram a feature do ponto de vista de produto. Cada ramo é uma dimensão a explorar, não um requisito fechado.

| # | Ramo | Status (Fase 1) |
|---|------|-----------------|
| A | Navegação e estrutura da sidebar — Como o usuário entra no app, recolhe/esconde o menu e alterna componentes. | explorar |
| B | Personalidade e alcance dos 3 temas (claro/escuro) — Quais estilos oferecer e se o tema afeta também o painel do storybook. | explorar |
| C | Curadoria e profundidade dos 5 componentes `trama_ui` — Que variedade de componentes escolher e o nível de controle no storybook. | explorar |
| D | Destino do exemplo atual e papel do showcase — Manter ou substituir o `CustomCard` e enriquecer a primeira impressão da demo. | explorar |

---

## 4. Árvore de Rumos (Fase 2 — Tree of Thought)

> Para cada ramo aprovado: as direções candidatas exploradas (com exemplo concreto e viabilidade), a direção escolhida e as podadas/adiadas. Esta é a memória do brainstorm — mostra o caminho percorrido, não só o destino.

### Ramo A — Navegação e estrutura da sidebar

**Direções candidatas:**

- **A1 — Entrada direta no 1º componente + sidebar recolhível fixa**: o app já abre exibindo o primeiro componente da `trama_ui` no storybook, e o botão na sidebar alterna entre menu expandido e recolhido lateralmente.
  - _Exemplo:_ ao abrir o app, `TrButton` já aparece pronto para testar; clicar no botão de recolher encolhe a `TrSidebar` para uma barra lateral menor.
  - _Viabilidade:_ reusa diretamente `TrSidebar` e a base `Storybook<T>` do `storybook_ds`, mas pode comprimir o layout em telas estreitas/mobile.
- **A2 — Tela de boas-vindas (Home) + sidebar com ocultação total**: o app abre numa tela inicial de apresentação da integração `trama_ui` + `storybook_ds` com atalhos para os 5 componentes, e o botão esconde totalmente a sidebar deixando um botão flutuante para reabrir.
  - _Exemplo:_ quem acessa a demo vê primeiro uma vitrine com cards clicáveis dos 5 componentes e resumo dos temas antes de entrar em uma story.
  - _Viabilidade:_ requer uma tela extra além das 5 stories e adiciona um clique antes de o usuário chegar ao primeiro teste de componente.
- **A3 — Entrada direta no 1º componente + sidebar ocultável responsiva**: em telas largas, o app abre direto no 1º componente com a `TrSidebar` lateral e botão para esconder totalmente a sidebar (exibindo um botão discreto para reabrir e liberando o máximo de espaço para o storybook); em telas estreitas/mobile, a sidebar abre como gaveta deslizante (drawer).
  - _Exemplo:_ no desktop/web, `TrButton` abre de imediato ao lado da `TrSidebar`; clicar em "Esconder menu" oculta completamente a barra lateral e deixa um botão discreto para reabrir; em tela estreita, o menu abre sob demanda sem esmagar o `DevicePreview`.
  - _Viabilidade:_ reusa `TrSidebar`, recursos responsivos da `trama_ui` (`TrScaffold`/drawer) e acompanha o comportamento compacto já existente no `storybook_ds` (`< 700px`).

**Direção escolhida**: **A3 (com ocultação total + botão discreto para reabrir)** — garante acesso imediato ao primeiro componente, maximiza a área útil do storybook ao esconder a sidebar e evita quebra visual em telas estreitas/mobile.
**Podadas / adiadas**: **A1** (podada — não protege telas estreitas e oferece menos área útil do que ocultar totalmente), **A2** (podada — tela inicial de boas-vindas adiciona fricção desnecessária antes do teste de componentes).

---

### Ramo B — Personalidade e alcance dos 3 temas (claro/escuro)

**Direções candidatas:**

- **B1 — 3 temas aplicados à sidebar e ao componente em preview (painel do storybook independente)**: trocar o tema ou o modo claro/escuro na sidebar altera o app e o componente da `trama_ui` em teste, mantendo o painel de atributos e dispositivo do `storybook_ds` no visual padrão.
  - _Exemplo:_ escolher "Oceano · Escuro" muda a sidebar e o preview do componente, enquanto o painel lateral de atributos do storybook continua no tema padrão do pacote.
  - _Viabilidade:_ reusa `TrTheme.light()` / `TrTheme.dark()` e o fluxo de tema já presente em `example/lib/main.dart`, porém gera contraste visual e possível duplicidade com o seletor interno do storybook.
- **B2 — 3 temas sincronizados em toda a interface (sidebar + preview + painel do storybook)**: o botão de temas na sidebar permite escolher entre 3 temas distintos (cada um com modo claro e escuro) e aplica a mudança de forma unificada à sidebar, ao componente em teste e à janela de opções do `storybook_ds`.
  - _Exemplo:_ ao escolher "Botânico · Claro", a `TrSidebar`, o painel de atributos/dispositivo do `storybook_ds` e o componente `trama_ui` no preview adotam juntos a mesma identidade clara; ao alternar para "Escuro", toda a tela acompanha em harmonia.
  - _Viabilidade:_ reusa `TrTheme` da `trama_ui` + a capacidade recém-construída em `tema-painel-device-preview/v1` (`StorybookTheme`), atuando como vitrine real dessa feature do próprio `storybook_ds`.
- **B3 — 3 temas prontos + editor livre de cor-semente no menu**: além dos 3 temas (claro/escuro), incluir um seletor livre de cor para gerar temas customizados na hora.
  - _Exemplo:_ além dos 3 presets fixos, o usuário abre um color picker na sidebar para inventar uma 4ª paleta em tempo real.
  - _Viabilidade:_ `[fora do escopo do projeto]` para um exemplo inicial — adiciona complexidade de editor de tema que não faz parte do pedido.

**Direção escolhida**: **B2** — entrega coesão visual completa, elimina competição entre seletores de tema e ainda demonstra na prática a customização do painel do `storybook_ds` (`tema-painel-device-preview/v1`).
**Podadas / adiadas**: **B1** (podada — deixa o painel do storybook visualmente desconectado do tema escolhido na sidebar), **B3** (podada / `[fora do escopo do projeto]` para v1 — complexidade desnecessária frente aos 3 temas pedidos).

---

### Ramo C — Curadoria e profundidade dos 5 componentes `trama_ui`

**Direções candidatas:**

- **C1 — 5 componentes de categorias distintas com controles ricos (knobs completos)**: selecionar 5 componentes representativos de diferentes frentes da `trama_ui` (sugestão inicial: `TrButton`, `TrTextField`, `TrCard`, `TrAlert` e `TrBadge`/`TrTabs`), expondo variantes, construtores/factories nomeados e estados reais (`isLoading`, `enabled`, erro, ícones) no painel do `storybook_ds`.
  - _Exemplo:_ na story de `TrButton`, o usuário alterna variantes (`primary`, `secondary`, `destructive`, `outline`, `ghost`), liga `isLoading` e observa os 3 temas claro/escuro reagindo; na de `TrTextField`, testa factories brasileiras como `.cpf()`, `.phone()` e `.password()`.
  - _Viabilidade:_ reusa 100% componentes exportados em `trama_ui ^0.1.0` e todos os tipos de `AttributeModel` já suportados pelo `storybook_ds`.
- **C2 — 5 componentes de vitrine rápida (knobs mínimos)**: escolher 5 componentes simples (`TrButton`, `TrBadge`, `TrAvatar`, `TrAlert`, `TrProgress`) com apenas 2–3 atributos básicos cada, focado só em validar visualmente a troca de temas.
  - _Exemplo:_ cada story oferece apenas texto, variante e ligado/desligado, sem explorar construtores nomeados nem estados interativos.
  - _Viabilidade:_ entrega mais rápida, porém subaproveita os recursos de teste do `storybook_ds` e os diferenciais da `trama_ui`.
- **C3 — 5 componentes complexos de dados e overlays**: priorizar widgets mais densos (`TrDataTable`, `TrCalendar`, `TrDialog`, `TrToast`, `TrSelect`) para testar casos limite do storybook.
  - _Exemplo:_ stories com tabelas populadas, calendários com intervalos de data e disparo de modais/toasts dentro do `DevicePreview`.
  - _Viabilidade:_ exige volume alto de dados mockados e traz maior risco de atrito em overlays dentro do preview; melhor para futura expansão do catálogo.

**Direção escolhida**: **C1** — oferece o melhor equilíbrio entre variedade visual (ideal para testar os 3 temas claro/escuro), demonstração autêntica da `trama_ui` e exercitação real dos controles do `storybook_ds`.
**Podadas / adiadas**: **C2** (podada — superficial demais para testar o valor real do storybook), **C3** (adiada para v2 — ótima expansão futura após a base com 5 componentes estar validada).

---

### Ramo D — Destino do exemplo atual e papel do showcase

**Direções candidatas:**

- **D1 — Manter o `CustomCard` junto em um grupo secundário "Referência" na sidebar**: a `TrSidebar` destaca o grupo **Trama UI** (os 5 componentes, abrindo direto no 1º deles) e mantém um segundo grupo recolhível **Referência** com o `CustomCard` existente.
  - _Exemplo:_ quem abre o app testa imediatamente os 5 componentes da `trama_ui`, enquanto quem chega pelo `README.md` procurando o exemplo de objeto aninhado (`@StorybookModel`) continua encontrando o `CustomCard` no menu lateral.
  - _Viabilidade:_ reusa integralmente `CustomCardStorybook` já existente em `example/lib/`, demonstra o recurso de grupos recolhíveis da `TrSidebar` e evita quebrar a documentação do `README.md`.
- **D2 — Substituir totalmente o `CustomCard` pelos 5 componentes da `trama_ui`**: o `example/` passa a ser 100% focado em `trama_ui`, removendo a story antiga para manter o código do exemplo mais enxuto.
  - _Exemplo:_ a sidebar mostra apenas os 5 componentes da `trama_ui` e os controles de tema/ocultação.
  - _Viabilidade:_ simplifica a pasta `example/`, mas cria débito imediato de documentação no `README.md` (que referencia `custom_card_storybook.dart` e `storybook_ds_builder`).
- **D3 — Portal completo de showroom (busca na sidebar + deep-link por URL + persistência do tema)**: além dos 5 componentes, incluir busca na sidebar, rotas por URL (`#/tr-button`) e persistência do tema escolhido entre recarregamentos.
  - _Exemplo:_ o usuário recarrega o navegador e volta exatamente no mesmo componente e tema escuro selecionados antes.
  - _Viabilidade:_ interessante caso o `example/` evolua para portal público completo, mas extrapola a estrutura inicial desejada (adiar para v2).

**Direção escolhida**: **D1** — preserva o exemplo de referência citado no `README.md` sem custo extra e ainda evidencia o agrupamento nativo da `TrSidebar`.
**Podadas / adiadas**: **D2** (podada — quebraria referências ativas da documentação do pacote sem ganho proporcional), **D3** (adiada para v2 — pode ser adicionada depois caso o showroom cresça para mais componentes).

---

## 5. Problema

- **Qual é a dor real hoje?** O app demonstrativo em `example/` exibe apenas uma única story isolada (`CustomCard`), sem estrutura de navegação entre múltiplos componentes, sem demonstração de integração com um Design System real (`trama_ui`) e sem uma forma centralizada e visualmente coesa de testar múltiplos temas (claro e escuro) na interface inteira.
- **Como o problema aparece no dia a dia?** Ao testar ou demonstrar o `storybook_ds` com uma biblioteca real de componentes (`trama_ui`), não existe um menu lateral para alternar entre componentes, esconder a navegação para inspecionar o preview com folga, nem testar rapidamente como diferentes identidades de tema (claro/escuro) se comportam nos componentes e no painel do storybook.
- **Quem sente o impacto?** O desenvolvedor/mantenedor do `storybook_ds` e da `trama_ui` (que precisa validar a integração das duas libs em um cenário realista) e qualquer pessoa que avalie o `example/` como modelo de showroom de Design System.
- **Por que resolver agora?** A `trama_ui` (`^0.1.0`) acabou de ser publicada no pub.dev e o `storybook_ds` já conta com painéis redimensionáveis e customização de tema da janela de opções (`tema-painel-device-preview/v1`), tornando este o momento ideal para validar e demonstrar ambas as bibliotecas trabalhando juntas no `example/`.

---

## 6. Objetivo Principal

- **Qual é o resultado esperado ao final?** O app em `example/` inicia pronto para uso com menu lateral construído com a sidebar da `trama_ui`, oferecendo ocultação/reabertura do menu, alternância entre 3 temas distintos (cada um com versão clara e escura sincronizada em toda a interface) e navegação entre 5 componentes variados da `trama_ui` (mais o `CustomCard` preservado no grupo "Referência"), todos interativos dentro do `storybook_ds`.
- **Qual mudança de comportamento/estado deve acontecer?** O `example/` deixa de ser uma demonstração de componente único com temas locais de uma story e passa a ser um showroom multi-componente navegável, tematizável de ponta a ponta e integrado à `trama_ui`.

---

## 7. Público / Usuário Envolvido

- **Persona primária**: Desenvolvedor Flutter (mantenedor e consumidor de `storybook_ds` / `trama_ui`) que testa componentes, variantes, responsividade e temas claro/escuro em tempo real.
- **Persona secundária**: `[HIPÓTESE]` Designer ou avaliador técnico que abre o app de exemplo (localmente ou em demo web) para inspecionar visualmente os componentes da `trama_ui` e o comportamento do `storybook_ds`.
- **Contexto de uso**: Execução local ou web/desktop/mobile do app `example/` durante desenvolvimento, validação visual e demonstrações do Design System.

---

## 8. Escopo Inicial (resultado da convergência)

Direções escolhidas na árvore de rumos que entram na primeira versão:

- [ ] Inclusão da dependência `trama_ui` (`^0.1.0`) no projeto `example/` com configuração de localização/tema necessária da biblioteca.
- [ ] Estrutura inicial com menu lateral usando o componente de sidebar da `trama_ui` (`TrSidebar`), abrindo diretamente no 1º componente da `trama_ui` (Ramo A3).
- [ ] Botão no menu para esconder totalmente a sidebar e botão discreto para reabri-la/expandi-la, garantindo espaço máximo ao storybook em telas largas, além de adaptação responsiva como drawer em telas estreitas/mobile (Ramo A3).
- [ ] Botão/seletor de temas na sidebar oferecendo 3 tipos diferentes de temas, cada um com modo claro e modo escuro (6 variações ao todo), aplicados de forma sincronizada à sidebar, ao componente em preview e ao painel do `storybook_ds` (Ramo B2).
- [ ] 5 componentes variados da `trama_ui` listados no grupo principal da sidebar e integrados como stories ricas no `storybook_ds`, cobrindo diferentes categorias e estados/variantes — sugestão inicial: `TrButton`, `TrTextField`, `TrCard`, `TrAlert` e `TrBadge` (ou `TrTabs`) (Ramo C1).
- [ ] Preservação da story existente `CustomCard` em um grupo secundário recolhível **"Referência"** na sidebar, mantendo compatibilidade com o `README.md` (Ramo D1).

> Ponto de partida para o INTENT / SCOPE — não é definitivo.

---

## 9. Fora do Escopo (podado / adiado)

Direções **explicitamente** fora desta primeira versão (com motivo):

- **Tela inicial de boas-vindas (Home) separada (A2)** — _podada para evitar cliques extras antes de chegar ao primeiro componente no storybook._
- **Modo intermediário de sidebar recolhida apenas com ícones (A1)** — _podada em favor de esconder totalmente a sidebar com botão discreto de reabertura, maximizando a área útil do storybook._
- **Painel do storybook desvinculado do tema escolhido na sidebar (B1)** — _podada para evitar inconsistência visual e competição de seletores de tema._
- **Editor livre de cor-semente para criar temas customizados em tempo real (B3)** — _`[fora do escopo do projeto]` para v1; extrapola o pedido dos 3 temas prontos._
- **Catálogo de componentes densos de dados/overlays como `TrDataTable`, `TrCalendar`, `TrDialog`, `TrToast`, `TrSelect` (C3)** — _adiado para v2 por exigir massa de dados mockados e cuidados extras de overlay dentro do `DevicePreview`._
- **Remoção do `CustomCard` existente (D2)** — _podada para não quebrar as referências do `README.md` sobre `@StorybookModel` e `storybook_ds_builder`._
- **Busca de componentes na sidebar, deep-link por URL e persistência do tema entre sessões (D3)** — _adiado para v2 caso o `example/` evolua para um portal completo com dezenas de componentes._
- **Alterações na biblioteca pública `storybook_ds` (`lib/`)** — _o escopo desta feature é restrito ao app demonstrativo em `example/` (eventuais ajustes no pacote raiz só entram se descoberto bug bloqueante)._

---

## 10. Ancoramento no Projeto (guarda de escopo)

> O que foi consultado no projeto para manter o brainstorm dentro do escopo e reaproveitar o existente.

- **O que o projeto É** (`README.md`, `pubspec.yaml`, `docs/adr/INDEX.md`): pacote Flutter `storybook_ds` (`1.4.0`) para construir storybooks de Design Systems com painel de atributos, preview em `DevicePreview` (`device_frame`), geração de snippet de código e gerador reflection-free `@StorybookModel` (`storybook_ds_builder`). O `example/` serve como implementação de referência do pacote.
- **PRDs / specs existentes consultados** (`docs/specs/**/*.md` + `docs/prds/**/*.md` — inexistente):
  - `tema-painel-device-preview/v1` — **adjacente e sinérgica**: introduz customização visual do painel de opções do `storybook_ds` (`StorybookTheme`), diretamente aproveitada na decisão B2 para sincronizar os 3 temas (claro/escuro) com o chrome do storybook.
  - `paineis-redimensionaveis-device-preview/v1` — **adjacente**: permite redimensionar e recolher painéis laterais do storybook em telas `>= 700px`; reforça o valor de esconder totalmente a sidebar externa (A3) para dar espaço ao preview.
  - `otimizacao-performance-storybook/v1` — **adjacente**: melhorias de fluidez e redução de rebuilds no shell do storybook; sem conflito.
- **Capacidades reutilizáveis** (apenas para viabilidade):
  - **Persistência**: não necessária na v1 (preferência de tema em sessão; `DevicePreviewStorage` já cuida internamente do preview).
  - **Autenticação / autorização**: não aplicável (app demonstrativo local/web).
  - **Outros módulos internos e externos**:
    - `trama_ui ^0.1.0` (pub.dev, Dart SDK `^3.11.4` — ambiente local confirmado em Dart `3.11.4`): oferece `TrSidebar` (grupos, itens, header, footer, `onExpandedChanged`), `TrTheme` (`ThemeExtension` com `.light()`/`.dark()`), `TrScaffold`, `TrLocalizations` (`pt_BR`/`en`) e 50+ componentes (`TrButton`, `TrTextField`, `TrCard`, `TrAlert`, `TrBadge`, `TrTabs`, etc.).
    - `example/lib/custom_card_storybook.dart`, `example/lib/custom_card.dart`, `example/lib/sample_themes.dart` e `example/lib/storybook_example_attributes.dart`: reutilizáveis para manter o grupo "Referência" e acelerar a criação de atributos de cor/presets.
- **Conflitos / sobreposições detectados**: atenção à sobreposição entre o seletor de temas interno do `storybook_ds` (`MultipleThemeSettings` em `CustomCardStorybook`) e o novo seletor global de 3 temas na `TrSidebar` — resolvida na direção B2 unificando o controle de tema na sidebar.

---

## 11. Premissas e Decisões já tomadas

**Premissas** — suposições assumidas para que a ideia faça sentido:

- `[HIPÓTESE]` O `example/` pode atualizar sua restrição de Dart SDK (hoje `>=3.3.1 <4.0.0`, compatível com `3.11.4` instalado) para resolver `trama_ui ^0.1.0` (que exige `sdk: ^3.11.4`) sem conflito com `build_runner: 2.4.13` ou `storybook_ds`.
- `[HIPÓTESE]` A `trama_ui` permite construir 3 variações distintas de `TrTheme` (cada uma com modo claro e escuro) que mudam perceptivelmente cores, superfícies e acentos na sidebar e nos 5 componentes.
- `[HIPÓTESE]` O painel do `storybook_ds` (`StorybookTheme`) consegue refletir a paleta clara e escura de cada um dos 3 temas selecionados na sidebar sem exigir mudanças no pacote raiz `lib/`.

**Decisões já tomadas (fora de negociação)** — restrições travadas pelo usuário que limitam os rumos viáveis:

- Incluir a biblioteca `https://pub.dev/packages/trama_ui` em `D:\bkp_regazzo\projetos\storybook_ds\example`.
- Criar estrutura na tela inicial com menu lateral usando o componente de sidebar da biblioteca `trama_ui`.
- Ter no menu um botão para expandir ou esconder totalmente a sidebar (com botão discreto para reabrir) e adaptação responsiva para telas estreitas.
- Ter no menu um botão para escolher entre 3 tipos diferentes de temas, cada tema com modo escuro e claro, sincronizados em toda a interface (sidebar, preview e painel do storybook).
- Colocar como opções no menu 5 componentes variados da biblioteca `trama_ui` para teste no storybook (com controles ricos), mantendo o `CustomCard` existente em um grupo secundário "Referência".

---

## 12. Riscos e Pontos de Atenção

- **Risco de produto / aceitação**: sobreposição visual entre a `TrSidebar` externa e os painéis laterais internos do `storybook_ds` (3 colunas + sidebar podem apertar a tela em notebooks menores) → **mitigação**: ocultar totalmente a sidebar com 1 clique deixando botão discreto de reabertura (A3) e ativar drawer automático em telas estreitas.
- **Risco de escopo**: tentar mapear todos os parâmetros de componentes muito grandes ou adicionar mais componentes da `trama_ui` além dos 5 definidos → **mitigação**: travar o catálogo da v1 exatamente nos 5 componentes escolhidos (+ `CustomCard` já pronto) e nos 3 temas claro/escuro.
- **Risco técnico ou operacional**: `trama_ui ^0.1.0` exige Dart `^3.11.4` e declara diversas dependências transitivas (como `flutter_lints: ^6.0.0`, `intl: ^0.20.2`, `pluto_grid`, `webview_flutter`, etc.), o que pode gerar conflito de resolução no `pubspec.yaml` do `example/` (que fixa `build_runner: 2.4.13` e `flutter_lints: ^4.0.0`) ou aumentar o tempo de build em certas plataformas → **mitigação**: validar `flutter pub get` e execução nas plataformas alvo logo no início do `SCOPE` / primeira task.
- **Risco de privacidade / segurança / compliance**: baixo/nulo — app demonstrativo sem dados sensíveis, autenticação ou integrações externas de backend.

---

## 13. Dúvidas em Aberto

Perguntas objetivas a responder antes da próxima etapa (ou no início do INTENT/SCOPE):

1. `[DÚVIDA]` Entre `TrBadge` e `TrTabs`, qual fecha a lista dos 5 componentes junto com `TrButton`, `TrTextField`, `TrCard` e `TrAlert` (ou o usuário prefere substituir algum deles por outro widget específico da `trama_ui`)?
2. `[DÚVIDA]` Quais identidades visuais/nomes finais o usuário prefere para os 3 temas (ex.: *Trama Padrão*, *Oceano* e *Terracota/Botânico*) — ou fica a critério da especificação propor 3 paletas bem contrastantes?
3. `[DÚVIDA]` Na interação de escolha de tema na sidebar, o usuário prefere um único botão/seletor que abre as 3 opções de tema + alternador Claro/Escuro dentro do menu, ou dois controles separados na sidebar (seletor de tema + botão toggle Claro/Escuro)?

---

## 14. Síntese do Brainstorm

> Fecho da Tree of Thought: o que sobreviveu, o que caiu, o que ficou para depois.

- **Absorvido no escopo inicial (seção 8)**: A3 com ocultação total da `TrSidebar` + botão discreto de reabertura + drawer responsivo; B2 com 3 temas (claro/escuro) sincronizados em toda a interface (incluindo painel do `storybook_ds`); C1 com 5 componentes variados da `trama_ui` e knobs ricos; D1 mantendo `CustomCard` no grupo secundário "Referência".
- **Descartado com justificativa**: A1 (menos espaço útil e sem cuidado responsivo), A2 (fricção de tela Home antes do primeiro componente), B1 (desarmonia visual com o painel do storybook), B3 (editor livre de cores extrapola o pedido), C2 (knobs rasos subaproveitam o storybook), D2 (quebraria referências do `README.md`).
- **Adiado para v2/v3**: C3 (stories para componentes complexos como `TrDataTable`, `TrCalendar`, `TrDialog`, `TrToast`, `TrSelect`) e D3 (busca na sidebar, deep-link por URL e persistência de tema entre recarregamentos).
- **Provocações que mudaram o rumo**: a provocação sobre recolher para ícones vs. esconder totalmente definiu o comportamento exato do botão da sidebar (ocultação total com botão discreto de reabertura), maximizando a área útil ao lado dos painéis do `storybook_ds`; o ancoramento na feature `tema-painel-device-preview/v1` destravou a sincronização completa dos 3 temas com o painel do storybook (B2).

---

## 15. Recomendação de Framework

> **Sugestão informada, não bloqueante.**

### 15.1 Complexidade Observada

| Dimensão | Valor detectado | Confirmação |
|---|---|---|
| Amplitude — # rumos/US que sobreviveram | `2-3` (navegação lateral responsiva + grupo Referência; 3 temas claro/escuro sincronizados; 5 stories ricas da `trama_ui`) | inferido |
| Personas | `dev+1` (desenvolvedor Flutter + avaliador/designer explorando a demo) | inferido |
| Novidade | `incremento` (evolução do app demonstrativo existente em `example/`) | confirmado |
| Decisão arquitetural transversal nova? | `não` (confinado a `example/`, sem alterar a API pública nem as ADRs de `storybook_ds`) | inferido |

### 15.2 Framework Recomendado

**Escolhido**: `miniSpec`

**Justificativa**:

`Amplitude = 2-3` rumos integrados + `Novidade = incremento` (com `dev+1` personas e sem decisão arquitetural transversal nova) → **`miniSpec`**. O fluxo Intent → Scope → Task Plan oferece estrutura suficiente para decompor a integração da `trama_ui`, o sistema de 3 temas claro/escuro sincronizado com `StorybookTheme` e as 5 stories de componentes com validação incremental, sem o peso documental desnecessário de um SDD completo.

### 15.3 Alternativas Consideradas

**Por que NÃO `TaskCard`** (vizinho mais leve):

Uma `TaskCard` única ficaria subdimensionada para o escopo convergido, que atravessa múltiplas preocupações acopladas: adicionar uma dependência externa com várias transitivas (`trama_ui`), estruturar navegação responsiva com `TrSidebar`, criar 3 temas claro/escuro sincronizados com o chrome do storybook e escrever 5 stories ricas com testes. Dividir em tasks via `miniSpec` reduz risco e melhora a revisão por gate.

**Por que NÃO `SDD`** (vizinho mais distante):

O `SDD` seria excessivo porque não há produto greenfield, múltiplas personas de negócio nem decisão arquitetural transversal que demande nova ADR — toda a entrega vive no app demonstrativo `example/` e reutiliza padrões já consolidados no repositório.

### 15.4 Próximo Passo

```bash
/agent-spec-minispec-generate-intent docs/specs/features/exemplo-trama-ui-storybook/v1/pre-refinement.md
```

### 15.5 Quando Reconsiderar a Recomendação

- **Upgrade para `SDD`** se durante o refinamento emergirem: (1) necessidade de alterar a API pública do pacote `storybook_ds` (`lib/`) para suportar a integração com `TrSidebar` ou sincronização de temas; (2) decisão de transformar o `example/` em um portal web completo com roteamento por URL, busca e catálogo extenso (>15 componentes); (3) surgimento de decisão arquitetural transversal que exija nova ADR.
- **Downgrade para `TaskCard`** se o escopo for reduzido para apenas instalar `trama_ui` e montar um protótipo mínimo com 1 tema e stories triviais sem sincronização com `StorybookTheme`.

---

## 16. Checklist Final

- [x] Ideia resumida em uma frase clara
- [x] **Esqueleto (seção 3)** com 3-5 ramos, validado com o usuário na Fase 1
- [x] **Árvore de rumos (seção 4)**: cada ramo com direções candidatas + exemplo concreto + viabilidade + direção escolhida/podada
- [x] Rumos fora do escopo do projeto marcados como `[fora do escopo do projeto]`
- [x] Problema, público, escopo inicial e fora de escopo delimitados
- [x] **Ancoramento (seção 10)** preenchido com PRDs/capacidades concretos
- [x] Toda inferência marcada `[HIPÓTESE]`; dúvidas listadas como perguntas objetivas
- [x] **Síntese (seção 14)** registra absorvido / descartado / adiado
- [x] **Complexidade (15.1)** preenchida
- [x] **Framework recomendado (15.2)** justificado com 2 dimensões decisivas
- [x] **Alternativas (15.3)** explicam por que NÃO o vizinho mais próximo
- [x] **Comando exato (15.4)** escrito
- [x] **Gatilhos (15.5)** de reclassificação listados
- [x] Pronto para alimentar PRD / INTENT / TaskCard
