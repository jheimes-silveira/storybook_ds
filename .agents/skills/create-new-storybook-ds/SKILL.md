---
name: create-new-storybook-ds
description: >-
  Cria uma nova story interativa para `storybook_ds` a partir da referência de
  um componente Flutter, ou refaz/melhora uma story existente para apresentar o
  componente em contextos reais de uso com opções de edição realistas e
  cenários prontos. Use quando o usuário pedir para criar um storybook para um
  widget/componente, melhorar ou refazer a apresentação de um `*_storybook.dart`
  existente, ou padronizar stories com `storybook_ds` em qualquer projeto Flutter.
---

# Create / Upgrade Storybook DS (`create-new-storybook-ds`)

Skill independente e portável para **criar** ou **refazer/melhorar** telas de
story do pacote `storybook_ds`, transformando previews isolados e pobres em
apresentações realistas, interativas e fiéis ao uso real do componente em
produção.

## Princípios obrigatórios

1. **Nunca gere story no escuro**: sempre leia o código-fonte real do componente
   alvo (inclusive quando vier de pacote externo via `.dart_tool/package_config.json`)
   antes de definir atributos, construtores ou estilos.
2. **Apresentação contextual, não flutuante**: o componente deve aparecer dentro
   de **contextos reais de interface** (card, item de lista, formulário,
   cabeçalho, barra de ações, etc.), com seletor interativo direto no preview e
   uma opção **Isolado** para inspeção focada.
3. **Opções de edição reais (`attributes`)**: exponha os parâmetros que o time
   realmente edita em produção — texto real (sem Lorem Ipsum genérico), variantes
   e construtores nomeados, slots de ícone/widget (`leading`, `trailing`, `icon`),
   presets de estilo/tema, estados (`enabled`, `isLoading`, `error`), callbacks e
   acessibilidade (`semanticsLabel`).
4. **Cenários prontos (`extraAttributesConfigCustom`)**: forneça chips de
   aplicação rápida que configuram em 1 clique combinações realistas de
   atributos + contexto de apresentação.
5. **Instância única do componente alvo no preview**: renderize exatamente **1**
   instância do componente editável por vez no preview (`find.byType(Componente)`
   = 1), evitando ambiguidade visual e preservando compatibilidade com testes de
   widget.
6. **Agnóstica ao Design System do projeto host**: respeite os tokens de tema do
   projeto atual (`Theme.of(context)` ou `ThemeExtension` própria, como `TrTheme`
   etc.), mixins de tema existentes, registro de stories e suporte a light/dark
   mode — nunca hardcode cores fixas que quebrem em tema escuro.

---

## Fluxo de execução

### Etapa 0 — Identificar a entrada e o modo

Verifique o que o usuário informou:

- **Modo Criar**: o usuário passou a referência de um componente (caminho de
  arquivo `.dart`, nome da classe/widget no projeto ou em dependência do
  `pubspec.yaml`).
- **Modo Melhorar / Refazer**: o usuário passou a referência de um arquivo ou
  classe `*_storybook.dart` já existente.
- **Sem referência**: **pare e peça ao usuário** a referência do componente ou
  do arquivo `*_storybook.dart` (caminho ou nome da classe) antes de escrever
  código. Não invente um componente fictício.

### Etapa 1 — Inspecionar o projeto host e o componente alvo

Execute esta leitura antes de projetar a story:

1. **Localize e leia o componente alvo** (e sua classe de estilo/enum/tokens, se
   houver):
   - Se for local, leia o arquivo `.dart` do widget.
   - Se for de pacote externo (ex.: biblioteca de DS no `pubspec.yaml`), resolva
     o `rootUri` em `.dart_tool/package_config.json` e leia o arquivo-fonte do
     widget e seus tipos auxiliares (enums, `*Style`, tema).
