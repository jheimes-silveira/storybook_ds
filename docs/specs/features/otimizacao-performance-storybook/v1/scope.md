# SCOPE -- Otimização de Performance e Fluidez do Storybook

> **Variante**: mobile
> **Plataformas**: iOS+Android (e Web/Desktop via Flutter)
> **Stack**: Flutter

## 1. O que está incluído
- [x] **Etapa 1 — Quick Wins (rebuilds críticos, seletores e vazamentos de recursos):**
  - Corrigir `context.select` dentro de `locales.firstWhere(...)` em `SystemSection`.
  - Eliminar a cascata de 4 rebuilds ao selecionar um construtor (`Storybook`, `StoryBookComponentController` e `Builders`).
  - Cachear `ThemeData` em `ThemeBackgroundExtension.asThemeData()` e `ThemeToolbarExtension.asThemeData()`.
  - Remover o `addPostFrameCallback` redundante de `DevicePreviewLargeLayoutState.initState` (convertendo para `StatelessWidget`) e o `LayoutBuilder` ocioso de `AttributesThemeWidget`.
  - Substituir `MediaQuery.of(context)` por `MediaQuery.sizeOf(context)` e `MediaQuery.viewInsetsOf(context)` em `Storybook.build`.
  - Corrigir vazamentos de recursos sem `dispose()`/`remove()`: `internalController` em `Storybook`, `_saveDebounceTimer` em `DevicePreviewStore`, `ui.Image` em `DevicePreview.screenshot`, `TextEditingController` no diálogo de `custom_device.dart`, `_controller` em `DSDropdownButton` e `_floatingDropdown` (`OverlayEntry`) em `DSDropdownContainer`.
  - Corrigir `Provider.of<DevicePreviewStore>(context, listen: false)` em `DevicePreview.showToolbar`/`hideToolbar` e eliminar `context.select` duplicado em `_ToolPanel`.
- [x] **Etapa 2 — Refatoração Estrutural de Estado, Rebuilds e Listas:**
  - Isolar o `ValueListenableBuilder<StoryBookComponentProperties>` em `Storybook.build` para reconstruir apenas o componente em exibição (`buildComponentWidget`) e `_StoryCodeView`, preservando `DevicePreview` e os painéis laterais estáveis.
  - Filtrar notificações do `AttributeChangeBus` por nome do atributo alterado (de forma aditiva e 100% retrocompatível com ADR-0002) para que `AttributeVariant` só reconstrua quando o atributo correspondente (ou filho direto) mudar.
  - Adicionar debounce na digitação em `ItemAttributeString` com cancelamento em `dispose()`.
  - Eliminar o flood de `notifyListeners()` em 60–120Hz durante o redimensionamento de painéis em `TrResizable` / `DevicePreview._persistRatios` (persistência ao fim do arraste e/ou atualização silenciosa na store).
  - Virtualizar `LocalePicker` (com normalização do filtro fora do loop e `ListView.builder` + `itemExtent`) e `_PlatformModelPicker` (corrigindo `context.select` para selecionar referência estável de `store.devices` e usando `ListView.builder`).
  - Eliminar scroll aninhado em `ContentWidget`/`AttributesVariantWidget` e memoizar `_extractUniqueBuilders` e a geração de código em `_StoryCodeView`.
  - Consolidar os 10 `context.select` de `_buildPreview`/`_mediaQuery` no `Selector` único de `_PreviewModel`, indexar `devices` por mapa em `DevicePreviewStore` e remover `Navigator`s duplicados (`DevicePreviewLargeLayout`) e o `Navigator` oculto em modo desktop (`!isSmall`).
- [x] **Etapa 3 — Persistência Local, GPU e Polimento:**
  - Eliminar o duplo debounce (500ms + 500ms) removendo o `Future.delayed` redundante das implementações de `DevicePreviewStorage` e cachear `Future<SharedPreferences>` em `PreferencesDevicePreviewStorage`.
  - Unificar `preferences_web.dart` para respeitar `this.preferenceKey` e usar `shared_preferences` (`^2.5.0`) sem depender de `dart:html` depreciado (em conformidade com ADR-0004).
  - Substituir `Opacity` em ícones/controles por alpha direto na cor ou desabilitação nativa (`onChanged: null`) nos painéis (`accessibility.dart`, `device.dart`, `attribute_variant.dart`, `item_attribute_number.dart`, `custom_card.dart`).
  - Remover `shrinkWrap: true` do `DSDropdownButton` (e o `SingleChildScrollView` redundante em `DSDropdownContainer`).
  - Adicionar `cacheHeight` no `Image.network` de `example/lib/custom_card.dart`.

