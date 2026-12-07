# Refinamento Técnico: Otimização de Performance e Fluidez de Telas

## 1. Resumo Executivo & Diagnóstico Geral
- **Principais ofensores encontrados:**
  1. **Tempestade de rebuilds globais a cada edição de atributo (`Storybook` + `AttributeChangeBus`):** o `ValueListenableBuilder` no topo de `Storybook.build()` reconstrói toda a árvore (`DevicePreview`, painéis laterais, `MaterialApp` do preview e `_StoryCodeView`), enquanto cada `AttributeVariant` escuta o mesmo `AttributeChangeBus` e chama `setState(() {})` indiscriminadamente — sem filtro por atributo e sem debounce na digitação.
  2. **4 rebuilds consecutivos em cascata ao trocar de construtor:** `Builders._handleConstructorTap` dispara `setState` local + duas notificações duplicadas via `selectedConstructor` / `onUpdateSelectedConstructor` + uma quarta notificação via `onAttributes`.
  3. **Disparo de `DevicePreviewStore.notifyListeners()` em 60–120Hz durante redimensionamento de painéis:** `_persistRatios` atualiza `store.data` em cada pixel arrastado no `TrResizable`, reavaliando todos os `Selector` e `context.select` da árvore a cada frame.
  4. **Listas não virtualizadas e scroll aninhado:** `LocalePicker` instancia ~560+ `ListTile`s de uma só vez em `ListView(children: ...)` (com filtragem repetida por item), `AttributesVariantWidget` usa `Column` dentro de `SingleChildScrollView` aninhado em `CustomScrollView`, e `_PlatformModelPicker` usa `context.select` retornando uma nova `List` a cada notificação (quebrando o memoizing do `Provider`).
  5. **Assinaturas explosivas de `Provider` em `SystemSection` e vazamentos de recursos:** `context.select` é invocado dentro de `locales.firstWhere(...)` (registrando centenas de listeners duplicados em um único `build()`), além de `ui.Image`, `Timer`, `ValueNotifier`, `TextEditingController` e `OverlayEntry` sem `dispose()`/`remove()`.
- **Impacto percebido pelo usuário:** engasgos (jank) ao digitar em campos `String` ou alternar atributos em componentes com muitos parâmetros; travamento perceptível ao arrastar divisórias dos painéis laterais; lentidão ao abrir e filtrar a lista de `Locale` ou `Device model`; consumo crescente de memória/GPU ao capturar screenshots ou alternar entre stories.

---

## 2. Mapa de Gargalos por Criticidade

### 🔴 Prioridade Alta (Impacto imediato na fluidez da tela)

- **Tempestade de rebuilds globais no `Storybook` + broadcast sem filtro no `AttributeChangeBus`**
  - **Onde está:** `lib/src/widgets/storybook/storybook.dart` (`Storybook.build`, linhas 131–166; `_StoryPreview.build`, linhas 274–318), `lib/src/widgets/attributes_variant/attribute_variant.dart` (`_AttributeVariantState.initState` / `_onChangeBusNotify`, linhas 66–78) e `lib/src/widgets/attributes_variant/item_attribute_string.dart` (`_handleTextChange`, linhas 102 e 139–149).
  - **O que está acontecendo:** O `ValueListenableBuilder<StoryBookComponentProperties>` envolve toda a página, recriando `ToolsPanelModel` (linhas 278 e 285), `ContentWidget`, `DevicePreview` e o `MaterialApp` interno a cada mudança. Em paralelo, **todos** os `AttributeVariant` montados assinam `widget.changeBus` e executam `setState(() {})` mesmo quando outro atributo foi alterado. Em `ItemAttributeString`, cada tecla pressionada dispara imediatamente esse ciclo inteiro sem debounce.
  - **Critério de Aceite (Como resolver):**
    1. Isolar o `ValueListenableBuilder` para envolver apenas o `builder` do componente previewed (`buildComponentWidget`) e o `_StoryCodeView`, mantendo `DevicePreview`, `toolsPanelLeft` e `toolsPanelRight` estáveis (passando-os como `child` ou construindo-os fora do `ValueListenableBuilder`).
    2. Em `AttributeChangeBus`, expor o nome do último atributo alterado (ou usar um `ValueNotifier` por atributo / filtro no listener) para que `_AttributeVariantState._onChangeBusNotify` só chame `setState` quando `changedAttributeName == widget.attribute.name` (ou quando for filho direto em `ObjectInObjectType`).
    3. Adicionar debounce (ex.: 150–250ms com `Timer` devidamente cancelado em `dispose()`) em `ItemAttributeString._handleTextChange` antes de propagar `onAttributes`.
  - **Ganho esperado:** Redução de ~90% nos rebuilds por interação em stories com 15+ atributos; digitação fluida a 60fps sem travar o painel lateral nem reconstruir o `DevicePreview`.