2. **Extraia o contrato real do componente**:
   - Construtor padrão e construtores nomeados / factories (mapeie para `builders`
     e `selectedConstructor`).
   - Parâmetros obrigatórios e opcionais (textos, enums, booleans, números,
     cores, callbacks, slots `Widget?`, `style`, `semanticsLabel`).
   - Como o componente consome tema/tokens (ex.: `Theme.of(context)`,
     `ColorScheme`, ou `ThemeExtension` customizada).
3. **Inspecione as convenções do projeto host**:
   - Pasta de stories (ex.: `lib/stories/`, `example/lib/stories/`, etc.).
   - Mixins ou helpers de tema usados nas stories existentes (ex.: mixin de
     `MultipleThemeSettings`, `StorybookTheme`, etc.).
   - Arquivo de registro/navegação de stories (ex.: `story_registry.dart`,
     `main.dart`, menu lateral), se existir.
   - Testes existentes para a story (no Modo Melhorar, **leia os testes antes**
     para não quebrar nomes de atributos obrigatórios, snippets esperados ou
     assertions de `findsOneWidget`).

### Etapa 2 — Projetar a tela, atributos e cenários

Consulte as referências internas conforme necessário:
- API completa de `storybook_ds` (factories de `AttributeModel`, reatividade,
  snippets, chips customizados): [references/storybook-ds-api.md](./references/storybook-ds-api.md)
- Catálogo de contextos de apresentação e cenários prontos por arquétipo de
  componente: [references/archetypes-and-scenarios.md](./references/archetypes-and-scenarios.md)
- Implementação completa de referência (agnóstica de DS):
  [examples/reference-story.dart](./examples/reference-story.dart)

Defina explicitamente antes de codificar:

1. **Mapa de construtores (`builders`)**:
   - Liste `const _buildersAll = <String>['', ...namedConstructors];`
   - Restrinja parâmetros exclusivos do construtor padrão (como `variant` quando
     os construtores nomeados já fixam a variante) a `const _defaultOnly = <String>[''];`.
2. **Atributos editáveis (`attributes`)**:
   - Use `AttributeModel.string(...)` com `description` orientativa e valor
     inicial realista (evite `factoryAttributeModelString` de Lorem Ipsum, exceto
     quando o foco for testar truncamento de textos longos).
   - Para slots `Widget?` (ex.: `leading`, `trailing`, `prefix`, `suffix`,
     `icon`), crie um `enum` dedicado com `none` + opções reais de produção
     (ex.: `statusDot`, `check`, `warning`, `close`, `arrow`, etc.).
   - Para objetos de estilo (`*Style?`), ofereça um `enum` de presets realistas
     (`inherited` + variações semânticas/densidade/formato derivadas do tema do
     contexto) ou `AttributeModel.objectInObject` quando houver `merge` simples.
   - Inclua `semanticsLabel` (`canBeNull: true`) quando o componente expuser
     acessibilidade.
   - No **Modo Melhorar**, mantenha os nomes dos atributos já cobertos por
     testes existentes.
3. **Contextos de apresentação (3 contextos reais + `standalone`)**:
   - Crie um `enum <Componente>PresentationContext` com `label` (curto para
     chip) e `caption` (1 frase explicando o papel do componente naquele contexto).
   - Sempre inclua **3 situações reais** onde o componente vive no produto +
     **`standalone` (`Isolado`)**.
   - Gerencie o contexto ativo com `ValueNotifier<PresentationContext>` (com
     `dispose()` obrigatório).
   - Renderize o seletor de contexto **diretamente no topo do preview**
     (`buildComponentWidget`) para alternância imediata mesmo com painel lateral
     recolhido.
4. **Cenários prontos (`extraAttributesConfigCustom`)**:
   - Crie de **4 a 6 presets** em `const _quickPresets = [...]` cobrindo casos
     reais do produto (ex.: sucesso/ativo, alerta/pendente, erro/destrutivo,
     tag/filtro, destaque/PRO, estado vazio/carregando/desabilitado).
   - Ao clicar em um preset:
     1. Ajuste `selectedConstructor` (ex.: `''` ou o construtor adequado).
     2. Atualize os `AttributeModel` correspondentes (`selectedValue`).
     3. Atualize `_presentationContext.value` para o contexto mais coerente.
     4. Chame `onUpdateAttributes(attributes)` **e** `setState(() {})` para
        sincronizar tanto o preview quanto o painel lateral.
   - Para chips dentro de `extraAttributesConfigCustom`, use um widget enxuto
     estilizado via `StorybookThemeScope.of(context)` (evita acoplamento com
     `ChoiceChip`/`ActionChip` ou conflitos de tema do painel).

