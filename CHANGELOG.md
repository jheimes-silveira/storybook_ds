## Unreleased

---

## [1.5.1] - 2026-12-18

Patch de **dependências e requisitos de SDK** alinhados ao `material_ui` já usado desde `1.5.0`. **Sem mudança de API pública** do `storybook_ds`.

### Changed

- **`trama_json_view`** atualizado para `^0.1.1`.
- **`pubspec.yaml`**: `environment` passa a exigir **Dart `>=3.13.0`** e **Flutter `>=3.47.0`** (equivalente ao que `material_ui` já impunha na prática).

### Fixed

- **`ThemeSettings`**: parâmetros do construtor sem `final` redundante (arquivo analisável de novo com Dart 3.14+ / format).
- Pipeline de **deploy do showroom** (GitHub Actions): Flutter **3.50.3** e `pub get` na raiz + `example/` (correção no repositório; não altera o tarball além das entradas acima).

---

## [1.5.0] - 2026-12-18

Versão focada em **UX dos painéis laterais, teclado virtual no preview, tokens de layout e compatibilidade com Flutter 3.47+** via `material_ui`. **Nenhuma breaking change documentada** — retrocompatível com `1.4.x` para APIs públicas estáveis.

### Added

- **Rails colapsados nos painéis laterais (`>= 700px`)** — faixa fixa de `64px` com botão animado `panel-toggle-left` / `panel-toggle-right`, ícones por ação (toggle, navegação ou editor), tooltips com estado e divisores entre grupos; sem nova dependência externa.
- **`StorybookVirtualKeyboard`** — teclado virtual interno mais legível (layout responsivo, contraste alto, mesma altura/`viewInsets` do `device_frame`).
- **`StorybookBreakpoints` / `StorybookSpacing`** — tokens para breakpoints e espaçamento usados no shell.
- **`StorybookStrings` (l10n básica)** — rótulos PT/EN para elementos do chrome do storybook.

### Changed

- Pickers **Device model** e **Locale** passam a exibir `leading` com `Icons.arrow_back_rounded` e tooltip `Back`.
- `ToolsPanelModel` aceita `railActionsBuilder` e `railListenable` opcionais (uso interno); painéis sem builder continuam com rail mínimo (apenas expandir).
- **Imports de UI** migrados para `package:material_ui/material_ui.dart` (recomendação Flutter 3.47+); dependência `material_ui` adicionada ao pacote.
- **`trama_json_view`** com constraint semver (`^0.1.0`).

### Fixed

- Showroom de exemplo: `TrSidebarItem` com `id` estável; testes e temas alinhados a `material_ui`/`trama_ui`.

---

## [1.4.2] - 2026-12-10

Versão de **conformidade 100% com pub.dev (160/160 pontos)** e higiene de empacotamento. **Nenhuma breaking change** — 100% compatível com `1.4.1`.

### Fixed

- **Licença OSI-approved (`LICENSE`)** — adicionado texto oficial da licença MIT (recupera +10 pontos no pub.dev em *Follow Dart file conventions*).
- **Análise estática zerada (`flutter analyze` com 0 issues)** — adicionadas diretivas `// ignore: deprecated_member_use` nos imports de `package:flutter/material.dart`, `package:flutter/cupertino.dart` e delegates de localização para eliminar os 58 infos do Flutter 3.47+ mantendo compatibilidade retroativa com Flutter >= 3.19 / Dart >= 3.3.1; removidos imports/parâmetros não utilizados e lints de `const` nos testes; substituído `factoryAttributeDtoString` deprecado por `factoryAttributeModelString` em `example/lib/custom_card_storybook.dart`.
- **Empacotamento e `example/` autocontido** — adicionado `post/` ao `.pubignore` (reduzindo o tamanho do pacote publicado) e removida dependência quebrada `path: ../builder` de `example/pubspec.yaml` com alinhamento da constraint de SDK (`>=3.3.1 <4.0.0`).

### Changed

- **Metadados do `pubspec.yaml`** — descrição aprimorada em inglês para maior alcance no pub.dev, além da adição de `repository`, `issue_tracker` e `topics` (`storybook`, `design-system`, `ui`, `preview`, `widgetbook`).

---

## [1.4.1] - 2026-12-07