- **Cascata de 4 rebuilds simultâneos ao selecionar um construtor**
  - **Onde está:** `lib/src/widgets/storybook/storybook.dart` (linhas 147–150) e `lib/src/widgets/content_widget.dart` (`_BuildersState._handleConstructorTap`, linhas 286–301).
  - **O que está acontecendo:** Ao tocar em um chip de construtor, `_handleConstructorTap` chama `setState` (rebuild 1), invoca `onSelectedConstructor`, que executa `selectedConstructor = c` (`notifyListeners()`, rebuild 2) e logo depois `onUpdateSelectedConstructor(c)` (`notifyListeners()`, rebuild 3), e por fim invoca `widget.onAttributes?.call(...)` (`notifyListeners()`, rebuild 4).
  - **Critério de Aceite (Como resolver):**
    1. Em `storybook.dart` (L147–150), remover a atribuição redundante `selectedConstructor = c;` e chamar apenas `onUpdateSelectedConstructor(c);`.
    2. Em `StoryBookComponentController.selectedConstructor` (`storybook_component.dart`, L71–74), adicionar guarda `if (properties.selectedConstructor == value) return;` antes de `notifyListeners()`.
    3. Evitar chamar `onUpdateAttributes` em sequência imediata quando a atualização já foi notificada pela troca de construtor (ou unificar em um método atômico `controller.updateConstructorAndAttributes(...)` com um único `notifyListeners()`).
  - **Ganho esperado:** Redução de 4 rebuilds completos da tela para 1 único rebuild por troca de construtor.

- **Flood de `notifyListeners()` em 60–120Hz ao redimensionar painéis laterais**
  - **Onde está:** `lib/src/device_preview/device_preview.dart` (`_controllerFor` / `_persistRatios`, linhas 938–940 e 1025–1035) e `lib/ds/resizable/tr_resizable.dart` (`onHorizontalDragUpdate`, linhas 402–418).
  - **O que está acontecendo:** `_controller.addListener(_persistRatios)` reage a cada frame de arraste (`setPairRatio`), atribuindo `store.data = store.data.copyWith(...)`. Mesmo com debounce no `storage.save`, o setter `store.data=` chama `notifyListeners()` a cada pixel movido, fazendo todos os `Selector` e `context.select` de `DevicePreview` rodarem em todo frame do drag.
  - **Critério de Aceite (Como resolver):**
    1. Adicionar callback `onResizeEnd` (ou `onDragEnd`) no `TrResizable` e chamar `_persistRatios()` apenas ao soltar a divisória (ou aplicar um debounce no próprio `_persistRatios` antes de gravar em `store.data`).
    2. Opcionalmente, criar método `store.updatePanelRatiosSilent(...)` que atualiza o dado em memória e agenda `_debouncedSave` sem disparar `notifyListeners()`, já que o `TrResizable` já controla visualmente o layout via seu próprio `TrResizableController`.
  - **Ganho esperado:** Eliminação total de reavaliações do `Provider` durante o arraste; redimensionamento suave a 60–120fps.

