# SCOPE -- MiniSpec (Mobile)

> **Variante**: mobile
> **Plataformas**: Cross-platform Flutter (Web, Desktop, iOS, Android)
> **Stack**: Flutter / Dart

## 1. O que está incluído
- [x] Integração do componente interno `TrResizable` (`lib/ds/resizable/`) no layout de telas largas (`>= 700px`) do `DevicePreview`, tornando ambos os painéis laterais (esquerdo de atributos e direito de ferramentas do Device Preview) redimensionáveis ao redor do preview central.
- [x] Proporções iniciais derivadas das larguras atuais dos painéis (`400px` esquerda e `320px` direita), com mínimos funcionais de segurança nos três blocos (`200px` esquerda, `240px` centro, `200px` direita por padrão) e máximo livre conforme a tela permitir no modo padrão.
- [x] Suporte a duplo clique na divisória (`onHandleDoubleTap`) em `TrResizable` para restaurar as proporções padrão apenas dos painéis atualmente visíveis, preservando eventual painel recolhido no estado colapsado.
- [x] Suporte a limites máximos opcionais (`maxExtents`) e atualização programática de proporções (`setRatios`) em `TrResizable` / `TrResizableController`.
- [x] Convivência responsiva entre redimensionamento e colapsar/expandir painéis laterais (faixa colapsada de `64px` preservada; reabertura restaura a última proporção salva).
- [x] Adaptação responsiva de `DevicePreviewLargeLayout`, `ToolPanel` e `ContentWidget` à largura dinâmica recebida do `TrResizable` (sem overflow no mínimo funcional) e preservação integral do `DevicePreviewSmallLayout` abaixo de `700px`.
- [x] Persistência em cache das proporções ajustadas (`leftPanelRatio`, `rightPanelRatio`) em `DevicePreviewData` via `DevicePreviewStorage` (`shared_preferences`, com debounce existente de `500ms` e fallback em memória quando `DevicePreviewStorage.none()`).
- [x] Novo model público `StorybookPanelsConfig` exportado em `lib/storybook_ds.dart` e exposto em `Storybook<T>` (`panelsConfig`), contendo `fullScreen` (`bool`, default `true`) e configurações programáticas de proporções iniciais e limites mínimos/máximos (aplicados quando `fullScreen == false`, respeitando cache dentro dos limites configurados).
- [x] Atualização do `README.md` documentando o uso de `panelsConfig` / `StorybookPanelsConfig` e a flag `fullScreen`.
- [x] Suíte de testes unitários e de widget cobrindo `TrResizable` (duplo clique, `maxExtents`, `setRatios`), `StorybookPanelsConfig`, serialização em `DevicePreviewData` e integração completa no `DevicePreview`.

---

## 2. O que está fora do escopo
- [ ] Recolhimento automático por arraste abaixo do mínimo (snap-to-collapse) — adiado para v2.
- [ ] Redimensionamento sem limite mínimo (arrastar painel até `0px`).
- [ ] Redesenho do layout compacto para telas estreitas (`< 700px` / `DevicePreviewSmallLayout`).
- [ ] Exportação pública dos widgets internos de `lib/ds/resizable/` em `lib/storybook_ds.dart` (mantidos internos conforme ADR-0004).
- [ ] Redimensionamento do container externo do Storybook inteiro ou redimensionamento vertical da área de snippet de código (`_StoryCodeView`).

---

## 3. Definições Técnicas

### Conformidade com ADRs
- **ADR-0003** (`Estado interno com Provider e escopo de tema isolado`): o estado das proporções persistidas trafega pelo `DevicePreviewStore` existente via `Provider`, e o estilo visual das divisórias do `TrResizable` respeita o tema isolado do shell/toolbar sem vazar o `ThemeData` do componente em teste.
- **ADR-0004** (`Mini Design System interno isolado em lib/ds/ e preview via device_frame`): `lib/ds/resizable/` permanece interno e não exportado em `lib/storybook_ds.dart`; apenas o model de configuração `StorybookPanelsConfig` é adicionado à API pública em `lib/src/models/`; a persistência reutiliza `DevicePreviewStorage` (`shared_preferences`).

