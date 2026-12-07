# SCOPE -- MiniSpec (Mobile)

> **Variante**: mobile
> **Plataformas**: iOS + Android (Flutter multiplataforma — também compatível com Web e Desktop)
> **Stack**: Flutter

## 1. O que está incluído
- [x] Inclusão da dependência `trama_ui: ^0.1.0` no `example/pubspec.yaml` (com atualização da restrição de SDK para `^3.11.4`, compatível com o ambiente local) e configuração de `TrLocalizations` no `MaterialApp`.
- [x] Shell principal do app de exemplo (`StorybookShowroomShell`) usando `TrSidebar` da `trama_ui` na tela inicial, abrindo diretamente na 1ª story (`TrButton`).
- [x] Botão no menu lateral para esconder totalmente a `TrSidebar` em telas largas (`>= 700px`), exibindo um botão discreto para reabri-la/expandi-la, e adaptação responsiva como drawer sob demanda em telas estreitas (`< 700px`).
- [x] Botão de escolha de temas na sidebar que abre um seletor (`TrDialog` / menu) com **3 identidades de tema** (**Trama Padrão**, **Oceano** e **Terracota**), cada uma com variação **Claro** e **Escuro** (6 combinações ao todo), sincronizadas de forma unificada na `TrSidebar`, no componente em preview e no painel do `storybook_ds` (via `StorybookTheme` e `StorybookToolPanelThemeScope`).
- [x] 5 stories ricas de componentes variados da `trama_ui` no grupo principal **Trama UI** da sidebar: `TrButton`, `TrTextField`, `TrCard`, `TrAlert` e `TrBadge`.
- [x] Preservação da story existente `CustomCardStorybook` em um grupo secundário recolhível **Referência** na `TrSidebar`, adaptada para receber o tema sincronizado sem quebrar o `README.md` nem `@StorybookModel`.
- [x] Atualização/expansão dos testes de widget em `example/test/` cobrindo renderização inicial, ocultação/reabertura da sidebar, alternância dos 3 temas (claro/escuro) e navegação entre os 5 componentes + referência.

---

## 2. O que está fora do escopo
- [ ] Alterações no código-fonte ou API pública da biblioteca raiz `storybook_ds` (`lib/`).
- [ ] Tela inicial de boas-vindas (Home) separada antes da exibição do primeiro componente.
- [ ] Modo intermediário de sidebar recolhida exibindo apenas ícones.
- [ ] Editor livre de cor-semente para criação de temas customizados em tempo real.
- [ ] Stories para componentes complexos de dados/overlays da `trama_ui` (`TrDataTable`, `TrCalendar`, `TrDialog`, `TrToast`, `TrSelect`) — adiados para v2.
- [ ] Busca na sidebar, deep-link por URL e persistência do tema/componente selecionado entre sessões (adiados para v2).
- [ ] Remoção do `CustomCard` ou reescrita das seções de documentação do `README.md`.

---

## 3. Definições Técnicas

### 3.1 Visão em Árvore

```
example/
├── pubspec.yaml                                      [M]
├── lib/
│   ├── main.dart                                     [M]
│   ├── custom_card.dart                              [R]
│   ├── custom_card.storybook.g.dart                  [R]
│   ├── custom_card_storybook.dart                    [M]
│   ├── sample_themes.dart                            [R]
│   ├── storybook_example_attributes.dart             [R]
│   ├── theme/
│   │   ├── showroom_theme_preset.dart                [N]
│   │   └── showroom_theme_picker_dialog.dart         [N]
│   ├── shell/
│   │   └── showroom_shell.dart                       [N]
│   └── stories/
│       ├── showroom_story_registry.dart              [N]
│       ├── tr_button_storybook.dart                  [N]
│       ├── tr_text_field_storybook.dart              [N]
│       ├── tr_card_storybook.dart                    [N]
│       ├── tr_alert_storybook.dart                   [N]
│       └── tr_badge_storybook.dart                   [N]
└── test/
    └── widget_test.dart                              [M]
```

Legenda: `[N]` Novo &nbsp; `[M]` Modificado &nbsp; `[R]` Referência

### 3.2 Arquivos Envolvidos