### Etapa 3 — Implementar (ou refazer) a story

1. Escreva o arquivo `*_storybook.dart` seguindo o padrão de
   [examples/reference-story.dart](./examples/reference-story.dart), adaptado aos
   tokens e mixins do projeto host.
2. Garanta resiliência visual em qualquer viewport do `DevicePreview` (desktop e
   mobile estreito):
   - **Sempre envolva o conteúdo do preview dentro de um `Scaffold`** (ex.:
     `Scaffold(backgroundColor: ds.colors.background, body: ...)`), garantindo
     um ancestral `Material` e `DefaultTextStyle` dentro do device e evitando
     as linhas amarelas de sublinhado em `Text` ou erros de `No Material widget found`.
   - Envolva o `body` do `Scaffold` em `Center` + `SingleChildScrollView` +
     `ConstrainedBox(maxWidth: 440)` (ajuste `maxWidth` conforme o tipo de
     componente, ex.: `520` para tabelas/cards largos).
   - Proteja textos em `Row` com `Expanded` / `Flexible` e
     `TextOverflow.ellipsis` para nunca gerar `RenderFlex overflow` com rótulos
     longos ou telas pequenas.
   - Garanta comportamento seguro com strings vazias (`''`) e atributos `null`.
3. Se o projeto tiver um registro central de stories (ex.:
   `showroom_story_registry.dart`) e estiver no **Modo Criar**, registre a nova
   story no grupo apropriado.

### Etapa 4 — Criar ou atualizar testes de widget

Crie ou atualize o teste da story cobrindo no mínimo:
1. Presença dos atributos esperados e atualização de knobs principais (rótulo,
   variante/construtor, slots opcionais, estilo, acessibilidade).
2. Alternância entre construtores nomeados (quando existirem) e verificação do
   snippet gerado via `state.updatePreviewCode(...)`.
3. Alternância entre os contextos de apresentação no preview, garantindo
   exatamente **1** instância do componente alvo (`findsOneWidget`).
4. Cenário de borda (ex.: texto vazio / atributo anulável `null`) com **zero**
   exceções e **zero** erros de layout/overflow.

### Etapa 5 — Validar (obrigatório antes de concluir)

Execute no diretório do app/pacote Flutter onde a story foi criada ou editada:

1. Análise estática nos arquivos tocados:
   ```bash
   flutter analyze <caminho_da_story> <caminho_do_teste>
   ```
2. Execução dos testes de widget da story:
   ```bash
   flutter test <caminho_do_teste>
   ```
3. Só finalize quando `flutter analyze` retornar **0 issues** e **100% dos
   testes** passarem sem `FlutterError` nem overflow.

---

## Checklist final de qualidade

- [ ] A story reflete a API real do componente (sem parâmetros inventados).
- [ ] Há seletor de **contextos reais de uso** + modo **Isolado** direto no preview.
- [ ] Há **cenários prontos** em `extraAttributesConfigCustom` com aplicação em 1 clique.
- [ ] `ValueNotifier` criado na story é liberado em `dispose()`.
- [ ] Cores/tipografia/bordas derivam do tema ativo (funciona em light e dark).
- [ ] O preview dentro do device está envolvido em um `Scaffold` (sem linhas amarelas em `Text` nem erro de `Material` ausente).
- [ ] Preview não estoura layout em telas estreitas nem com texto vazio/longo.
- [ ] Apenas **1** instância do componente alvo é renderizada no preview por vez.
- [ ] `flutter analyze` limpo e `flutter test` 100% verde.