### 3.1 Visão em Árvore

```
storybook_ds/
├── README.md                                                     [M]
├── lib/
│   ├── storybook_ds.dart                                         [M]
│   ├── ds/
│   │   └── resizable/
│   │       ├── tr_resizable.dart                                 [M]
│   │       ├── tr_resizable_controller.dart                      [M]
│   │       └── tr_resizable_style.dart                           [R]
│   └── src/
│       ├── models/
│       │   └── storybook_panels_config.dart                      [N]
│       ├── device_preview/
│       │   ├── device_preview.dart                               [M]
│       │   ├── state/
│       │   │   ├── state.dart                                    [M]
│       │   │   └── store.dart                                    [R]
│       │   └── views/
│       │       ├── large.dart                                    [M]
│       │       ├── small.dart                                    [R]
│       │       └── tool_panel/
│       │           └── tool_panel.dart                           [M]
│       └── widgets/
│           ├── content_widget.dart                               [M]
│           └── storybook/
│               └── storybook.dart                                [M]
└── test/
    └── src/
        ├── ds/
        │   └── resizable_test.dart                               [N]
        ├── models/
        │   └── storybook_panels_config_test.dart                 [N]
        └── device_preview/
            ├── state_test.dart                                   [M]
            └── resizable_panels_test.dart                        [N]
```

Legenda: `[N]` Novo &nbsp; `[M]` Modificado &nbsp; `[R]` Referência

### 3.2 Arquivos Envolvidos

| Arquivo | Ação | Descrição |
|---------|------|-----------|
| `lib/src/models/storybook_panels_config.dart` | criar | Novo model público imutável `StorybookPanelsConfig` com `fullScreen` (default `true`), proporções iniciais e limites mínimos/máximos dos painéis. |
| `lib/storybook_ds.dart` | modificar | Exportar `src/models/storybook_panels_config.dart` na API pública (mantendo `lib/ds/resizable/` interno). |
| `lib/ds/resizable/tr_resizable_controller.dart` | modificar | Adicionar suporte opcional a `maxExtents` e método `setRatios(List<double>)` com normalização e clamping. |
| `lib/ds/resizable/tr_resizable.dart` | modificar | Adicionar `onHandleDoubleTap` (`void Function(int index)?`) no `GestureDetector` das divisórias e repassar `maxExtents` opcional ao controller. |
| `lib/src/device_preview/state/state.dart` | modificar | Adicionar `leftPanelRatio` e `rightPanelRatio` (`double?`) em `DevicePreviewData`, `copyWith`, `toJson` e `fromJson` com back-compat. |
| `lib/src/device_preview/views/large.dart` | modificar | Remover largura fixa por `Positioned` em `DevicePreviewLargeLayout` para ocupar responsivamente as constraints recebidas do `TrResizable`. |
| `lib/src/device_preview/device_preview.dart` | modificar | Receber `panelsConfig` (`StorybookPanelsConfig?`), substituir o posicionamento fixo de telas largas (`>= 700px`) por `TrResizable` + faixas colapsadas de `64px`, integrar cache persistente, clamping com `fullScreen == false` e duplo clique para reset dos painéis visíveis. |
| `lib/src/device_preview/views/tool_panel/tool_panel.dart` | modificar | Garantir que cabeçalho e controles do `ToolPanel` não sofram overflow na largura mínima funcional (`200px`). |
| `lib/src/widgets/content_widget.dart` | modificar | Garantir que margens e filhos do painel de atributos se adaptem sem overflow na largura mínima funcional (`200px`). |
| `lib/src/widgets/storybook/storybook.dart` | modificar | Expor getter opcional `StorybookPanelsConfig? get panelsConfig => null;` em `Storybook<T>` e repassá-lo ao `DevicePreview` em `_StoryPreview`. |
| `README.md` | modificar | Documentar como configurar `panelsConfig` (`StorybookPanelsConfig`) com `fullScreen: true` (default) e `fullScreen: false` (proporções/limites). |
| `test/src/models/storybook_panels_config_test.dart` | criar | Testes unitários do model `StorybookPanelsConfig` (defaults, validações, `copyWith`, igualdade). |
| `test/src/ds/resizable_test.dart` | criar | Testes unitários e de widget para `TrResizable` e `TrResizableController` (`onHandleDoubleTap`, `maxExtents`, `setRatios`, limites). |
| `test/src/device_preview/state_test.dart` | modificar | Testes de `copyWith`, `toJson` e `fromJson` para `leftPanelRatio` e `rightPanelRatio`, incluindo retrocompatibilidade com JSON antigo. |
| `test/src/device_preview/resizable_panels_test.dart` | criar | Testes de widget integrados cobrindo arraste bilateral, mínimos/máximos, colapsar/expandir, duplo clique (apenas painéis visíveis), persistência em storage mock, `fullScreen: false` + cache e breakpoint `< 700px`. |