- **Listas pesadas sem virtualização e `context.select` quebrado em seletores de Locale e Device**
  - **Onde está:**
    - `lib/src/device_preview/views/tool_panel/sections/subsections/locale.dart` (`LocalePickerState.build`, linhas 44–73).
    - `lib/src/device_preview/views/tool_panel/sections/subsections/device_model.dart` (`_PlatformModelPicker.build`, linhas 118–150).
    - `lib/src/widgets/attributes_variant/attributes_variant_widget.dart` (linhas 39–71) + `lib/src/widgets/content_widget.dart` (linhas 67–90).
  - **O que está acontecendo:**
    - `LocalePicker` constrói eagerly ~560+ `ListTile`s de `defaultAvailableLocales` usando `ListView(children: ...)` e recalcula `this.filter.trim().toLowerCase()` dentro do `.where()` para cada item a cada tecla digitada.
    - `_PlatformModelPicker` retorna uma **nova instância de `List`** dentro de `context.select(...)` (`.where(...).toList()..sort(...)`). Como `List` usa igualdade por identidade, o `Provider` considera o valor sempre alterado e reconstrói/reordena a lista a cada notificação da store. Além disso, usa `ListView(children: ...)`.
    - `AttributesVariantWidget` renderiza todos os atributos em uma `Column` dentro de um `SingleChildScrollView` (`ContentWidget`), que por sua vez está dentro de `ToolPanelSection` (`SliverList` dentro de `CustomScrollView`), criando scroll aninhado e impedindo lazy building.
  - **Critério de Aceite (Como resolver):**
    1. Em `LocalePicker`: mover `final normalizedFilter = filter.trim().toLowerCase();` para fora do `.where()`, cachear a lista filtrada no estado quando `filter` mudar e renderizar com `ListView.builder` (com `itemExtent: 64` ou `prototypeItem`).
    2. Em `_PlatformModelPicker`: selecionar apenas `store.devices` (referência estável) no `context.select`, filtrar/ordenar fora do seletor (ou em cache memoizado por plataforma) e usar `ListView.builder`.
    3. Em `ContentWidget` / `AttributesVariantWidget`: remover o `SingleChildScrollView` redundante de `ContentWidget` (já que o `ToolPanel` provê `CustomScrollView`) e converter a lista de atributos para `SliverList.builder` (ou `ListView.builder` quando usado standalone).
  - **Ganho esperado:** Queda drástica no tempo de abertura e filtragem de `LocalePicker`/`DeviceModelPicker` (de O(N) widgets montados para ~12 visíveis) e remoção de scroll aninhado no painel de atributos.

- **Chamada de `context.select` dentro de loop `firstWhere` em `SystemSection`**
  - **Onde está:** `lib/src/device_preview/views/tool_panel/sections/system.dart` (`SystemSection.build`, linhas 36–43).
  - **O que está acontecendo:** `context.select((DevicePreviewStore store) => store.data.locale)` está escrito **dentro da closure** de `locales.firstWhere(...)`, sendo invocado centenas de vezes (até ~560 iterações) em um único `build()` e registrando centenas de seletores duplicados no `Provider`.
  - **Critério de Aceite (Como resolver):** Extrair `final currentLocaleCode = context.select((DevicePreviewStore store) => store.data.locale);` para uma variável local **antes** de chamar `locales.firstWhere((e) => e.code == currentLocaleCode, ...)`.
  - **Ganho esperado:** Eliminação de centenas de assinaturas duplicadas no `Provider` e redução imediata do tempo de build de `SystemSection`.

---

### 🟡 Prioridade Média (Otimizações estruturais e de estado)

- **Árvore excessivamente profunda com `Navigator`s duplicados e overlay de modo `small` sempre montado**
  - **Onde está:** `lib/src/device_preview/views/large.dart` (linhas 62–73), `lib/src/device_preview/views/tool_panel/tool_panel.dart` (linhas 34–57) e `lib/src/device_preview/device_preview.dart` (linhas 735–763).
  - **O que está acontecendo:** `DevicePreviewLargeLayout` envolve `ToolPanel` em um `Navigator`, e `ToolPanel` cria um **segundo `Navigator`** imediatamente abaixo — duplicando o custo de rota/overlay nos dois painéis laterais. Além disso, o `Positioned` com `Localizations` + `Navigator` + `Scaffold` usado apenas para o bottom sheet do layout `small` (L735–763) permanece montado no `Stack` mesmo em telas grandes (`!isSmall`).
  - **Critério de Aceite (Como resolver):** Remover o `Navigator` externo de `DevicePreviewLargeLayout` (mantendo apenas o `Navigator` de `ToolPanel`) e condicionar a montagem do `Positioned` de popover em `device_preview.dart` a `if (isSmall)`.
  - **Ganho esperado:** Redução de 3 instâncias inteiras de `Navigator`/`Overlay`/`Localizations` na árvore em desktop/web, diminuindo uso de memória e profundidade de hit-testing/layout.