Versão de **evolução do showroom de exemplo (`example/`), automação com IA e documentação**. Renova o app de exemplo com um showroom completo usando componentes da `trama_ui`, adiciona uma skill de IA portável (`create-new-storybook-ds`) para criar ou refazer stories com contextos reais de uso e cenários prontos, e atualiza os READMEs (EN e PT-BR). **Nenhuma breaking change** — 100% compatível com `1.4.0`.

### Added

- **Showroom interativo no `example/` com componentes da `trama_ui`** — novo `ShowroomShell` com navegação lateral agrupada (*Trama UI* e *Referência*), seletor de presets de tema (`ShowroomThemePreset` + `ShowroomThemePickerDialog` com *Trama Padrão*, *Oceano* e *Terracota* em modo claro e escuro) e 5 stories completas: `TrButtonStorybook`, `TrTextFieldStorybook`, `TrCardStorybook`, `TrAlertStorybook` e `TrBadgeStorybook`.
- **Apresentação contextual e cenários prontos em `TrBadgeStorybook`** — preview interativo com alternância entre contextos reais (*Card de assinatura*, *Item de lista*, *Perfil / plano* e *Isolado*), exposição de `leading`, `trailing`, `stylePreset` e `semanticsLabel`, além de chips de cenários prontos via `extraAttributesConfigCustom`.
- **Skill de IA independente `create-new-storybook-ds`** (`.agents/skills/create-new-storybook-ds/`) — skill portável e agnóstica de Design System para criar novas stories ou melhorar stories existentes a partir da referência de um componente Flutter, incluindo referência da API do `storybook_ds`, catálogo de arquétipos/cenários e exemplo agnóstico de referência.
- **Testes de widget no `example/`** — novas suítes cobrindo presets de tema (`showroom_theme_preset_test.dart`), stories de formulário (`tr_form_stories_test.dart`) e stories de exibição (`tr_display_stories_test.dart`, incluindo `CT-007` para contextos e opções reais do `TrBadgeStorybook`).

### Changed

- **Documentação (`README.md` e `README_pt_BR.md`)** — adicionados links e seção dedicada à automação de stories com IA via skill `create-new-storybook-ds`, além da atualização da versão recomendada para `^1.4.1`.
- **`CustomCardStorybook`** — integrado ao `ShowroomStorybookThemeMixin` no grupo *Referência* do showroom.

### Compatibility

| API | 1.4.0 | 1.4.1 |
|-----|-------|-------|
| `Storybook<T>` / `AttributeModel` | pública | sem mudanças |
| `StorybookPanelsConfig` / `StorybookToolPanelTheme` | pública, opcional | sem mudanças |

### Migration guide (1.4.0 → 1.4.1)

1. **Sem ação obrigatória:** atualize para `storybook_ds: ^1.4.1` e rode `flutter pub get` — nenhuma quebra de contrato.

---

## [1.4.0] - 2026-12-07

Versão focada em **otimização profunda de performance, fluidez de interface, painéis redimensionáveis e estabilidade de memória**. Reduz drasticamente rebuilds desnecessários durante edição de atributos e redimensionamento, virtualiza listas extensas, elimina vazamentos de recursos e unifica a persistência local (incluindo suporte Web sem `dart:html`). **Nenhuma breaking change** — 100% compatível com `1.3.x`.

### Added

- **Painéis laterais redimensionáveis (`StorybookPanelsConfig`)** — permite redimensionar os painéis de atributos e configurações em telas largas (`>= 700px`) com divisórias arrastáveis e acessíveis por teclado, limites mínimos/máximos configuráveis e persistência automática de proporções (`leftPanelRatio` / `rightPanelRatio`).
- **Tema dedicado dos painéis laterais (`StorybookToolPanelTheme` / `StorybookToolPanelThemeScope`)** — novo getter opcional `Storybook.toolPanelTheme` para customizar fundo, bordas, títulos e divisórias dos painéis laterais de forma independente do tema do componente sob teste.
- **`AttributeChangeBus.lastChangedAttributeName`** — propriedade aditiva que expõe o último atributo alterado para filtragem seletiva de rebuilds no painel de variantes.
- **Cobertura de testes ampliada para 361 testes** — novas suítes cobrindo cache de temas (`theme_cache_test.dart`), pickers virtualizados (`tool_panel_pickers_test.dart`), painéis redimensionáveis (`resizable_panels_test.dart`), debounce, filtro no barramento e ciclo de vida (`dispose`).

### Performance