> **Legenda de Ações:** `criar` | `modificar` | `remover`

### 3.3 Telas / Componentes

- **Design de referência**: —

| Tela / Componente | Rota | Tipo (page/widget/sheet) | Descrição |
|-------------------|------|--------------------------|-----------|
| `DevicePreview` (`>= 700px`) | N/A (widget raiz do preview) | widget | Compõe as 3 regiões (painel esquerdo, preview central, painel direito) usando `TrResizable` horizontal para os painéis abertos e faixas fixas de `64px` com `_CollapseToggleButton` nas bordas para painéis colapsados. Quando ambos estão colapsados, renderiza o preview central diretamente entre as duas faixas de `64px`. |
| `DevicePreviewLargeLayout` | N/A | widget | Painel lateral (esquerdo ou direito) que passa a preencher a largura entregue pelo `TrResizable` em vez de fixar `Positioned(width: tools.panelWidth)`. |
| `TrResizable` | N/A (interno `lib/ds/`) | widget | Container multi-painel com divisórias arrastáveis, acessível via teclado, estendido com `onHandleDoubleTap` e `maxExtents` opcional. |
| `ContentWidget` / `ToolPanel` | N/A | widget | Conteúdos internos dos painéis esquerdo e direito ajustados para responder sem overflow até o mínimo funcional (`200px`). |
| `Storybook<T>` / `_StoryPreview` | N/A | widget | Expõe `StorybookPanelsConfig? get panelsConfig => null;` e repassa ao `DevicePreview`. |
| `DevicePreviewSmallLayout` (`< 700px`) | N/A | sheet/widget | Mantido inalterado para telas estreitas abaixo do breakpoint de `700px`. |

#### Detalhamento do Model Público (`StorybookPanelsConfig`)

```dart
class StorybookPanelsConfig {
  const StorybookPanelsConfig({
    this.fullScreen = true,
    this.leftPanelInitialRatio,
    this.rightPanelInitialRatio,
    this.leftPanelMinWidth = 200.0,
    this.centerPreviewMinWidth = 240.0,
    this.rightPanelMinWidth = 200.0,
    this.leftPanelMaxWidth,
    this.rightPanelMaxWidth,
  });
}
```

- Quando `fullScreen == true` (default): ignora `leftPanelMaxWidth`/`rightPanelMaxWidth` e proporções customizadas, usando as proporções base derivadas das larguras atuais (`400px` esquerda / `320px` direita em relação à largura disponível) com mínimos funcionais de segurança (`200px` / `240px` / `200px`) e máximo livre conforme a tela permitir.
- Quando `fullScreen == false`: aplica `leftPanelInitialRatio`/`rightPanelInitialRatio` (se informados, senão base atual), `leftPanelMinWidth`, `centerPreviewMinWidth`, `rightPanelMinWidth`, `leftPanelMaxWidth` e `rightPanelMaxWidth`. Se existir valor salvo em cache, respeita o valor do cache **clampado** dentro dos limites `[minWidth, maxWidth]` configurados (ou fallback para a proporção configurada caso inválido).

### 3.4 Estado / Store