- **Reconstrução de `ThemeData` completos em todo `build()`**
  - **Onde está:** `lib/src/device_preview/views/theme.dart` (`asThemeData`, linhas 7–74), consumido em `device_preview.dart` (L677–678), `large.dart` (L47), `small.dart` (L40), `tool_panel.dart` (L43) e `settings.dart` (L36–37).
  - **O que está acontecendo:** `ThemeData.dark()` / `ThemeData.light()` + `.copyWith(...)` são recalculados do zero em todo `build()` (alocando esquemas de cor, tipografia e subtemas), embora os enums possuam apenas 2 valores fixos (`dark` e `light`).
  - **Critério de Aceite (Como resolver):** Cachear as instâncias resultantes em campos `static final ThemeData` dentro de `ThemeBackgroundExtension` e `ThemeToolbarExtension`.
  - **Ganho esperado:** Eliminação de dezenas de alocações pesadas de `ThemeData` por segundo durante interações nos painéis.

- **Rebuild pós-frame redundante no `initState` de `DevicePreviewLargeLayout`**
  - **Onde está:** `lib/src/device_preview/views/large.dart` (`DevicePreviewLargeLayoutState.initState`, linhas 28–38).
  - **O que está acontecendo:** Um `addPostFrameCallback((_) => setState(() {}))` (resquício de código legado que referenciava um `_overlayKey` inexistente) força uma reconstrução completa dos painéis esquerdo e direito imediatamente após o primeiro frame.
  - **Critério de Aceite (Como resolver):** Remover o `addPostFrameCallback` desnecessário e converter `DevicePreviewLargeLayout` em `StatelessWidget`.
  - **Ganho esperado:** Remoção de 2 rebuilds integrais dos painéis laterais na abertura de cada story.

- **Falta de memoização real, `MediaQuery.of` amplo, `LayoutBuilder` ocioso e 10+ `context.select` em `_buildPreview`**
  - **Onde está:**
    - `lib/src/widgets/content_widget.dart` (`_extractUniqueBuilders`, linhas 65 e 127–145).
    - `lib/src/widgets/storybook/storybook.dart` (`MediaQuery.of`, linhas 121–123; `_StoryCodeView._generateCode`, linha 352).
    - `lib/src/widgets/attributes_theme_widget.dart` (`LayoutBuilder`, linhas 40–41).
    - `lib/src/device_preview/device_preview.dart` (`_mediaQuery`, linhas 321–376; `_buildPreview`, linhas 534–615) e `lib/src/device_preview/state/store.dart` (`deviceInfo`, linhas 214–227).
  - **O que está acontecendo:**
    - `ContentWidget` é `StatelessWidget` e recalcula `_extractUniqueBuilders` em todo build apesar do comentário `// RN-03: Memoizar builders`.
    - `Storybook.build` usa `MediaQuery.of(context)` inteiro, reagindo a qualquer alteração irrelevante de `MediaQueryData`.
    - `AttributesThemeWidget` envolve sua árvore em `LayoutBuilder` sem usar `constraints`.
    - `_buildPreview` tem 1 `Selector`, mas seu builder ainda dispara 1 `context.select` extra + 9 `context.select` dentro de `_mediaQuery`, e `store.deviceInfo` faz busca linear `firstWhere` com `toString()` a cada leitura.
  - **Critério de Aceite (Como resolver):**
    1. Substituir `MediaQuery.of(context)` em `storybook.dart` por `MediaQuery.sizeOf(context)` e `MediaQuery.viewInsetsOf(context)`.
    2. Remover o `LayoutBuilder` ocioso de `AttributesThemeWidget`.
    3. Consolidar os campos de acessibilidade/orientação/teclado/tema de `_mediaQuery` dentro do `_PreviewModel` do `Selector` de `_buildPreview`, removendo os 10 `context.select` aninhados, e indexar `devices` por `Map<String, DeviceInfo>` em `DevicePreviewStore`.
    4. Memoizar `_extractUniqueBuilders` e o snippet gerado em `_StoryCodeView` (ex.: em estado ou cache invalidado apenas quando `attributes`/`selectedConstructor` mudam).
  - **Ganho esperado:** Menos passes de layout, menos assinaturas no `InheritedWidget`/`Provider` e menor trabalho síncrono na thread de UI durante rebuilds.