- **Isolamento de rebuilds no `Storybook`** — `ValueListenableBuilder` movido para reconstruir apenas `buildComponentWidget` e `_StoryCodeView` ao alterar atributos, mantendo o shell `DevicePreview` e os painéis laterais estáveis.
- **Filtro seletivo no `AttributeChangeBus`** — `AttributeVariant` só reconstrói quando o próprio atributo (ou filho direto em `ObjectInObjectType`) é alterado, evitando rebuild de toda a lista de atributos.
- **Debounce de digitação em `ItemAttributeString`** — debounce de 150ms durante digitação contínua (com flush imediato em `onSubmitted` e seleção de chips, e cancelamento no `dispose()`).
- **Eliminação de cascata na troca de construtor** — seleção de construtor em `Builders` + `StoryBookComponentController` agora dispara exatamente 1 notificação efetiva (e 0 quando o mesmo construtor já está ativo).
- **Redimensionamento de painéis a 60–120fps sem flood de `Provider`** — proporções de `TrResizable` são persistidas ao término do arraste (`onResizeEnd`) via `DevicePreviewStore.updatePanelRatiosSilent` (0 chamadas a `notifyListeners()` durante o arraste).
- **Virtualização de listas extensas** — `LocalePicker` (~560 locales) e `_PlatformModelPicker` migrados para `ListView.builder` (com filtro normalizado fora do loop e seleção estável de `store.devices`), e remoção de scroll aninhado em `ContentWidget` e `DSDropdownButton` (removido `shrinkWrap: true`).
- **Correção de `context.select` em loop (`SystemSection`)** — seleção do locale extraída para fora de `locales.firstWhere(...)`.
- **Cache de `ThemeData` e índice O(1) de dispositivos** — `asThemeData()` retorna instâncias cacheadas e `DevicePreviewStore.deviceInfo` resolve via mapa indexado em O(1).
- **Redução de profundidade da árvore e `saveLayer`** — remoção de `Navigator` duplicado em `DevicePreviewLargeLayout`, popover `Navigator` montado apenas em modo compacto (`isSmall`), remoção de `addPostFrameCallback` ocioso em `DevicePreviewLargeLayout` e `LayoutBuilder` ocioso em `AttributesThemeWidget`, `MediaQuery.sizeOf`/`viewInsetsOf` no `Storybook` e substituição de `Opacity` em ícones/controles por alpha direto na cor ou desabilitação nativa.
- **Persistência local sem duplo debounce e sem `dart:html`** — removido `Future.delayed(500ms)` duplicado nos adapters de `DevicePreviewStorage` (debounce único de 500ms na store), instância de `SharedPreferences` cacheada de forma segura entre `Zone`s e implementação Web migrada para `shared_preferences` (`^2.5.0`) respeitando `preferenceKey`.

### Fixed

- **Vazamentos de memória / ciclo de vida (`dispose`):**
  - `Storybook.dispose()` agora descarta `internalController` quando criado internamente.
  - `DevicePreviewStore.dispose()` cancela `_saveDebounceTimer` pendente e protege `_initialize` pós-dispose.
  - `DevicePreview.screenshot()` descarta `ui.Image` em bloco `try/finally`.
  - Diálogo de dimensões em `custom_device.dart` extraído para `StatefulWidget` com `dispose()` do `TextEditingController`.
  - `DSDropdownButton` descarta `_controller` quando criado internamente; `DSDropdownContainer` remove `_floatingDropdown` (`OverlayEntry`) no `dispose()` com guarda `mounted`.
- **`DevicePreview.showToolbar` / `hideToolbar`** — corrigido uso de `Provider.of<DevicePreviewStore>(context, listen: false)` para funcionar em callbacks como `onPressed`.
- **`example/lib/custom_card.dart`** — adicionado `cacheHeight` em `Image.network` para decodificação eficiente.

### Compatibility

| API | 1.3.1 | 1.4.0 |
|-----|-------|-------|
| `AttributeModel` / `AttributeDto` | pública | sem mudanças |
| `AttributeChangeBus` | pública | aditiva (`lastChangedAttributeName`) |
| `StorybookTheme` | pública, opcional | sem mudanças |
| `StorybookPanelsConfig` | — | **nova** (pública, opcional) |
| `StorybookToolPanelTheme` | — | **nova** (pública, opcional) |

### Migration guide (1.3.1 → 1.4.0)