---

## 2. O que está fora do escopo
- [ ] Alterações que quebrem assinaturas públicas em `lib/storybook_ds.dart` (construtores, getters, métodos e classes exportadas permanecem 100% compatíveis).
- [ ] Alterações visuais ou de UX (layout, cores, tipografia, textos ou novos fluxos de interação).
- [ ] Adição de novas dependências externas no `pubspec.yaml`.
- [ ] Alterações no gerador de código (`builder/` / `@StorybookModel`).
- [ ] Integração com banco de dados remoto (Firestore/SQLite), inexistente neste pacote.

---

## 3. Definições Técnicas

### 3.1 Visão em Árvore

```
lib/
├── ds/
│   ├── dropdown/
│   │   ├── ds_dropdown_button.dart                                          [M]
│   │   └── ds_dropdown_container.dart                                       [M]
│   └── resizable/
│       └── tr_resizable.dart                                                [M]
└── src/
    ├── device_preview/
    │   ├── device_preview.dart                                              [M]
    │   ├── state/
    │   │   └── store.dart                                                   [M]
    │   ├── storage/
    │   │   ├── file/
    │   │   │   └── file_io.dart                                             [M]
    │   │   └── preferences/
    │   │       ├── preferences_io.dart                                      [M]
    │   │       └── preferences_web.dart                                     [M]
    │   └── views/
    │       ├── large.dart                                                   [M]
    │       ├── theme.dart                                                   [M]
    │       └── tool_panel/
    │           ├── tool_panel.dart                                          [M]
    │           └── sections/
    │               ├── accessibility.dart                                   [M]
    │               ├── device.dart                                          [M]
    │               ├── system.dart                                          [M]
    │               └── subsections/
    │                   ├── custom_device.dart                               [M]
    │                   ├── device_model.dart                                [M]
    │                   └── locale.dart                                      [M]
    └── widgets/
        ├── attributes_theme_widget.dart                                     [M]
        ├── content_widget.dart                                              [M]
        ├── attributes_variant/
        │   ├── attribute_variant.dart                                       [M]
        │   ├── attributes_variant_widget.dart                               [M]
        │   ├── item_attribute_number.dart                                   [M]
        │   ├── item_attribute_string.dart                                   [M]
        │   └── strategies/
        │       └── attribute_change_bus.dart                                [M]
        └── storybook/
            ├── storybook.dart                                               [M]
            └── storybook_component/
                └── storybook_component.dart                                 [M]
example/
└── lib/
    └── custom_card.dart                                                     [M]
test/
└── src/
    ├── device_preview/
    │   ├── store_test.dart                                                  [M]
    │   └── storage_test.dart                                                [M]
    ├── ds/
    │   ├── dropdown_test.dart                                               [M]
    │   └── resizable_test.dart                                              [M]
    └── widgets/
        ├── strategies/
        │   └── attribute_change_bus_test.dart                               [M]
        └── realtime_reactivity_test.dart                                    [M]
```

Legenda: `[N]` Novo &nbsp; `[M]` Modificado &nbsp; `[R]` Referência

### 3.2 Arquivos Envolvidos

