# SCOPE -- MiniSpec (Mobile)

> **Variante**: mobile
> **Plataformas**: Cross-platform Flutter (Web, Desktop, iOS, Android)
> **Stack**: Flutter / Dart

## 1. O que está incluído
- [x] Novo model público de tema dedicado `StorybookToolPanelTheme` (plano) exposto como getter opcional `toolPanelTheme` em `Storybook<T>` e exportado em `lib/storybook_ds.dart`.
- [x] Cobertura do model: cor de fundo (`backgroundColor`), cores de texto (`textColor`) e ícones (`iconColor`), borda (`borderColor`/`borderWidth`/`borderRadius`), tipografia base dos textos (`textStyle`), título e estilo do título do AppBar (`appBarTitle`/`titleStyle`) e linha divisória liga/desliga com cor e espessura (`showDivider`/`dividerColor`/`dividerThickness`).
- [x] Aplicação do model aos **dois painéis laterais** (esquerdo de atributos e direito de ferramentas), via novo `StorybookToolPanelThemeScope` (mesmo padrão de `StorybookThemeScope`), lido pelo `ToolPanel` compartilhado pelas duas laterais.
- [x] Precedência explícita e documentada: campo não-nulo do `StorybookToolPanelTheme` > `StorybookTheme` (apenas fallback de título/estilo de título) > `ThemeData` base derivado de `DevicePreviewSettingsData.toolbarTheme`.
- [x] Mudança do tema padrão da janela de opções de escuro para **claro** (`DevicePreviewSettingsData.toolbarTheme` default = `light`, inclusive no fallback de `fromJson`), com correção do branch `light` de `DevicePreviewToolBarThemeData.asThemeData()` para produzir AppBar/fundo realmente claros.
- [x] Escuro preservado como escolha explícita: pelo toggle "Tools theme" da seção de Settings (já existente) e/ou por valores explícitos no `StorybookToolPanelTheme`.
- [x] Comportamento recolhível do campo de seleção de dispositivo: o item **"Model"** da seção Device passa a **expandir/recolher inline** a lista de opções ao clique (em vez de navegar para a página `DeviceModelPicker`); selecionar um dispositivo atualiza o preview e recolhe a lista. Estado do expandir/recolher é efêmero (não persistido).
- [x] Divisórias internas do painel controladas pelo model: divisória entre AppBar e conteúdo e entre seções adjacentes, exibidas quando `showDivider == true` (padrão `false`, preservando o layout atual).
- [x] Atualização do `README.md` com seção de uso do `toolPanelTheme`, exemplo mínimo e tabela "propriedade → efeito" de todas as opções do model.
- [x] Suíte de testes: unitários do model e de widget cobrindo default claro, aplicação das opções nos dois painéis, precedência, divisórias on/off e expandir/recolher inline do item "Model".

---

## 2. O que está fora do escopo
- [ ] Seguir automaticamente o brilho do app/`ThemeMode` do consumidor (A2) — adiado para v2.
- [ ] Campo `defaultMode`/toggle de estado inicial no model (A3) — adiado para v2 (claro fixo como default atende).
- [ ] Submodels granulares por subseção (AppBar / lista de dispositivos / seletor) (B3) — adiado; o model permanece plano.
- [ ] Persistir o estado aberto/fechado do seletor de dispositivo entre sessões (D3) — adiado; estado apenas em memória.
- [ ] Documento de tema em arquivo separado (E2) — descartado; documentação no `README.md`.
- [ ] Alterar/estender o `StorybookTheme` existente com os campos do painel (C1) — descartado; model dedicado.
- [ ] Mudanças em `lib/ds/` (resizable/dropdown etc.) ou exportação de widgets internos.
- [ ] Alteração do layout do `DevicePreviewSmallLayout` (`< 700px`) ou da página modal do seletor além do comportamento recolhível no item "Model".
- [ ] Novos idiomas/rótulos i18n além dos já existentes no shell.

---

## 3. Definições Técnicas