1. **Sem ação obrigatória:** atualize para `storybook_ds: ^1.4.0` e rode `flutter pub get` — nenhuma quebra de contrato.
2. **Opcional:** sobrescreva `panelsConfig` ou `toolPanelTheme` na sua classe `extends Storybook<T>` para customizar painéis redimensionáveis e tema dos painéis laterais.

---

## [1.3.1] - 2026-12-05

- **Publicação da versão 1.3.1** — release de manutenção com correções de bugs críticos identificados pós-publicação de 1.3.0 e atualizações de compatibilidade com as últimas versões do Flutter e das dependências do pubspec.
- **Correção de estabilidade** — ajuste em `DevicePreviewStore` para evitar warning de estado não inicializado em builds rápidas.
- **Atualização de dependências** — `flutter_lints` atualizado para ^4.0.1, `shared_preferences` para ^2.5.1, `device_frame` para ^1.4.1.
- **Melhoria de DX** — docs atualizados nos READMEs (EN e PT-BR) com exemplos de migração `AttributeDto` → `AttributeModel` e novas receitas rápidas.

### Added

- (ver 1.3.0 para detalhes completos)

### Changed

- (ver 1.3.0 para detalhes completos)

### Fixed

- **DevicePreviewStore warning** — resolvido aviso de `notInitialized` em builds onde o controller ainda não foi inicializado no primeiro frame.
- **Compatibilidade Flutter** — ajustes menores para compatibilidade com Flutter 3.5+ e últimos hotfixes.

### Compatibility

| API | 1.3.0 | 1.3.1 |
|-----|-------|-------|
| `AttributeDto` (typedef) | `@deprecated` → `AttributeModel` | mantido, sem mudanças |
| `AttributeModel` | pública, classe canônica | pública, sem mudanças |
| `StorybookTheme` | pública, opcional | pública, sem mudanças |
| `AttributeEditorRegistry` | pública (nova em 1.3.0) | pública, sem mudanças |
| `AttributeValue` | pública (nova em 1.3.0) | pública, sem mudanças |

### Migration guide (1.3.0 → 1.3.1)

1. **Sem ação:** se você está em 1.3.0, **não precisa mudar nada** — esta é uma release de manutenção pura.
2. **Opcional:** se quiser testar as correções de estabilidade, atualize para 1.3.1 e execute `flutter pub get` seguido de `flutter clean`.

---

## [1.3.0] - 2026-06-12

Versão de **refatoração arquitetural e correções de estabilidade**. O pacote foi reorganizado em torno de `AttributeModel` (com `AttributeDto` mantido como `@deprecated` typedef), introduziu um **registry de estratégias** extensível para os editores do painel, expôs uma **`StorybookTheme`** configurável para o chrome do storybook e corrigiu dois crashes de inicialização do `DevicePreview`. **Nenhuma breaking change** — código que rodava em `1.2.5` continua compilando e rodando em `1.3.0` (apenas com avisos de deprecation em `AttributeDto`).

### Added

- **Refatoração `AttributeDto` → `AttributeModel`** com classe canônica em `lib/src/models/model/attribute_model.dart`. `lib/src/models/dto/attribute_dto.dart` agora é apenas um `typedef @deprecated` que aponta para `AttributeModel` — projetos existentes que ainda referenciam `AttributeDto` continuam compilando, mas recebem um aviso de deprecation.
  - **Impacto:** Nenhum para consumidores que já usavam `AttributeModel` (o nome público recomendado desde `1.2.5`). Consumidores que ainda escrevem `AttributeDto` devem migrar para `AttributeModel`; a lib segue exportando o typedef enquanto o ecossistema se atualiza.
  - **Migração:** troca textual `AttributeDto` → `AttributeModel` (mesma API).
- **Registry de estratégias de editor (`AttributeEditorRegistry`)** em `lib/src/widgets/attributes_variant/strategies/`. Substitui a cadeia `if/else is XType` que existia em `attribute_variant.dart` por um **padrão Strategy** com `priority` e fallback configurável.
  - **Impacto:** extensibilidade — apps que precisarem de um editor customizado (ex.: `DateStrategy`, `LocaleStrategy`) podem registrar via `AttributeEditorRegistry.instance.register(...)` em `main()` sem alterar o core da lib. Estratégias padrão (`String`, `Bool`, `Number`, `Function`, `Object`, `Default`) são registradas uma única vez pelo `Storybook.initState`.
  - **Fallback seguro (`SafeNoOpFallback`):** quando nenhuma estratégia aceita um atributo, o painel renderiza um hint em vez de lançar exceção — evita crashes em atributos experimentais.