| Arquivo | Ação | Descrição |
|---------|------|-----------|
| `lib/src/widgets/storybook/storybook.dart` | modificar | Isolar `ValueListenableBuilder` no preview/code view; eliminar `notifyListeners` duplicado em `onSelectedConstructor`; usar `MediaQuery.sizeOf`/`viewInsetsOf`; descartar `internalController` quando owned; memoizar snippet de `_StoryCodeView`. |
| `lib/src/widgets/storybook/storybook_component/storybook_component.dart` | modificar | Adicionar guarda de igualdade em `selectedConstructor` setter e suporte a atualização atômica sem duplicar notificações. |
| `lib/src/widgets/content_widget.dart` | modificar | Remover `SingleChildScrollView` redundante quando em sliver; memoizar `_extractUniqueBuilders`; evitar disparo duplicado em `_BuildersState._handleConstructorTap`. |
| `lib/src/widgets/attributes_variant/attributes_variant_widget.dart` | modificar | Suportar renderização eficiente sem scroll aninhado (evitando `Column` pesada eagerly built) preservando API atual. |
| `lib/src/widgets/attributes_variant/attribute_variant.dart` | modificar | Filtrar `_onChangeBusNotify` pelo atributo alterado (e filhos de objeto aninhado); trocar `Opacity` em `_BoolToggle` por estado nativo/alpha. |
| `lib/src/widgets/attributes_variant/strategies/attribute_change_bus.dart` | modificar | Expor `lastChangedAttributeName` (aditivo, retrocompatível com ADR-0002) para permitir filtro por atributo nos listeners. |
| `lib/src/widgets/attributes_variant/item_attribute_string.dart` | modificar | Adicionar debounce (150ms) na digitação em `_handleTextChange` com cancelamento em `dispose()`. |
| `lib/src/widgets/attributes_variant/item_attribute_number.dart` | modificar | Remover `Opacity` widget substituindo por desabilitação nativa do `Slider` (`onChanged: null`). |
| `lib/src/widgets/attributes_theme_widget.dart` | modificar | Remover `LayoutBuilder` ocioso. |
| `lib/src/device_preview/device_preview.dart` | modificar | Consolidar `context.select` de `_mediaQuery` no `_PreviewModel`; persistir ratios apenas ao fim do arraste / silent update; condicionar `Navigator` de popover a `if (isSmall)`; dar `image.dispose()` em `screenshot()`; adicionar `listen: false` em `showToolbar`/`hideToolbar`. |
| `lib/src/device_preview/state/store.dart` | modificar | Sobrescrever `dispose()` cancelando `_saveDebounceTimer`; indexar `devices` em `Map<String, DeviceInfo>` para busca O(1) em `deviceInfo`; adicionar `updatePanelRatiosSilent(...)`. |
| `lib/src/device_preview/views/theme.dart` | modificar | Cachear `ThemeData` em campos `static final` em `ThemeBackgroundExtension` e `ThemeToolbarExtension`. |
| `lib/src/device_preview/views/large.dart` | modificar | Remover `addPostFrameCallback` redundante (converter em `StatelessWidget`) e eliminar o `Navigator` duplicado (mantendo o de `ToolPanel`). |
| `lib/src/device_preview/views/tool_panel/tool_panel.dart` | modificar | Eliminar chamada duplicada de `context.select` em `_ToolPanel._getLeading`. |
| `lib/src/device_preview/views/tool_panel/sections/system.dart` | modificar | Mover `context.select((s) => s.data.locale)` para fora de `locales.firstWhere(...)`. |
| `lib/src/device_preview/views/tool_panel/sections/accessibility.dart` | modificar | Substituir `Opacity` em `Icon` por `color` com alpha. |
| `lib/src/device_preview/views/tool_panel/sections/device.dart` | modificar | Substituir `Opacity` em `Icon` por `color` com alpha. |
| `lib/src/device_preview/views/tool_panel/sections/subsections/locale.dart` | modificar | Normalizar `filter` fora do `.where()`, cachear lista filtrada e migrar para `ListView.builder` com `itemExtent`. |
| `lib/src/device_preview/views/tool_panel/sections/subsections/device_model.dart` | modificar | Corrigir `context.select` em `_PlatformModelPicker` para selecionar `store.devices` (referência estável) e migrar para `ListView.builder`. |
| `lib/src/device_preview/views/tool_panel/sections/subsections/custom_device.dart` | modificar | Extrair diálogo para `StatefulWidget` com `dispose()` do `TextEditingController`. |
| `lib/src/device_preview/storage/preferences/preferences_io.dart` | modificar | Remover `Future.delayed(500ms)` redundante e cachear `Future<SharedPreferences>`. |
| `lib/src/device_preview/storage/preferences/preferences_web.dart` | modificar | Usar `this.preferenceKey` e migrar de `dart:html` para `shared_preferences` (`^2.5.0`) sem delay redundante. |
| `lib/src/device_preview/storage/file/file_io.dart` | modificar | Remover `Future.delayed(500ms)` redundante (debounce já centralizado na store). |
| `lib/ds/resizable/tr_resizable.dart` | modificar | Adicionar callback opcional `onResizeEnd` acionado em `onHorizontalDragEnd`/`onVerticalDragEnd` e teclado. |
| `lib/ds/dropdown/ds_dropdown_button.dart` | modificar | Descartar `_controller` quando owned em `dispose()` e remover `shrinkWrap: true` do `ListView.builder`. |
| `lib/ds/dropdown/ds_dropdown_container.dart` | modificar | Remover `_floatingDropdown` em `dispose()` (guardando `mounted` no `.then`) e remover `SingleChildScrollView` redundante em torno de `widget.child`. |
| `example/lib/custom_card.dart` | modificar | Adicionar `cacheHeight` em `Image.network` e avaliar substituição segura de `Opacity` no card desabilitado. |
| `test/src/**` | modificar | Cobrir novas garantias de performance/ciclo de vida (filtro no bus, dispose de recursos, debounce, `onResizeEnd`, storage sem duplo delay, zero regressão na suíte existente). |