- **Vazamentos de memória e recursos sem `dispose()`**
  - **Onde está:**
    - `lib/src/widgets/storybook/storybook.dart` (linhas 26–35): `internalController` (`StoryBookComponentController` / `ValueNotifier`) não é descartado em `Storybook.dispose()`.
    - `lib/src/device_preview/state/store.dart` (linhas 61 e 178–183): `_saveDebounceTimer` (`Timer`) não é cancelado pois `DevicePreviewStore` não sobrescreve `dispose()`.
    - `lib/src/device_preview/device_preview.dart` (`screenshot`, linhas 485–491): `ui.Image` obtido via `boundary.toImage(...)` não chama `image.dispose()` após `toByteData`.
    - `lib/src/device_preview/views/tool_panel/sections/subsections/custom_device.dart` (linhas 15–20): `TextEditingController` criado dentro do `builder` de `showDialog` nunca recebe `dispose()`.
    - `lib/ds/dropdown/ds_dropdown_button.dart` (linhas 132–138): `_controller` criado internamente nunca recebe `dispose()`.
    - `lib/ds/dropdown/ds_dropdown_container.dart` (linhas 58–66 e 112–120): `_floatingDropdown` (`OverlayEntry`) não é removido se o widget for desmontado enquanto aberto.
  - **Critério de Aceite (Como resolver):**
    - Em `Storybook`: rastrear ownership do `internalController` (ex.: `_ownsInternalController`) e chamar `dispose()` no `@override void dispose()`.
    - Em `DevicePreviewStore`: sobrescrever `dispose()` chamando `_saveDebounceTimer?.cancel(); super.dispose();`.
    - Em `DevicePreview.screenshot`: envolver `image.toByteData(...)` em `try { ... } finally { image.dispose(); }`.
    - Em `custom_device.dart`: extrair o conteúdo do diálogo para um `StatefulWidget` próprio que gerencia e faz `dispose()` do `TextEditingController`.
    - Em `DSDropdownButton`: rastrear `_ownsController` e descartá-lo em `dispose()`.
    - Em `DSDropdownContainer`: manter `_floatingDropdown` como `OverlayEntry?`, removê-lo em `dispose()` se ainda montado (`_floatingDropdown?.remove();`) e guardar `mounted` antes de `setState` no `.then(...)` da linha 62.
  - **Ganho esperado:** Prevenção de vazamentos de memória RAM/GPU e eliminação de erros de `setState() called after dispose()` / timers órfãos.

---

### 🟢 Prioridade Baixa (Boas práticas e prevenção)

- **Uso de widget `Opacity` causando offscreen `saveLayer` na GPU**
  - **Onde está:** `lib/src/widgets/attributes_variant/attribute_variant.dart` (L283), `lib/src/widgets/attributes_variant/item_attribute_number.dart` (L104), `lib/src/device_preview/views/tool_panel/sections/accessibility.dart` (L56, L76, L96), `lib/src/device_preview/views/tool_panel/sections/device.dart` (L77, L148, L166) e `example/lib/custom_card.dart` (L253).
  - **O que está acontecendo:** O widget `Opacity` com valor intermediário (`0.3` / `0.5`) força a engine a alocar um buffer offscreen (`saveLayer`) para compositar os filhos. Nos casos de ícones (`accessibility.dart` e `device.dart`), o mesmo efeito visual é obtido alterando diretamente a cor com `withValues(alpha: 0.3)` sem custo de `saveLayer`; em `Switch`/`Slider`, passar `onChanged: null` já aplica o estado desabilitado nativo do Material.
  - **Critério de Aceite (Como resolver):** Substituir `Opacity` em `Icon` por `color: iconColor.withValues(alpha: enabled ? 1.0 : 0.3)` e utilizar o estado nativo `onChanged: null` em `Switch`/`Slider` onde aplicável.
  - **Ganho esperado:** Redução de chamadas `saveLayer` no rasterizador e menor pressão de GPU em rolagens.