| Arquivo | Ação | Descrição |
|---------|------|-----------|
| `example/pubspec.yaml` | modificar | Adicionar dependência `trama_ui: ^0.1.0` e ajustar constraint `sdk: ^3.11.4` (verificando compatibilidade com `build_runner` e `flutter_lints`). |
| `example/lib/main.dart` | modificar | Configurar `MaterialApp` com `TrLocalizations.delegate`, `supportedLocales`, tema ativo (`ThemeData` com `TrTheme` + `StorybookTheme`) e `StorybookToolPanelThemeScope` envolvendo `ShowroomShell`. |
| `example/lib/theme/showroom_theme_preset.dart` | criar | Definir enum/modelo dos 3 temas (`Trama Padrão`, `Oceano`, `Terracota`), `Brightness` (claro/escuro) e builders que geram o conjunto sincronizado (`ThemeData` com `TrTheme`, `StorybookTheme` e `StorybookToolPanelTheme`). |
| `example/lib/theme/showroom_theme_picker_dialog.dart` | criar | Dialog/menu acessível (`TrDialog` ou dialog tematizado) acionado pelo botão de temas da sidebar para escolher entre os 3 temas e alternar Claro/Escuro. |
| `example/lib/shell/showroom_shell.dart` | criar | Shell principal com `TrSidebar` (grupos **Trama UI** e **Referência**), botão para esconder totalmente a sidebar + botão discreto para reabrir em telas `>= 700px`, drawer responsivo em `< 700px` e renderização da story selecionada. |
| `example/lib/stories/showroom_story_registry.dart` | criar | Registro tipado das stories disponíveis no showroom (id, título, grupo, ícone, builder de widget), iniciando em `TrButton`. |
| `example/lib/stories/tr_button_storybook.dart` | criar | Story de `TrButton` (variantes `primary`, `secondary`, `destructive`, `outline`, `ghost`, `text`, `label`, `isLoading`, `enabled`, construtor padrão e `.icon`). |
| `example/lib/stories/tr_text_field_storybook.dart` | criar | Story de `TrTextField` (construtor padrão e factories `.cpf()`, `.phone()`, `.email()`, `.password()`, `label`, `hint`, `error`, `clearable`, `enabled`). |
| `example/lib/stories/tr_card_storybook.dart` | criar | Story de `TrCard` (construtor padrão e `.raw`, `title`, `subtitle`, `elevation`, ação `onTap`). |
| `example/lib/stories/tr_alert_storybook.dart` | criar | Story de `TrAlert` (construtor padrão e factories `.success()`, `.warning()`, `.destructive()`, `title`, `subtitle`, variante). |
| `example/lib/stories/tr_badge_storybook.dart` | criar | Story de `TrBadge` (rótulo/conteúdo, variantes/estilos disponíveis na `trama_ui`, tamanho/ícone conforme API real do pacote). |
| `example/lib/custom_card_storybook.dart` | modificar | Ajustar `CustomCardStorybook` para operar integrado ao `ShowroomShell` sem duplicar/conflitar com o seletor global de temas da sidebar, mantendo intactos seus atributos e `@StorybookModel`. |
| `example/test/widget_test.dart` | modificar | Atualizar testes de widget para validar boot em `TrButton`, ocultação/reabertura da `TrSidebar`, troca entre os 3 temas (claro/escuro) e navegação para os 5 componentes + `CustomCard`. |

> **Legenda de Ações:** `criar` | `modificar` | `remover`

### 3.3 Telas / Componentes

- **Design de referência**: —