> **Legenda de Ações:** `criar` | `modificar` | `remover`

### 3.3 Telas / Componentes

- **Design de referência**: — (otimização puramente estrutural e de performance, sem alteração visual; preservando 100% do visual atual)

| Tela / Componente | Rota | Tipo (page/widget/sheet) | Descrição |
|-------------------|------|--------------------------|-----------|
| `Storybook` / `_StoryPreview` / `_StoryCodeView` | — | widget | Isolamento de `ValueListenableBuilder`, `MediaQuery.sizeOf`/`viewInsetsOf`, memoização do código gerado e dispose do controller interno. |
| `ContentWidget` / `Builders` / `AttributesVariantWidget` / `AttributeVariant` | — | widget | Remoção de scroll aninhado, memoização de builders, filtro por atributo no `AttributeChangeBus`, debounce em `ItemAttributeString` e eliminação de rebuilds em cascata. |
| `DevicePreview` / `DevicePreviewLargeLayout` / `ToolPanel` | — | widget | Consolidação de seletores no `_PreviewModel`, remoção de `Navigator`s duplicados/ocultos, cache de `ThemeData`, `image.dispose()` e persistência de ratios ao fim do arraste. |
| `LocalePicker` / `DeviceModelPicker` / `SystemSection` / `AccessibilitySection` / `DeviceSection` | — | page / widget | Virtualização com `ListView.builder`, correção de `context.select` em loop e retornando nova lista, `dispose()` do diálogo de custom device e remoção de `Opacity` em ícones. |
| `TrResizable` / `DSDropdownButton` / `DSDropdownContainer` | — | widget (interno `lib/ds/`) | Callback `onResizeEnd`, remoção de `shrinkWrap: true`, `dispose()` de controller e remoção segura de `OverlayEntry`. |

### 3.4 Estado / Store

| Store / BLoC | Solução (BLoC/Riverpod/Provider/Redux) | Estado | Persistência |
|--------------|-----------------------------------------|--------|--------------|
| `DevicePreviewStore` | `Provider` (`^6.1.2` — conforme ADR-0003) | `DevicePreviewState` (`notInitialized`, `initializing`, `initialized`) + índice `Map<String, DeviceInfo>` interno + `updatePanelRatiosSilent` + `dispose()` cancelando `_saveDebounceTimer` | `DevicePreviewStorage` (`shared_preferences` `^2.5.0` unificado em IO/Web e `File` em IO; debounce único de 500ms na store) |
| `StoryBookComponentController` | `ValueNotifier<StoryBookComponentProperties>` | `attributes`, `selectedConstructor` (com guarda de igualdade no setter) | Em memória (ciclo de vida do `Storybook` / `StoryBookComponent`) |
| `AttributeChangeBus` | `ChangeNotifier` (exportado — conforme ADR-0002) | `_changedNames` + `lastChangedAttributeName` para filtro seletivo em `AttributeVariant` | Em memória (por instância de `Storybook`) |

### 3.5 Integração com APIs (consumo)

N/A — o pacote `storybook_ds` não consome APIs HTTP/REST/GraphQL. Apenas o app de exemplo (`example/lib/custom_card.dart`) carrega uma imagem estática de placeholder via `Image.network`, onde será adicionado `cacheHeight`.

### 3.6 Integração com Hardware

N/A — o pacote não acessa câmera, GPS, biometria, sensores ou recursos nativos de hardware.

### 3.7 Sincronização (offline-first)