### Conformidade com ADRs
- **ADR-0003** (`Estado interno com Provider e escopo de tema isolado`): a decisão "isolamos a estilização do shell por meio de `StorybookTheme`, `StorybookThemeScope` e `StorybookToolbarColors` (`lib/src/theme/`)" é satisfeita ao manter o novo modelo e o novo escopo de tema em `lib/src/theme/` (`StorybookToolPanelTheme` + `StorybookToolPanelThemeScope`), reaproveitando `StorybookToolbarColors` como base das cores de toolbar claro/escuro e mantendo a estilização independente do `ThemeData` do componente sob teste.
- **ADR-0004** (`Mini Design System interno isolado em lib/ds/ e preview via device_frame`): a decisão "mantemos os componentes internos de UI do shell isolados em `lib/ds/` (não exportados em `lib/storybook_ds.dart`)" é preservada — nenhum widget de `lib/ds/` é alterado ou exportado; apenas o model público `StorybookToolPanelTheme` é adicionado à API pública via `lib/storybook_ds.dart`. A persistência via `shared_preferences` **não** é estendida (estado do seletor não é persistido).

### 3.1 Visão em Árvore

```
storybook_ds/
├── README.md                                                     [M]
├── lib/
│   ├── storybook_ds.dart                                         [M]
│   └── src/
│       ├── theme/
│       │   ├── storybook_tool_panel_theme.dart                   [N]
│       │   └── storybook_tool_panel_theme_scope.dart             [N]
│       ├── device_preview/
│       │   ├── state/
│       │   │   └── state.dart                                    [M]
│       │   └── views/
│       │       ├── theme.dart                                    [M]
│       │       └── tool_panel/
│       │           ├── tool_panel.dart                           [M]
│       │           └── sections/
│       │               ├── device.dart                           [M]
│       │               └── subsections/
│       │                   └── device_model.dart                 [R]
│       └── widgets/
│           └── storybook/
│               └── storybook.dart                                [M]
└── test/
    └── src/
        ├── theme/
        │   └── storybook_tool_panel_theme_test.dart              [N]
        └── device_preview/
            ├── tool_panel_theme_test.dart                        [N]
            ├── state_test.dart                                   [M]
            └── resizable_panels_test.dart                        [R]
```

Legenda: `[N]` Novo &nbsp; `[M]` Modificado &nbsp; `[R]` Referência

### 3.2 Arquivos Envolvidos

| Arquivo | Ação | Descrição |
|---------|------|-----------|
| `lib/src/theme/storybook_tool_panel_theme.dart` | criar | Novo model público imutável `StorybookToolPanelTheme` (campos planos, `defaults`, `copyWith`, `==`/`hashCode` e helper de merge sobre um `ThemeData` base). |
| `lib/src/theme/storybook_tool_panel_theme_scope.dart` | criar | `InheritedWidget` `StorybookToolPanelThemeScope` com `maybeOf`/`of`, provendo o model aos painéis (mesmo padrão de `StorybookThemeScope`). |
| `lib/storybook_ds.dart` | modificar | Exportar `src/theme/storybook_tool_panel_theme.dart` na API pública (escopo permanece interno). |
| `lib/src/widgets/storybook/storybook.dart` | modificar | Adicionar getter `StorybookToolPanelTheme? get toolPanelTheme => null;` e envolver o `DevicePreview` com `StorybookToolPanelThemeScope(theme: toolPanelTheme ?? StorybookToolPanelTheme.defaults, ...)`. |
| `lib/src/device_preview/state/state.dart` | modificar | Alterar default de `DevicePreviewSettingsData.toolbarTheme` de `dark` para `light` (construtor e fallback de `fromJson`). |
| `lib/src/device_preview/views/theme.dart` | modificar | Corrigir o branch `light` de `DevicePreviewToolBarThemeData.asThemeData()` para que AppBar/fundo sejam claros (remover `barColor` escuro `0xFF303030`), preservando o branch `dark`. |
| `lib/src/device_preview/views/tool_panel/tool_panel.dart` | modificar | Ler `StorybookToolPanelThemeScope`, compor `ThemeData` final (base do `toolbarTheme` + overrides do model), aplicar fundo, borda (`DecoratedBox`), título/estilo do AppBar e divisórias internas (abaixo do AppBar e entre seções). |
| `lib/src/device_preview/views/tool_panel/sections/device.dart` | modificar | Converter o item "Model" em seletor recolhível inline (expandir/recolher ao clique, lista de dispositivos embutida, seleção atualiza o preview e recolhe), removendo o `Navigator.push` para `DeviceModelPicker`. |
| `lib/src/device_preview/views/tool_panel/sections/subsections/device_model.dart` | referência | Reutilizar `DeviceTile` (classe pública) para os itens da lista inline; sem alteração de comportamento. |
| `README.md` | modificar | Adicionar seção "Tool panel theme (`toolPanelTheme`)" com exemplo de uso e tabela "propriedade → efeito". |
| `test/src/theme/storybook_tool_panel_theme_test.dart` | criar | Testes unitários do model (defaults, `copyWith`, igualdade, merge/efeito sobre `ThemeData`). |
| `test/src/device_preview/tool_panel_theme_test.dart` | criar | Testes de widget: painel abre claro por padrão, overrides aplicados nos dois painéis, precedência, divisórias on/off, expandir/recolher do item "Model". |
| `test/src/device_preview/state_test.dart` | modificar | Atualizar a expectativa de default de `toolbarTheme` (`dark` → `light`) e cobrir fallback de `fromJson`. |
| `test/src/device_preview/resizable_panels_test.dart` | referência | Verificar que a mudança de default e do item "Model" não gera regressão nos testes de painéis (sem alteração esperada). |

