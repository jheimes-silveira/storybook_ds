---
id: 0003
title: Estado interno com Provider e escopo de tema isolado (StorybookThemeScope)
status: accepted
date: 2026-12-05
tags: [state-management, ui]
---

# 0003 - Estado interno com Provider e escopo de tema isolado (StorybookThemeScope)

## Context

Como biblioteca reutilizável, o `storybook_ds` precisa gerenciar estado reativo do shell (seleção de temas, atributos, preview de dispositivos) sem impor frameworks pesados de estado aos apps consumidores. Além disso, o visual da interface do próprio Storybook não pode sofrer vazamento do `ThemeData` do componente/Design System sob teste.

## Decision

Adotamos `provider` (`^6.1.2`) para o gerenciamento de estado interno do pacote e isolamos a estilização do shell por meio de `StorybookTheme`, `StorybookThemeScope` e `StorybookToolbarColors` (`lib/src/theme/`), independentes do `ThemeData` aplicado ao componente em exibição.

## Consequences

**Pros:**
- Baixo overhead de dependência e compatibilidade ampla com projetos Flutter independentemente do gerenciador de estado escolhido pelo consumidor.
- Permite testar múltiplos temas no componente (`MultipleThemeSettings` / `ThemeSettings`) sem quebrar legibilidade ou contraste da barra e painéis do Storybook.

**Cons:**
- Exige manutenção de tokens visuais próprios do shell em `StorybookTheme` e `StorybookToolbarColors`.
- Requer atenção para evitar conflitos caso o app consumidor use `Provider` com tipos idênticos na mesma árvore (mitigado por tipos internos específicos).

**Neutros:**
- Consumidores podem customizar o visual do shell via `StorybookTheme` quando desejarem alinhar o Storybook à identidade da marca.

## Alternatives considered

- **Bloc ou Riverpod** — adotar gerenciadores de estado mais completos. Motivo da rejeição: adicionam dependências transitivas opinativas e exigem wrappers globais (ex.: `ProviderScope`) nos projetos consumidores.
- **`InheritedWidget` / `ChangeNotifier` puros** — remover dependência de `provider`. Motivo da rejeição: aumenta boilerplate para seleção granular (`Selector`/`Consumer`) e gerenciamento de ciclo de vida.
- **Reutilizar o `ThemeData` do app consumidor no shell** — estilizar barras e controles com `Theme.of(context)`. Motivo da rejeição: causa vazamento visual e quebra de contraste quando o usuário alterna temas sob teste.

## Applied in

- storybook-theme (v1) — lib/src/theme/
- storybook-shell (v1) — lib/src/widgets/storybook/