| Store / BLoC | Solução (BLoC/Riverpod/Provider/Redux) | Estado | Persistência |
|--------------|-----------------------------------------|--------|--------------|
| `DevicePreviewStore` | `Provider` (`ChangeNotifierProvider`, ADR-0003) | `DevicePreviewData` estendido com `leftPanelRatio` (`double?`) e `rightPanelRatio` (`double?`), além dos flags já existentes `isToolbarVisibleLeft` e `isToolbarVisibleRight`. | `DevicePreviewStorage` (`shared_preferences`, debounce de `500ms` já implementado em `store.dart`; fallback em memória quando `DevicePreviewStorage.none()`). |
| `TrResizableController` | `ChangeNotifier` interno (`lib/ds/resizable/`) | `ratios` normalizados dos painéis atualmente visíveis, `minExtents` e `maxExtents` ativos. | Efêmero de UI, sincronizado com `DevicePreviewStore` ao alterar proporções ou alternar visibilidade dos painéis. |

### 3.5 Integração com APIs (consumo)

N/A — pacote de UI local sem consumo de APIs HTTP externas.

### 3.6 Integração com Hardware

N/A — não utiliza recursos nativos de hardware (câmera, GPS, biometria, etc.).

### 3.7 Sincronização (offline-first)

- **Banco local**: N/A — persistência leve de preferências via `shared_preferences` (`DevicePreviewStorage`), já existente no projeto (ADR-0004).
- **Estratégia**: escrita com debounce de `500ms` ao atualizar `DevicePreviewStore.data` e leitura única na inicialização do `DevicePreviewStore`.
- **Resolução de conflitos**: ao restaurar do cache com `fullScreen == false`, aplica clamping do valor em cache contra os limites `[minWidth, maxWidth]` do `StorybookPanelsConfig` (e contra a largura atual da janela); se fora do intervalo ou inválido, ajusta ao limite mais próximo ou recorre ao valor inicial configurado.
- **Versionamento de schema local**: retrocompatível via campos JSON opcionais (`leftPanelRatio`, `rightPanelRatio` com default `null`).

### 3.8 i18n / a11y

- **Idiomas**: pt-BR (rótulos semânticos padrão do `TrResizable`) e en-US (padrão interno do `ToolPanel`).
- **Solução i18n**: rótulos semânticos via `handleSemanticsLabelBuilder` do `TrResizable`.
- **Padrão a11y**: WCAG 2.1 AA + navegação por teclado (`ArrowLeft` / `ArrowRight` + foco visível via `TrFocusedOutline` já providos por `TrResizable`).
- **Considerações**: fornecer `handleSemanticsLabelBuilder` descritivo para cada divisória (ex.: divisor do painel esquerdo / divisor do painel direito) e preservar cursor `SystemMouseCursors.resizeLeftRight` em Web/Desktop.

### 3.9 Feature Flags

| Flag | Propósito | Default |
|------|-----------|---------|
| `StorybookPanelsConfig.fullScreen` | Define se os painéis operam em modo fluido de tela completa (`true`) ou sob as proporções e limites configurados no model (`false`). | `true` |

### 3.10 Dependências de Pacotes

Nenhuma nova dependência de pacote é necessária — reutiliza integralmente `provider` (`^6.1.2`), `device_frame` (`^1.4.0`) e `shared_preferences` (`^2.5.0`) já declarados em `pubspec.yaml`.

---