> **Legenda de Ações:** `criar` | `modificar` | `remover`

### 3.3 Telas / Componentes

- **Design de referência**: —

| Tela / Componente | Rota | Tipo (page/widget/sheet) | Descrição |
|-------------------|------|--------------------------|-----------|
| `ToolPanel` | N/A (interno do preview) | widget | Painel compartilhado pelos dois lados. Passa a compor o `ThemeData` final a partir do `toolbarTheme` base + overrides do `StorybookToolPanelTheme`, aplicar cor de fundo, borda externa opcional (via `DecoratedBox`), título/estilo do AppBar e divisórias internas condicionadas a `showDivider`. |
| `StorybookToolPanelThemeScope` | N/A | widget (`InheritedWidget`) | Provê o `StorybookToolPanelTheme` aos `ToolPanel` descendentes; `maybeOf` retorna `StorybookToolPanelTheme.defaults` quando ausente (ex.: uso direto de `DevicePreview`). |
| `DeviceSection` / item "Model" | N/A | widget | O item "Model" vira seletor recolhível inline: ao clicar expande/recolhe a lista de dispositivos; ao tocar em um dispositivo seleciona (`store.selectDevice`) e recolhe. Chevron anima conforme estado. Estado apenas local (memória). |
| `ContentWidget` (painel esquerdo) | N/A | widget | Sem alteração estrutural; herda cores/tipografia do `ThemeData` final do `ToolPanel` (texto/ícones/fundo) e mantém os estilos de chips do `StorybookTheme`. |
| `Storybook<T>` / `_StoryPreview` | N/A | widget | Expõe `toolPanelTheme` e envolve o `DevicePreview` com `StorybookToolPanelThemeScope`; mantém `panelsConfig`, `storybookTheme` e providers existentes. |

#### Detalhamento do Model Público (`StorybookToolPanelTheme`)

```dart
@immutable
class StorybookToolPanelTheme {
  const StorybookToolPanelTheme({
    this.backgroundColor,
    this.textColor,
    this.iconColor,
    this.borderColor,
    this.borderWidth = 0.0,
    this.borderRadius = BorderRadius.zero,
    this.textStyle,
    this.titleStyle,
    this.appBarTitle,
    this.showDivider = false,
    this.dividerColor,
    this.dividerThickness = 1.0,
  });

  /// Fundo do painel (Scaffold/AppBar). `null` = herda do ThemeData base.
  final Color? backgroundColor;
  /// Cor base de textos do painel. `null` = herda do ThemeData base.
  final Color? textColor;
  /// Cor de ícones do painel. `null` = herda do ThemeData base.
  final Color? iconColor;
  /// Cor da borda externa do painel. `null` = sem borda (ou base).
  final Color? borderColor;
  /// Espessura da borda externa. `0.0` = sem borda.
  final double borderWidth;
  /// Raio da borda externa do painel.
  final BorderRadius borderRadius;
  /// Estilo base dos textos do painel (tipografia). `null` = herda do ThemeData base.
  final TextStyle? textStyle;
  /// Estilo do título do AppBar. `null` = fallback para `StorybookTheme.appBarTitleStyle`.
  final TextStyle? titleStyle;
  /// Texto do título do AppBar. `null` = fallback para `StorybookTheme.appBarTitle`.
  final String? appBarTitle;
  /// Exibe divisórias internas (abaixo do AppBar e entre seções). Padrão `false`.
  final bool showDivider;
  /// Cor das divisórias internas. `null` = herda do ThemeData base.
  final Color? dividerColor;
  /// Espessura das divisórias internas.
  final double dividerThickness;

  static const StorybookToolPanelTheme defaults = StorybookToolPanelTheme();
  // copyWith, ==, hashCode e merge sobre ThemeData documentados no código.
}
```