- **Banco local**: N/A — não há banco relacional/NoSQL local; apenas preferências leves de visualização via `shared_preferences` (`^2.5.0`) / `File` (`lib/src/device_preview/storage/`).
- **Estratégia**: Persistência local debounced (único debounce de 500ms no `DevicePreviewStore._debouncedSave`, eliminando o segundo delay de 500ms nos adapters de storage).
- **Resolução de conflitos**: N/A — escrita local de único usuário (`last-write-wins` no chave-valor local).
- **Versionamento de schema local**: Chave configurável `preferenceKey` (padrão `device_preview.settings`), agora respeitada também na Web.

### 3.8 i18n / a11y

- **Idiomas**: Preservados os ~560+ locales simulados em `defaultAvailableLocales` (`LocalePicker`), agora virtualizados com `ListView.builder`.
- **Solução i18n**: `flutter_localizations` já presente no `pubspec.yaml`.
- **Padrão a11y**: Preservar integralmente `Semantics`, `FocusNode`, atalhos de teclado e labels acessíveis em `TrResizable`, `Tooltip`s e switches de acessibilidade.
- **Considerações**: Ao remover `Opacity` de `Switch`/`Slider` (`_BoolToggle`, `ItemAttributeNumber`), garantir que o estado desabilitado continue sendo anunciado corretamente para leitores de tela (`onChanged: null` + `Tooltip`).

### 3.9 Feature Flags

N/A — otimizações de performance aplicadas diretamente sem necessidade de feature flags.

### 3.10 Dependências de Pacotes

| Pacote | Versão | Plataforma (iOS/Android/Cross) | Motivo |
|--------|--------|--------------------------------|--------|
| `provider` | `^6.1.2` (já existente) | Cross | Gerenciamento de estado interno do `DevicePreviewStore` (ADR-0003). |
| `device_frame` | `^1.4.0` (já existente) | Cross | Renderização das molduras de dispositivo (ADR-0004). |
| `shared_preferences` | `^2.5.0` (já existente) | Cross (IO + Web) | Persistência unificada de preferências, eliminando dependência de `dart:html` na Web (ADR-0004). |

*(Nenhuma nova dependência será adicionada ao `pubspec.yaml`.)*

### 3.11 Conformidade Literal com ADRs
- **ADR-0002** (*"Adotamos o padrão Strategy com registro extensível via `AttributeEditorStrategy`, `AttributeEditorRegistry` e `AttributeChangeBus`, todos exportados na API pública (`lib/storybook_ds.dart`)"*): a adição de `lastChangedAttributeName` em `AttributeChangeBus` é estritamente aditiva e preserva integralmente `notifyChanged`, `hasChanges`, `clear` e todas as estratégias exportadas.
- **ADR-0003** (*"Adotamos `provider` (`^6.1.2`) para o gerenciamento de estado interno do pacote e isolamos a estilização do shell por meio de `StorybookTheme`, `StorybookThemeScope` e `StorybookToolbarColors` (`lib/src/theme/`)"*): todas as otimizações de estado mantêm `provider` (`Selector`/`context.select`/`context.read`) e o escopo isolado em `lib/src/theme/`.
- **ADR-0004** (*"Mantemos os componentes internos de UI do shell isolados em `lib/ds/` (não exportados em `lib/storybook_ds.dart`) e delegamos a renderização de molduras de dispositivos ao pacote leve `device_frame` (`^1.4.0`), com persistência de preferências de visualização via `shared_preferences` (`^2.5.0`)"*): `TrResizable` e `DSDropdown*` permanecem privados em `lib/ds/` e a persistência Web passa a utilizar `shared_preferences` (`^2.5.0`) em alinhamento literal com a ADR.

---