| Tela / Componente | Rota | Tipo (page/widget/sheet) | Descrição |
|-------------------|------|--------------------------|-----------|
| `ShowroomShell` | `/` (home) | page | Layout principal: em telas `>= 700px` exibe `TrSidebar` à esquerda (ocultável com botão no cabeçalho/rodapé da sidebar e botão discreto flutuante/superior para reabrir) + story selecionada à direita; em telas `< 700px` usa drawer sob demanda. |
| `ShowroomThemePickerDialog` | — | dialog | Aberto pelo botão de tema na `TrSidebar`; lista os 3 temas (**Trama Padrão**, **Oceano**, **Terracota**) com indicador visual da paleta e alternador Claro/Escuro, aplicando a mudança imediatamente. |
| `TrButtonStorybook` | — | widget (Storybook) | Story interativa de `TrButton` (padrão + `.icon`) com knobs de variantes, rótulo, `isLoading` e `enabled`. |
| `TrTextFieldStorybook` | — | widget (Storybook) | Story interativa de `TrTextField` (padrão + `.cpf()`, `.phone()`, `.email()`, `.password()`) com knobs de `label`, `hint`, `error`, `clearable` e `enabled`. |
| `TrCardStorybook` | — | widget (Storybook) | Story interativa de `TrCard` (padrão + `.raw`) com knobs de `title`, `subtitle`, `elevation` e `onTap`. |
| `TrAlertStorybook` | — | widget (Storybook) | Story interativa de `TrAlert` (padrão + `.success()`, `.warning()`, `.destructive()`) com knobs de `title`, `subtitle` e variante. |
| `TrBadgeStorybook` | — | widget (Storybook) | Story interativa de `TrBadge` expondo variantes, rótulo e estados disponíveis na API do componente. |
| `CustomCardStorybook` | — | widget (Storybook) | Story de referência já existente preservada no grupo **Referência** da `TrSidebar`. |

### 3.4 Estado / Store

| Store / BLoC | Solução (BLoC/Riverpod/Provider/Redux) | Estado | Persistência |
|--------------|-----------------------------------------|--------|--------------|
| `StorybookDemoApp` / `ShowroomShell` | `StatefulWidget` (`setState`) local no `example/` | `selectedStoryId` (default: `tr_button`), `selectedPreset` (`tramaDefault` \| `ocean` \| `terracotta`), `brightness` (`Brightness.light` \| `Brightness.dark`), `isSidebarVisible` (`bool`, default: `true`) | Nenhuma (estado em memória por sessão; sem persistência na v1). |

- **Conformidade ADR-0003**: o estado do shell do `example/` usa `StatefulWidget` local (sem injetar `Provider` com tipos conflitantes na árvore) e aplica a sincronização visual ao shell do `storybook_ds` por meio de `StorybookTheme` (`ThemeData.extensions`) e `StorybookToolPanelThemeScope`, respeitando integralmente o isolamento de tema documentado na ADR-0003 (`lib/src/theme/`).

### 3.5 Integração com APIs (consumo)

N/A — aplicativo demonstrativo local sem consumo de APIs HTTP ou backend (apenas URL pública de imagem placeholder já existente no `CustomCardStorybook`).

### 3.6 Integração com Hardware

N/A — não há acesso a câmera, GPS, biometria, sensores ou permissões nativas.

### 3.7 Sincronização (offline-first)

N/A — aplicativo demonstrativo sem banco local, fila de sincronização ou dados persistidos de usuário.

### 3.8 i18n / a11y

- **Idiomas**: `pt_BR` (padrão) e `en` via `TrLocalizations.supportedLocales` e `TrLocalizations.delegate` (mais `DefaultMaterialLocalizations.delegate` e `DefaultWidgetsLocalizations.delegate`).
- **Solução i18n**: `TrLocalizations` da própria `trama_ui`; textos do showroom (`example/`) em português brasileiro com acentuação correta.
- **Padrão a11y**: WCAG 2.1 AA + VoiceOver/TalkBack.
- **Considerações**:
  - Botões de esconder/reabrir sidebar e botão de escolher tema devem possuir `tooltip` / rótulo semântico claro (`Semantics`).
  - O dialog de seleção de tema deve respeitar fechamento via `Escape` e foco acessível (nativo em `TrDialog`).
  - As 6 variações de tema (3 temas × claro/escuro) devem manter contraste legível entre texto, ícone e superfície tanto na `TrSidebar` quanto no `StorybookToolPanelTheme`.

### 3.9 Feature Flags

N/A — aplicativo demonstrativo local sem sistema de feature flags.

### 3.10 Dependências de Pacotes

| Pacote | Versão | Plataforma (iOS/Android/Cross) | Motivo |
|--------|--------|--------------------------------|--------|
| `trama_ui` | `^0.1.0` | Cross | Biblioteca de Design System alvo do showroom (`TrSidebar`, `TrTheme`, `TrLocalizations` e os 5 componentes testados). |
| `storybook_ds` | `path: '../'` (já presente) | Cross | Biblioteca principal de Storybook sob demonstração. |