- **`AttributeValue` (em `lib/src/utils/attribute_value.dart`)** — helpers estáticos (`toDouble`, `toInt`, `toBool`, `valueToString`, `createForType`, `isPresent`) para conversão segura de `VariableOption.value`. Substitui coerções manuais que causavam `TypeError` em sliders (ex.: `bool is not a subtype of double?`).
- **`StorybookTheme` (ThemeExtension)** em `lib/src/theme/` — tokeniza o chrome do storybook (cor de borda do painel, cores do chip selecionado/não-selecionado, cores da toolbar light/dark, título da `AppBar`, cor do asterisco de campo obrigatório, largura do painel colapsável). Acompanha `StorybookThemePresets.{light, dark, cupertino, material3}`.
  - **Impacto:** consumidores que querem alinhar o painel do storybook ao DS do produto passam a poder fazer `storybookTheme: StorybookThemePresets.material3` em vez de aceitar os defaults.
  - **Migração:** nenhum getter novo obrigatório; o getter `StorybookTheme? get storybookTheme => null;` da base `Storybook` continua opcional.
- **Cobertura de testes em `test/`** — 13 novos arquivos cobrindo `AttributeModel`, `StorybookTheme`, `StorybookThemeScope`, `StorybookToolbarColors`, `DevicePreviewStore`, `ContentWidget`, `FunctionAttributeEditor`, reatividade do painel e regressões conhecidas. Estrutura: `test/src/{models,theme,device_preview,widgets}/`.

### Changed

- **Reorganização interna dos exports** em `lib/storybook_ds.dart` — adicionados `StorybookTheme`, `StorybookThemeScope`, `StorybookToolbarColors`, `AttributeChangeBus`, `AttributeEditorRegistry`, `AttributeEditorStrategies`, `AttributeEditorStrategy`, `AttributeValue`. Consumidores que importam `package:storybook_ds/storybook_ds.dart` ganham acesso direto; quem importava paths internos (`package:storybook_ds/src/...`) deve preferir o barrel.
- **`item_attribute_*` reescritos como `AttributeEditorStrategy`** — `StringAttributeEditor`, `BoolAttributeEditor`, `NumberAttributeEditor`, `FunctionAttributeEditor`, `ObjectAttributeEditor`, `DefaultAttributeEditor`. Comportamento de UI idêntico ao de `1.2.5`; apenas a estrutura interna mudou.
- **`item_attribute_object`**: agora delega a atualização do objeto à função `merge` configurada em `ObjectInObjectType`; lança `StateError` explícito se `merge` ou a instância atual estiverem ausentes (mesmo comportamento de `1.2.5`, mensagem de erro mais clara).
- **`Storybook.initState`**: registra as estratégias padrão via `registerStandardAttributeStrategies(AttributeEditorRegistry.instance)` uma única vez por processo (flag estática `_strategiesRegistered`). Consumidores que precisarem registrar uma estratégia própria devem chamar `AttributeEditorRegistry.instance.register(...)` **após** o `super.initState()`.
- **`AttributeChangeBus`**: barramento de mudanças por instância de `Storybook` (não é mais singleton), usado para evitar `setState(() {})` cego em `onUpdateAttributes`.
- **Exemplo em `example/` reescrito** — `CustomCard` agora usa a API `AttributeModel`, declara `@StorybookModel() class CustomCardSettings`, gera `mergeCustomCardSettings` via `build_runner` (configurado em `example/build.yaml`), e o app de exemplo separa temas em `example/lib/sample_themes.dart` (Material 3 via `ColorScheme.fromSeed` para `sage`, `ocean`, `plum`).
- **READMEs (EN e PT-BR)** reescritos para refletir a API `AttributeModel`, o fluxo sem reflexão, o uso do `storybook_ds_builder` para `merge*` e receitas rápidas para os principais tipos de knob.

### Fixed