## 4. Critérios de Aceite (técnicos)
- [x] Em telas com largura `>= 700px` e ambos os painéis abertos, `DevicePreview` renderiza os 3 blocos via `TrResizable` horizontal com 2 divisórias arrastáveis e acessíveis por teclado.
- [x] Arrastar qualquer divisória redimensiona os painéis adjacentes em tempo real respeitando os mínimos funcionais (`200px` esquerda, `240px` centro, `200px` direita por padrão) e mantendo a soma normalizada das proporções igual a `1.0`.
- [x] Ao reduzir qualquer painel lateral até o mínimo funcional (`200px`), `ContentWidget` e `ToolPanel` renderizam sem `RenderFlex overflow`.
- [x] Ao colapsar um painel lateral, o espaço livre é redistribuído responsivamente entre os blocos restantes e a faixa colapsada de `64px` permanece funcional; ao reabrir, o painel retoma a última proporção ajustada.
- [x] As proporções ajustadas são persistidas em `DevicePreviewData` (`leftPanelRatio`, `rightPanelRatio`) via `DevicePreviewStorage` e restauradas após recriar o `DevicePreview` com o mesmo storage; JSON legado sem esses campos desserializa sem erro.
- [x] Duplo clique em qualquer divisória (`onHandleDoubleTap`) restaura as proporções padrão apenas dos painéis atualmente visíveis, mantendo eventual painel recolhido no estado colapsado, e atualiza o cache persistido.
- [x] Com `panelsConfig` omitido ou `StorybookPanelsConfig(fullScreen: true)`, o comportamento padrão fluido em tela inteira é mantido sem exigir configuração adicional.
- [x] Com `StorybookPanelsConfig(fullScreen: false, ...)`, as proporções iniciais e limites mínimos/máximos configurados são aplicados, e valores previamente salvos em cache são respeitados dentro desses limites (ou ajustados ao limite/padrão quando fora do intervalo).
- [x] Em telas `< 700px`, o `DevicePreviewSmallLayout` continua sendo exibido sem regressão.
- [x] `lib/ds/resizable/` permanece não exportado em `lib/storybook_ds.dart`; `StorybookPanelsConfig` está exportado em `lib/storybook_ds.dart` e documentado no `README.md`.
- [x] `flutter analyze` e `flutter test` passam sem erros nem warnings novos.

---

## 5. Observações

### ADRs Aplicáveis nesta Feature

| ID | Título | Classificação | Justificativa / Ponto do Scope |
|----|--------|---------------|--------------------------------|
| 0001 | Code generation reflection-free com `@StorybookModel` e `storybook_ds_builder` | N/A | Feature não cria nem altera classes anotadas com `@StorybookModel` nem geração de código. |
| 0002 | Padrão Strategy e Registry extensível para editores de atributos | N/A | Feature não adiciona nem altera estratégias de edição de atributos. |
| 0003 | Estado interno com Provider e escopo de tema isolado (`StorybookThemeScope`) | APLICÁVEL | Persistência e reatividade das proporções reutilizam `DevicePreviewStore` via `Provider`, e o visual das divisórias do `TrResizable` usa o tema do shell sem vazar o `ThemeData` do componente sob teste. |
| 0004 | Mini Design System interno isolado em `lib/ds/` e preview via `device_frame` | APLICÁVEL | `lib/ds/resizable/` permanece interno (não exportado em `lib/storybook_ds.dart`); apenas `StorybookPanelsConfig` entra na API pública; persistência reutiliza `shared_preferences` via `DevicePreviewStorage`. |

### Pontos de Atenção
- **Sincronização `TrResizableController` × `DevicePreviewStore`**: evitar loop de reconstrução ou chamadas excessivas ao `DevicePreviewStore` durante o arraste (atualizar `store.data` com o debounce já existente de `500ms` e só recriar/recalcular o `TrResizableController` quando o conjunto de painéis visíveis, a configuração `panelsConfig` ou a largura disponível exigirem ajuste).
- **Normalização em telas que encolhem**: se o usuário salvou proporções em uma tela larga (ex.: `1920px`) e reabre em `750px`, os `minExtents` somados (`200 + 240 + 200 = 640px`) ainda cabem em `750px`, mas `TrResizableController` já trata proporcionalmente caso a soma de mínimos exceda a largura disponível — garantir o mesmo clamping ao restaurar do cache.
- **Diferenças de plataforma**: cursor `resizeLeftRight` atua em Web/Desktop; em touch (iOS/Android tablets `>= 700px`), a área de toque `handleHitExtent` do `TrResizableStyle` garante manipulabilidade confortável.

### Candidatos a ADR
- Nenhum candidato a nova ADR identificado (decisões cobertas pelas ADRs 0003 e 0004 e pelo padrão existente de modelos públicos em `lib/src/models/`).
