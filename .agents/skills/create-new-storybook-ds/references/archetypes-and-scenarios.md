# Arquétipos de Componentes, Contextos Reais e Cenários Prontos

Use este catálogo como guia ao projetar `PresentationContext` (3 cenários reais
+ `Isolado`), atributos editáveis e `_quickPresets` para qualquer tipo de
componente Flutter. Adapte sempre textos, ícones e tokens ao domínio do projeto
host.

---

## 1. Badge / Tag / Chip / Status Pill

**Atributos típicos**: `label`, `variant`, `leading` (ponto de status, check,
alerta, raio, cadeado, etiqueta), `trailing` (fechar, seta, verificado, info),
`stylePreset` (herdado, sucesso, atenção, destaque, compacto, cantos sutis),
`semanticsLabel`.

**Contextos de apresentação**:
1. **Card de assinatura / pedido**: cabeçalho de card com título, subtítulo,
   metadados de cobrança e o badge alinhado à direita.
2. **Item de lista**: linha com ícone/avatar, título do registro, timestamp e
   badge de status inline.
3. **Perfil / plano**: cabeçalho de usuário ou workspace com selo/tag ao lado do
   nome.
4. **Isolado**: superfície limpa centralizada para inspeção do componente.

**Cenários prontos**:
- *Assinatura ativa* (`Ativo` + ponto de status + estilo sucesso)
- *Pagamento pendente* (`Pendente` + alerta + estilo warning)
- *Conta suspensa* (`Suspenso` + cadeado + destrutivo)
- *Tag de filtro* (`Flutter` + etiqueta + `close` + cantos sutis)
- *Plano PRO* (`PRO` + raio + primário)
- *Verificado* (`Verificado` + `verified` + outline)

---

## 2. Button / Action / CTA / FAB

**Atributos típicos**: `label`, `variant`, `size`, `leadingIcon` / `trailingIcon`,
`isLoading`, `enabled`, `fullWidth` (ou `expanded`), `semanticsLabel`.

**Contextos de apresentação**:
1. **Rodapé de formulário**: campos resumidos acima e o botão como CTA principal
   no rodapé (evidencia largura, alinhamento e loading).
2. **Rodapé de diálogo / confirmação**: card de confirmação de ação (ex.: excluir
   item ou publicar) com botão secundário de referência e o botão editável em
   destaque.
3. **Barra de cabeçalho / toolbar**: título da tela à esquerda e botão de ação
   compacto à direita.
4. **Isolado**: visualização centralizada.

**Cenários prontos**:
- *Salvar alterações* (primário, habilitado)
- *Enviando...* (`isLoading: true`)
- *Excluir conta* (destrutivo + ícone de lixeira)
- *Ação bloqueada* (`enabled: false`)
- *Ação secundária / cancelar* (outline/secondary)

---

## 3. Input / TextField / Dropdown / Form Control

**Atributos típicos**: `label`, `hint`, `helperText`, `error`, `prefixIcon` /
`suffixIcon`, `clearable`, `enabled`, `readOnly`, `obscureText`, construtores
especializados (`cpf`, `email`, `phone`, `password`, `search`).

**Contextos de apresentação**:
1. **Formulário de cadastro**: card de formulário com título de seção, o campo
   editável e um botão de envio ilustrativo abaixo.
2. **Barra de busca / filtro**: cabeçalho de listagem onde o campo atua como
   pesquisa ou filtro rápido.
3. **Edição de perfil / configurações**: bloco de configurações com descrição do
   campo acima/abaixo.
4. **Isolado**: campo centralizado com `ConstrainedBox(maxWidth: 420)`.

**Cenários prontos**:
- *Preenchimento padrão* (rótulo + dica claros)
- *Erro de validação* (`error` preenchido explicando como corrigir)
- *Campo de senha* (construtor/modo senha com visibilidade)
- *Campo desabilitado / somente leitura* (`enabled: false`)
- *Busca com limpeza rápida* (`clearable: true` + ícone de lupa)

---

## 4. Alert / Banner / Inline Feedback / Toast

**Atributos típicos**: `title`, `subtitle` / `description`, `variant` (`info`,
`success`, `warning`, `destructive`), `icon` / `showIcon`, `actionLabel` /
`onAction`, `dismissible` / `onClose`.

**Contextos de apresentação**:
1. **Topo de formulário (validação)**: alerta exibido acima de campos indicando
   erro ou confirmação de envio.
2. **Topo de painel / dashboard**: aviso de sistema (ex.: manutenção, plano
   expirando, atualização disponível) acima de resumo de métricas.
3. **Dentro de card / seção**: feedback contextual embutido em um fluxo de
   checkout ou configurações.
4. **Isolado**: banner centralizado com largura controlada (`maxWidth: 440`).

**Cenários prontos**:
- *Sucesso ao salvar* (`success`, título + subtítulo curto)
- *Aviso de vencimento* (`warning`, com ação/CTA se suportado)
- *Erro crítico* (`destructive`, falha de pagamento ou permissão)
- *Aviso compacto* (somente `title`, `subtitle: null`)

---

## 5. Card / Surface / Container / Tile

**Atributos típicos**: `title`, `subtitle`, `elevation`, `borderEnabled` /
`outlined`, `onTap`, `padding` / `density`, `leading` / `trailing` / `footer`,
`enabled` / `selected`.

**Contextos de apresentação**:
1. **Grade / resumo de painel**: o card editável posicionado em um bloco de
   dashboard com cabeçalho de seção acima.
2. **Lista clicável de itens**: card com `onTap` em contexto de navegação ou
   seleção de opções.
3. **Card de destaque / detalhe**: superfície com conteúdo rico (métricas,
   descrição e rodapé).
4. **Isolado**: visualização focada sobre o canvas do tema.

**Cenários prontos**:
- *Resumo interativo* (`title` + `subtitle` + `onTap` ativo)
- *Superfície estática* (`onTap: null`, elevação baixa)
- *Conteúdo livre (`.raw`)* (quando houver factory raw/custom)
- *Elevado / destaque* (`elevation` maior)

---

## 6. Avatar / ListItem / EmptyState / Progress / Outros

Siga sempre a mesma regra de 3 passos:
1. Pergunte: **"Em que 3 telas reais de um app esse componente aparece?"** →
   vire os 3 contextos reais do `enum PresentationContext` + `standalone`.
2. Pergunte: **"Quais 4 a 6 combinações um designer ou dev testa primeiro ao
   revisar esse componente?"** → vire os `_quickPresets` em
   `extraAttributesConfigCustom`.
3. Pergunte: **"Quais props reais diferenciam esses casos?"** → exponha em
   `attributes` sem inventar props que o componente não tem.