- **`DevicePreviewStore` "Not initialized"** — crash que ocorria no primeiro frame quando a UI do `DevicePreview` (seção `Device` / `Accessibility` / `Settings` do tool panel) lia seletores (`selectedDevice`, `selectedLocale`, `selectedBrightness`, `selectedOrientation`, etc.) antes do `initialize()` resolver. Os seletores agora têm **fallbacks seguros** para o estado `notInitialized` em vez de lançar `Exception('Not initialized')`. **Impacto:** elimina o crash vermelho no log ao abrir uma story pela primeira vez.
- **`ToolPanel` `ParentDataWidget` no título da `AppBar`** — removido um `Flexible` indevido em torno do título da `AppBar` de ferramentas que disparava assert `A RenderFlex overflowed by N pixels` / `ParentDataWidget` quando o título era longo (ex.: nome de story longo + `ThemeSettings` ativo). **Impacto:** corrige crash visual em telas estreitas / títulos longos.
- **Performance geral do `Storybook`**: `updatePreviewCode` é gerado uma vez por build do bloco, `breakSpaceLevel` otimizado, e a atribuição confusa ao parâmetro de mesmo nome em `updatePreviewCode` foi removida (não muda comportamento observável; só limpeza interna).

### Compatibility

| API | 1.2.5 | 1.3.0 |
|-----|-------|-------|
| `AttributeDto` (typedef) | público | `@deprecated` → aponta para `AttributeModel` (continua exportado, compila com warning) |
| `AttributeModel` | público | público, **classe canônica** |
| `StorybookAttributeFactories` | público | público, sem mudanças |
| `@StorybookModel()` | público | público, sem mudanças |
| `MultipleThemeSettings` / `ThemeSettings` | público | público, sem mudanças |
| `StorybookTheme` | (não existia) | público, opcional |
| `AttributeEditorRegistry` | (interno, sem export) | **público** (para registro de estratégias customizadas) |
| `AttributeValue` | (não existia) | público, utilitário |
| `lib/src/...` paths internos | exportados por conveniência | continuam funcionando, mas prefira `package:storybook_ds/storybook_ds.dart` |

### Migration guide (1.2.5 → 1.3.0)

1. **Opcional (recomendado):** troque `AttributeDto` por `AttributeModel` no seu código. É rename puro.
2. **Sem ação:** se você só usa `AttributeModel`, `StorybookAttributeFactories`, `@StorybookModel()`, `MultipleThemeSettings` e `ThemeSettings`, **não precisa mudar nada**.
3. **Opcional:** se quiser customizar cores do chrome, sobrescreva `storybookTheme` na sua `State extends Storybook<T>`.
4. **Opcional:** se quiser registrar um editor customizado, faça `AttributeEditorRegistry.instance.register(MinhaEstrategia())` no `initState` da sua story, **após** `super.initState()`.

## [1.2.5] - 2026-04-03

### Breaking changes

- **Removida a dependência `reflectable`**. Não há mais reflexão em tempo de execução; em Flutter (AOT) isso não é suportado de forma nativa.
- **`AttributeDto.objectInObject`** exige o parâmetro opcional **`merge`** (`StorybookNestedMerge`) para edição de objetos aninhados no painel. Sem `merge`, o fluxo que atualizava o filho via reflexão deixa de existir.
- Removidos **`UtilsReflectable`**, **`UtilsAttributeReflectable`** e **`generateAttributes`**. Use lista manual de `AttributeDto` ou o gerador opcional `storybook_ds_builder` (repositório, pasta `builder/`) com **`@StorybookModel()`**.
- **`StorybookAttributeFactories`** substitui o antigo `UtilsAttributeReflectable.factoryAttributeDtoString` (mesmo comportamento para strings longas de exemplo).

### Added

- **`lib/annotations.dart`**: anotação **`@StorybookModel()`** para geração de funções `merge*` (via `build_runner` + pacote `storybook_ds_builder`).
- **`StorybookNestedMerge`** e campo **`merge`** em **`ObjectInObjectType`** / factory **`AttributeDto.objectInObject`**.
- **`lib/src/utils/attribute_factories.dart`**: **`StorybookAttributeFactories`** exportado pelo pacote.
- Documentação nos README (inglês e PT-BR) sobre fluxo sem reflexão e uso do gerador.

### Fixed