---

## 4. Critérios de Aceite (técnicos)
- [ ] `flutter pub get` em `example/` resolve `trama_ui: ^0.1.0` sem erros de conflito de dependências.
- [ ] Ao iniciar o app `example/`, a tela exibe a `TrSidebar` à esquerda (em telas `>= 700px`) com o grupo **Trama UI** contendo os 5 componentes (`TrButton`, `TrTextField`, `TrCard`, `TrAlert`, `TrBadge`) e o grupo **Referência** contendo `CustomCard`, já aberto na story `TrButton`.
- [ ] Clicar no botão de esconder da sidebar oculta completamente a `TrSidebar` e exibe um botão discreto para reabri-la; clicar novamente restaura a `TrSidebar`.
- [ ] Em largura `< 700px`, a sidebar não comprime o storybook e abre sob demanda via drawer.
- [ ] Clicar no botão de temas na sidebar abre o seletor com os 3 temas (**Trama Padrão**, **Oceano**, **Terracota**) e o alternador **Claro / Escuro**; todas as 6 combinações atualizam simultaneamente a `TrSidebar`, o componente em preview e o painel do `storybook_ds` (`StorybookTheme` + `StorybookToolPanelThemeScope`).
- [ ] Cada uma das 5 stories da `trama_ui` renderiza sem exceções, responde à edição de atributos no painel lateral e gera snippet de código coerente com o construtor selecionado.
- [ ] A story `CustomCard` continua acessível pelo grupo **Referência** e funcional com `@StorybookModel`.
- [ ] `flutter analyze` e `flutter test` em `example/` passam sem erros.

---

## 5. Observações

### ADRs Aplicáveis nesta Feature

| ADR | Classificação | Conformidade / Impacto |
|-----|---------------|------------------------|
| `0001` — Code generation reflection-free com `@StorybookModel` e `storybook_ds_builder` | **PARCIAL** | Aplicável apenas à preservação da story `CustomCard` (`example/lib/custom_card.dart` e `custom_card.storybook.g.dart`), que permanece intacta sem quebrar o gerador. As 5 novas stories da `trama_ui` não exigem novos `@StorybookModel`. |
| `0002` — Padrão Strategy e Registry extensível para editores de atributos | **N/A** | Cobre exclusivamente editores internos em `lib/`; o escopo desta feature é restrito a `example/`. |
| `0003` — Estado interno com Provider e escopo de tema isolado (`StorybookThemeScope`) | **PARCIAL** | Obedecida literalmente: o `example/` não cria conflito com o `Provider` interno do pacote (usa `StatefulWidget` local) e sincroniza o visual do shell/painéis do storybook utilizando a API oficial `StorybookTheme` (`ThemeData.extensions`) e `StorybookToolPanelThemeScope`. |
| `0004` — Mini Design System interno isolado em `lib/ds/` e preview via `device_frame` | **N/A** | Cobre componentes internos do shell em `lib/ds/`; não tocado nesta feature. |

### Pontos de Atenção e Restrições Técnicas
- **Resolução de dependências**: `trama_ui ^0.1.0` exige Dart SDK `^3.11.4` e declara diversas dependências transitivas; validar na primeira task que `flutter pub get` em `example/` não conflita com `build_runner: 2.4.13` nem `flutter_lints: ^4.0.0`.
- **API exata de `TrTheme`, `TrSidebar` e `TrBadge`**: confirmar na execução as assinaturas exatas dos construtores e `copyWith` após `flutter pub get` (especialmente para montar as 3 paletas de `TrTheme` em claro e escuro sem usar cores hardcoded sem contraste).
- **Diferenças iOS/Android/Desktop**: manter `SafeArea` adequada para o botão discreto de reabertura da sidebar em dispositivos móveis com notch/status bar.

### Candidatos a ADR
- **Nenhum** — todas as decisões técnicas desta feature são locais ao aplicativo demonstrativo `example/` (0/5 critérios canônicos de ADR), sem impacto transversal na arquitetura do pacote `storybook_ds`.