- **Imagem de rede sem `cacheWidth`/`cacheHeight` no app de exemplo**
  - **Onde está:** `example/lib/custom_card.dart` (`_buildImage`, linhas 268–290).
  - **O que está acontecendo:** `Image.network` carrega a imagem (`600x300` ou maior se customizada) sem `cacheWidth`/`cacheHeight`, decodificando o bitmap em resolução nativa mesmo sendo exibida em altura fixa de `160px`.
  - **Critério de Aceite (Como resolver):** Definir `cacheHeight: (160 * MediaQuery.devicePixelRatioOf(context)).round()` (ou usar `ResizeImage`) no `Image.network`.
  - **Ganho esperado:** Menor consumo de memória de imagem no `ImageCache` e decodificação mais rápida.

- **Uso de `shrinkWrap: true` em `DSDropdownButton`, `Provider.of` sem `listen: false` e `context.select` duplicado**
  - **Onde está:**
    - `lib/ds/dropdown/ds_dropdown_button.dart` (L239–241) + `lib/ds/dropdown/ds_dropdown_container.dart` (L158): `ListView.builder(shrinkWrap: true)` dentro de `SingleChildScrollView`.
    - `lib/src/device_preview/device_preview.dart` (L258 e L273): `showToolbar` e `hideToolbar` chamam `Provider.of<DevicePreviewStore>(context)` sem `listen: false`.
    - `lib/src/device_preview/views/tool_panel/tool_panel.dart` (L79–87 e L155–164): `_ToolPanel` executa o mesmo `context.select` duas vezes por build.
  - **Critério de Aceite (Como resolver):**
    1. Remover `SingleChildScrollView` ao redor de `widget.child` em `DSDropdownContainer` e usar `Flexible` + `ListView.builder` (sem `shrinkWrap: true`) em `_DropdownContent`.
    2. Adicionar `listen: false` (ou usar `context.read<DevicePreviewStore>()`) em `DevicePreview.showToolbar` e `DevicePreview.hideToolbar`.
    3. Passar `isEnabled` já lido em `_ToolPanel.build` como parâmetro para `_getLeading`.
  - **Ganho esperado:** Virtualização efetiva em dropdowns longos, correção de bug potencial em callbacks do `Provider` e remoção de assinatura redundante.

- **Duplo debounce e `StorybookTheme.defaults()` instanciado a cada `build()`**
  - **Onde está:** `lib/src/widgets/storybook/storybook.dart` (L120) e `lib/src/device_preview/storage/` (detalhado na Seção 3).
  - **O que está acontecendo:** `StorybookTheme.defaults()` cria nova instância em todo `build()` quando `storybookTheme == null` (diferente de `StorybookToolPanelTheme.defaults`, que já é singleton/constante).
  - **Critério de Aceite (Como resolver):** Expor um `static const StorybookTheme defaultTheme = StorybookTheme(...)` (ou singleton `static final`) para evitar alocação em todo `build()`.
  - **Ganho esperado:** Menos pressão no GC e comparação por identidade mais rápida em `StorybookThemeScope.updateShouldNotify`.

---

## 3. Auditoria de Banco de Dados e Índices

> **Escopo real do repositório:** O `storybook_ds` é um pacote Flutter de Design System/Storybook (e seu app `example/` publicado estaticamente no Firebase Hosting via `firebase.json`). **Não há banco de dados remoto ou relacional configurado neste repositório** (sem Cloud Firestore, Realtime Database, SQLite/Drift, Hive ou arquivos `firestore.indexes.json`). A única camada de persistência presente é o armazenamento local de preferências do `DevicePreview` (`lib/src/device_preview/storage/`).

- **Queries / operações de persistência críticas identificadas:**
  1. **Duplo debounce (1000ms totais) e múltiplas chamadas a `SharedPreferences.getInstance()`**
     - **Onde está:** `lib/src/device_preview/state/store.dart` (L62, L178–183) + `lib/src/device_preview/storage/preferences/preferences_io.dart` (L24, L41–48) + `lib/src/device_preview/storage/file/file_io.dart` (L37–43).
     - **Problema:** `DevicePreviewStore._debouncedSave` já espera 500ms via `Timer`, e ao chamar `storage.save(data)`, a classe de storage aguarda **outros 500ms** (`Future.delayed`). Além disso, `PreferencesDevicePreviewStorage` invoca `SharedPreferences.getInstance()` a cada leitura/gravação sem manter referência em cache e executa `jsonEncode`/`jsonDecode` na isolate principal.
     - **Solução recomendada:** Remover o `Future.delayed` redundante das implementações de `DevicePreviewStorage` (deixando o debounce unificado no `DevicePreviewStore`) e cachear a instância `Future<SharedPreferences>` na classe `PreferencesDevicePreviewStorage`.
  2. **Chave `preferenceKey` ignorada na Web e uso de `dart:html` depreciado**
     - **Onde está:** `lib/src/device_preview/storage/preferences/preferences_web.dart` (L5, L26 e L45).
     - **Problema:** `load()` e `_save()` usam `defaultPreferencesKey` hardcoded em vez de `this.preferenceKey` (causando colisão se múltiplos previews usarem chaves distintas) e dependem de `dart:html` (depreciado no Dart 3 / incompatível com compilação Wasm).
     - **Solução recomendada:** Usar `this.preferenceKey` e migrar para `shared_preferences` unificado (que já suporta Web/Wasm nativamente na versão `^2.5.0` declarada no `pubspec.yaml`) ou `package:web`.