- **Default**: `StorybookToolPanelTheme.defaults` (todos os overrides nulos, `showDivider: false`) herda integralmente do `ThemeData` base — que, com o novo default de `toolbarTheme = light`, abre o painel claro.
- **Escuro via model**: definir explicitamente `backgroundColor`, `textColor`, `iconColor`, etc. em valores escuros; alternativamente, o toggle "Tools theme" (Settings) troca o `toolbarTheme` base em runtime.

### 3.4 Estado / Store

| Store / BLoC | Solução (BLoC/Riverpod/Provider/Redux) | Estado | Persistência |
|--------------|-----------------------------------------|--------|--------------|
| `DevicePreviewStore` | `Provider` (`ChangeNotifierProvider`, ADR-0003) | `DevicePreviewSettingsData.toolbarTheme` passa a ter default `light`; demais flags inalteradas. | `DevicePreviewStorage` (`shared_preferences`, debounce existente) — **sem** novos campos; seletor "Model" não é persistido. |
| `StorybookToolPanelThemeScope` | `InheritedWidget` (mesmo padrão de `StorybookThemeScope`, ADR-0003) | `StorybookToolPanelTheme` imutável, fornecido por `Storybook<T>.toolPanelTheme` (ou `defaults`). | Efêmero (derivado do widget `Storybook`). |
| `DeviceSection` (estado local) | `StatefulWidget` (estado de UI local) | `bool _modelsExpanded` para expandir/recolher o item "Model". | Nenhuma (efêmero em memória). |

### 3.5 Integração com APIs (consumo)

N/A — pacote de UI local sem consumo de APIs HTTP externas.

### 3.6 Integração com Hardware

N/A — não utiliza recursos nativos de hardware.

### 3.7 Sincronização (offline-first)

N/A — não introduz persistência nova. A leitura/escrita de preferências continua a cargo do `DevicePreviewStorage` existente (apenas o valor default de `toolbarTheme` muda).

### 3.8 i18n / a11y

- **Idiomas**: rótulos internos existentes em en-US (ex.: "Model", "Device"); sem novos idiomas.
- **Solução i18n**: N/A (rótulos fixos do shell, como hoje).
- **Padrão a11y**: WCAG 2.1 AA + navegação por teclado.
- **Considerações**: o item "Model" recolhível deve expor estado de expansão semanticamente (via `ExpansionTile` ou `Semantics(expanded: ...)`) e manter área de toque do `ListTile`; a lista inline usa `ListTile` acessíveis. Contraste de textos/ícones deve respeitar `textColor`/`iconColor` sobre `backgroundColor`.

### 3.9 Feature Flags

| Flag | Propósito | Default |
|------|-----------|---------|
| —    | Não há feature flags; `showDivider` é configuração do model (não flag de rollout). | — |

### 3.10 Dependências de Pacotes

Nenhuma nova dependência — reutiliza `provider` (`^6.1.2`), `flutter` e o já existente `shared_preferences` (sem novas escritas).

---