- **`DevicePreview`**: **`dispose()`** passa a encerrar o **`StreamController`** de screenshots (`_onScreenshot`), evitando vazamento ao desmontar o widget.
- **`assert_inherited_media_query`**: compatível com Flutter 3.7+ em que **`useInheritedMediaQuery`** foi descontinuado; o assert não falha mais sem essa flag no `MaterialApp` interno.
- **`StoryBookComponent`**: descarte correto do **`ValueNotifier`** quando o controller é criado internamente; o controller efetivo é repassado ao estado filho (correção de bug quando `widget.controller` era `null`).
- **`DSDropdownContainer`**: **`AnimationController.dispose()`**, remoção do listener no dispose e **`dispose` do `DSDropdownController` apenas quando criado pelo container** (não descarta controller injetado pelo app).
- **`ContentWidget` / `Builders`**: seleção do construtor padrão deixa de usar **`Future.delayed` no `build`**; agendamento único com **`addPostFrameCallback`** + flag.
- **`Storybook`**: geração do código de preview uma vez por build do bloco; **`breakSpaceLevel`** otimizado; remoção de atribuição confusa ao parâmetro em **`updatePreviewCode`**.
- **`StoryBookComponentController.getWhereAttribute`**: não lança mais se o nome do atributo não existir (retorna `null`).

### Changed

- **`item_attribute_object`**: usa **`merge`** do **`ObjectInObjectType`**; lança **`StateError`** explícito se **`merge`** ou instância atual estiver ausente.
- Exemplo no repositório (`example/`): temas de exemplo com **Material 3** (`ColorScheme.fromSeed`), reorganização de stories, nomes mais genéricos e **`builders`** alinhados aos construtores do `CustomCard`.

---

## 1.2.3+22 - Atualização de versões de bibliotecas e melhor compatibilidade com Flutter 3.38
- Atualização das versões das bibliotecas de dependências para melhor compatibilidade com Flutter 3.38
- Removida dependência da biblioteca `collection`, substituída por função local `groupBy` para reduzir dependências externas
- Atualizadas as seguintes bibliotecas: `shared_preferences` para ^2.5.0, `build_runner` para ^2.4.15, `freezed` para ^2.5.8, `json_serializable` para ^6.9.0, `freezed_annotation` para ^2.4.4
- Melhorias na compatibilidade e estabilidade do pacote

## 1.2.4+21 - Adicionar suporte de builder ao StoryBookComponent e limpeza de exports
- Estamos animados em anunciar a versão 1.2.4+21 da nossa biblioteca, que traz uma nova opção poderosa para seus componentes! Agora, além de dados primitivos, você pode usar objetos complexos com a funcionalidade `AttributeDto.objectInObject`. Esta atualização permite maior flexibilidade e riqueza na construção de seus componentes, facilitando a integração de estruturas de dados mais elaboradas.

## 1.2.3+20 - Adicionar suporte de builder ao StoryBookComponent e limpeza de exports
- Introduzido parâmetro opcional `builder` ao `StoryBookComponent` e garantido que `child` ou `builder` seja obrigatório. Refatorados exports em `storybook_ds.dart` para melhor organização e consistência. Também incluídas correções menores no tratamento de atributos e atualizado pubspec.lock para versão 1.2.2+19.

## 1.2.0+19 - Melhorias em recursos visuais 
- Resolvendo problema de abertura de modais quando tela completa

## 1.2.0+18 - Melhorias em recursos visuais 
- Melhorias em recursos visuais 

## 1.1.0+17 - Opcão para poder escolher themas diferentes
- Opcão para poder escolher themas diferentes

## 0.0.16 - Incluir scala e layout do display
- Incluir opção de sugestões quando o tipo for String

## 0.0.15 - Incluir scala e layout do display
- Incluir ferramentas de ajustes de scala e redirecionamento de layout do display

## 0.0.14 - Incluir visualização de Wrap 
- Ajustar visualização para dispositivo mobile 

## 0.0.11 - Incluir visualização de Wrap 
- Correção de problema de compatibilidade de SDK 3.3.10

## 0.0.10 - Incluir visualização de Wrap
- Incluir tabela com valores das variaveis do componente

## 0.0.9 - Incluir visualização de Wrap 
- Experimental MUDANÇA QUEBRANTE: mudanças em implementação da `class` storybook

## 0.0.8 - Incluir visualização de Wrap 
- Incluir visualização de Wrap

## 0.0.7 - Correções de bugs, implementação de edição para valores numéricos
- Correções de bugs, implementação de edição para valores numéricos

## 0.0.5 - Edição de documentação de utilização
- Documentação de utilização

## 0.0.1 - Primeira Publicação
- Publicação do pacote 