- **Índices recomendados:**
  - **Não aplicável no estado atual do repositório** (inexistem coleções Firestore ou tabelas SQL).
  - **Recomendação preventiva:** Caso o app consumidor do `storybook_ds` passe a carregar catálogo de stories ou presets a partir de Firestore/SQLite, adicionar paginação obrigatória (`limit`) e versionar `firestore.indexes.json` para qualquer filtro composto (`where` + `orderBy`).

---

## 4. Plano de Ataque Sugerido (Ordem de Execução)

1. **Sprint/Etapa 1 (Quick Wins — 1 a 2 dias):**
   - Corrigir `context.select` dentro de `firstWhere` em `SystemSection` (`system.dart`).
   - Remover rebuilds duplicados na troca de construtor (`storybook.dart` + `content_widget.dart` + guarda em `StoryBookComponentController`).
   - Cachear `ThemeData` em `device_preview/views/theme.dart` e `StorybookTheme.defaults()`.
   - Remover `addPostFrameCallback` ocioso em `DevicePreviewLargeLayout` e `LayoutBuilder` ocioso em `AttributesThemeWidget`.
   - Trocar `MediaQuery.of` por `MediaQuery.sizeOf`/`viewInsetsOf` em `Storybook.build`.
   - Corrigir `dispose()` faltantes (`Storybook`, `DevicePreviewStore`, `screenshot` `ui.Image`, `custom_device.dart`, `DSDropdownButton`, `DSDropdownContainer`) e `listen: false` em `showToolbar`/`hideToolbar`.
2. **Sprint/Etapa 2 (Refatoração de Estado, Rebuilds e Listas — 3 a 5 dias):**
   - Desacoplar `ValueListenableBuilder` no `Storybook` para reconstruir apenas o preview do componente e o `_StoryCodeView` (mantendo `DevicePreview` e painéis laterais estáveis).
   - Filtrar notificações do `AttributeChangeBus` por nome do atributo em `AttributeVariant` e adicionar debounce em `ItemAttributeString`.
   - Mover `_persistRatios` do `TrResizable` para o fim do arraste (ou atualização silenciosa na store).
   - Virtualizar `LocalePicker` e `_PlatformModelPicker` com `ListView.builder`, corrigir o `context.select` que retorna nova lista em `_PlatformModelPicker`, e eliminar o scroll aninhado de `ContentWidget`/`AttributesVariantWidget` usando `SliverList.builder`.
   - Consolidar os 10 `context.select` de `_buildPreview`/`_mediaQuery` no `Selector` único, indexar `devices` em `Map` e remover `Navigator`s duplicados/ocultos.
3. **Sprint/Etapa 3 (Persistência Local, GPU e Polimento — 1 a 2 dias):**
   - Remover o duplo debounce em `DevicePreviewStorage`, cachear `SharedPreferences` e unificar a implementação Web removendo `dart:html` (corrigindo o bug de `preferenceKey`).
   - Substituir `Opacity` em ícones/controles por alpha direto na cor ou desabilitação nativa.
   - Remover `shrinkWrap: true` do `DSDropdownButton` e adicionar `cacheHeight` no `Image.network` de `example/lib/custom_card.dart`.
   - Validar ganhos com Flutter DevTools (Frame Chart / Rebuild Stats) comparando antes e depois em um story com 15+ atributos e redimensionamento ativo de painéis.