## 4. Critérios de Aceite (técnicos)
- [x] Com storage vazio, os dois painéis laterais abrem no tema **claro** (`DevicePreviewSettingsData.toolbarTheme == light`) e o branch `light` de `DevicePreviewToolBarThemeData.asThemeData()` produz AppBar/fundo claros (sem `0xFF303030`).
- [x] `StorybookToolPanelTheme` é exportado em `lib/storybook_ds.dart` e `Storybook<T>` expõe `StorybookToolPanelTheme? get toolPanelTheme => null;`.
- [x] Definir `toolPanelTheme` aplica fundo, cores de texto/ícones, borda (cor/espessura/raio), tipografia base e título/estilo do AppBar aos **dois** painéis.
- [x] Com `showDivider: true`, aparecem divisórias internas (abaixo do AppBar e entre seções) com `dividerColor`/`dividerThickness`; com `false`, nenhuma divisória nova é exibida.
- [x] Precedência respeitada: campo não-nulo do model vence; campos nulos herdam do `ThemeData` base; título/estilo do AppBar caem para `StorybookTheme` quando ausentes no model.
- [x] Clicar no item "Model" expande/recolhe inline a lista de dispositivos (sem navegar para `DeviceModelPicker`); tocar em um dispositivo chama `store.selectDevice` e recolhe a lista; o estado não persiste após recriação.
- [x] O escuro permanece acessível pelo toggle "Tools theme" (Settings) e/ou por overrides explícitos no model, sem regressão funcional.
- [x] `README.md` contém seção com exemplo de uso do `toolPanelTheme` e tabela "propriedade → efeito" cobrindo todas as opções do model.
- [x] `flutter analyze` e `flutter test` passam sem erros nem warnings novos (incluindo `state_test.dart` atualizado para o default claro).

---

## 5. Observações

### ADRs Aplicáveis nesta Feature

| ID | Título | Classificação | Justificativa / Ponto do Scope |
|----|--------|---------------|--------------------------------|
| 0001 | Code generation reflection-free com `@StorybookModel` e `storybook_ds_builder` | N/A | Feature não cria/altera classes anotadas nem geração de código. |
| 0002 | Padrão Strategy e Registry extensível para editores de atributos | N/A | Feature não adiciona/altera estratégias de edição de atributos. |
| 0003 | Estado interno com Provider e escopo de tema isolado (`StorybookThemeScope`) | APLICÁVEL | Novo tema/escopo (`StorybookToolPanelTheme` + `StorybookToolPanelThemeScope`) vivem em `lib/src/theme/`, isolados do `ThemeData` do componente sob teste, seguindo a decisão literal da ADR. |
| 0004 | Mini Design System interno isolado em `lib/ds/` e preview via `device_frame` | APLICÁVEL | Nenhum widget de `lib/ds/` é exportado/alterado; só o model público entra em `lib/storybook_ds.dart`; persistência não é estendida. |

### Pontos de Atenção
- **Precedência de tema**: ordem canônica — `StorybookToolPanelTheme` (campo não-nulo) > `StorybookTheme` (fallback de título/estilo) > `DevicePreviewSettingsData.toolbarTheme.asThemeData()` (base). Evitar duplicar a mesma responsabilidade em mais de uma camada; documentar no `README.md`.
- **Default claro × presets escuros**: a mudança de default só afeta sessões sem preferência persistida; consumidores com `toolbarTheme = dark` salvo mantêm escuro (comportamento esperado, não é breaking de API).
- **Ergonomia do seletor inline**: limitar a altura da lista de dispositivos (ex.: `ConstrainedBox`/`ListView` com altura máxima) para não empurrar excessivamente o conteúdo do painel; manter `Key('model')` para rastreabilidade de testes.
- **Borda + raio**: ao aplicar `borderRadius` via `DecoratedBox`/`ClipRRect`, garantir que o `Scaffold`/conteúdo respeite o raio sem overflow no modo modal (small layout).

### Candidatos a ADR
- **Candidato a ADR parcial** — "Tema do painel de ferramentas como camada de override com precedência definida sobre o `ThemeData` base". Tags: `ui`, `architecture`. Critérios: C2 (tag) ✅, C3 (custo de reversão médio) ✅, C4 (surpreendente: por que default claro e por que model > base) ✅, C5 (trade-offs reais: descartados estender `StorybookTheme` (C1) e compor dentro dele (C3)) ✅, **C1 (transversal) ❌** — a decisão é específica do painel de ferramentas. Falhou 1/5; fica como decisão técnica nas seções acima, sem ADR automática.