## 4. Critérios de Aceite (técnicos)
- [ ] Ao editar um atributo em `ItemAttributeString`, `ItemAttributeNumber`, `_BoolToggle` ou `ItemAttributeDefault`, apenas o `AttributeVariant` afetado, o componente em exibição (`buildComponentWidget`) e `_StoryCodeView` são reconstruídos — `DevicePreview` e os demais `AttributeVariant` não sofrem rebuild desnecessário.
- [ ] A troca de construtor em `Builders` dispara no máximo 1 notificação efetiva em `StoryBookComponentController` (em vez de 4 rebuilds em cascata).
- [ ] O arraste da divisória em `TrResizable` não dispara `DevicePreviewStore.notifyListeners()` a cada frame; a persistência de ratios ocorre ao término do arraste (ou de forma silenciosa na store).
- [ ] `LocalePicker` e `_PlatformModelPicker` utilizam `ListView.builder` e não reconstroem nem reordenam itens em mudanças não relacionadas da `DevicePreviewStore`.
- [ ] `SystemSection.build` chama `context.select` fora de qualquer loop (`firstWhere`).
- [ ] `ThemeBackgroundExtension.asThemeData()` e `ThemeToolbarExtension.asThemeData()` retornam instâncias cacheadas (mesma referência entre builds).
- [ ] Nenhum recurso vaza no unmount ou após uso: `Storybook.internalController`, `DevicePreviewStore._saveDebounceTimer`, `ui.Image` em `screenshot()`, `TextEditingController` em `custom_device.dart`, `DSDropdownButton._controller` e `DSDropdownContainer._floatingDropdown` possuem `dispose()`/`remove()` verificados.
- [ ] `DevicePreviewStorage` não aplica delay duplicado de 500ms (debounce único de 500ms na store) e `PreferencesDevicePreviewStorage` na Web respeita `preferenceKey` sem `dart:html`.
- [ ] `flutter analyze` passa sem novos warnings/erros e `flutter test` passa integralmente (100% dos testes existentes + novos testes de regressão de performance/ciclo de vida).
- [ ] 100% de compatibilidade retroativa com a API pública exportada em `lib/storybook_ds.dart`.

---

## 5. Observações

### ADRs Aplicáveis nesta Feature
| ADR | Título | Classificação | Aplicação no SCOPE |
|-----|--------|---------------|--------------------|
| `0001` | Code generation reflection-free com `@StorybookModel` e `storybook_ds_builder` | **N/A** | Não toca `builder/` nem geração de código. |
| `0002` | Padrão Strategy e Registry extensível para editores de atributos | **APLICÁVEL** | Evolução aditiva em `AttributeChangeBus` (`lastChangedAttributeName`) mantendo contratos públicos em `lib/storybook_ds.dart`. |
| `0003` | Estado interno com Provider e escopo de tema isolado (`StorybookThemeScope`) | **APLICÁVEL** | Otimização de `Selector`/`context.select` em `DevicePreviewStore` e preservação do tema isolado em `lib/src/theme/`. |
| `0004` | Mini Design System interno isolado em `lib/ds/` e preview via `device_frame` | **APLICÁVEL** | Refatoração interna em `lib/ds/resizable/` e `lib/ds/dropdown/` sem exportar em `lib/storybook_ds.dart`; unificação de persistência Web em `shared_preferences`. |

### Pontos de Atenção
- **Compatibilidade com testes de reatividade existentes:** `test/src/widgets/realtime_reactivity_test.dart`, `all_attributes_reactivity_test.dart` e `attributes_theme_reactivity_test.dart` testam atualização síncrona/imediata após digitação ou toggle; o debounce em `ItemAttributeString` deve ser verificado contra esses testes (ex.: usar `pump(Duration(milliseconds: 200))` ou permitir configuração/flush imediato em `onSubmitted` e tap de chips).
- **Remoção de `SingleChildScrollView` em `ContentWidget`:** verificar testes unitários que montam `ContentWidget` isoladamente (ex.: `test/src/widgets/content_widget_test.dart`) para não introduzir erro de overflow vertical quando renderizado fora de um `CustomScrollView`.
- **Diferenças Web / IO / Desktop:** ao unificar `preferences_web.dart` com `shared_preferences`, garantir que `SharedPreferences.setMockInitialValues({})` funcione nos testes existentes em `test/src/device_preview/storage_test.dart`.

### Candidatos a ADR
- **Candidato a ADR parcial (3/5 — tag `performance`, `state-management`):** *Isolamento de rebuilds por filtro no `AttributeChangeBus` e atualização silenciosa de layout na `DevicePreviewStore`*. Passa em C2 (tag-alvo), C4 (surpreendente sem contexto — atualização silenciosa sem `notifyListeners`) e C5 (trade-off real vs imutabilidade completa de `AttributeModel`, que quebraria API pública); falha em C1 (transversalidade ampla) e C3 (custo de reversão alto). Não requer criação obrigatória de ADR neste momento.
