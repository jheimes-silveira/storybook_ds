---
id: 0004
title: Mini Design System interno isolado em lib/ds/ e preview via device_frame
status: accepted
date: 2026-12-05
tags: [architecture, ui]
---

# 0004 - Mini Design System interno isolado em lib/ds/ e preview via device_frame

## Context

O shell do `storybook_ds` necessita de controles especializados (como dropdowns e painéis redimensionáveis) e simulação de molduras de dispositivos móveis/desktop sem introduzir dependências pesadas de UI nem vazar widgets internos para a API pública consumida por terceiros.

## Decision

Mantemos os componentes internos de UI do shell isolados em `lib/ds/` (não exportados em `lib/storybook_ds.dart`) e delegamos a renderização de molduras de dispositivos ao pacote leve `device_frame` (`^1.4.0`), com persistência de preferências de visualização via `shared_preferences` (`^2.5.0`).

## Consequences

**Pros:**
- Mantém a superfície da API pública (`lib/storybook_ds.dart`) enxuta e reduz o risco de breaking changes ao evoluir controles internos do shell.
- Evita conflitos de dependência e de estilo com o Design System do projeto consumidor.
- Reaproveita molduras de dispositivos atualizadas de `device_frame` sem carregar o shell opinativo completo de `device_preview`.

**Cons:**
- Exige manutenção interna dos widgets utilitários em `lib/ds/` (como `dropdown` e `resizable`).
- `shared_preferences` introduz dependência de plugin nativo (exigindo Modo de Desenvolvedor para symlinks em builds Windows Desktop).

**Neutros:**
- Componentes de `lib/ds/` podem ser refatorados livremente desde que preservem o comportamento interno do shell e seus testes em `test/src/ds/`.

## Alternatives considered

- **Adotar `device_preview` completo** — usar o pacote inteiro de preview com sua própria barra e plugins. Motivo da rejeição: acopla uma UI opinativa concorrente ao shell do `storybook_ds` e adiciona dependências transitivas desnecessárias.
- **Exportar componentes de `lib/ds/` na API pública** — disponibilizá-los via `lib/storybook_ds.dart`. Motivo da rejeição: expande o escopo do pacote de Storybook para biblioteca de widgets genéricos e aumenta o custo de compatibilidade retroativa.

## Applied in

- internal-ds (v1) — lib/ds/
- device-preview (v1) — lib/src/device_preview/
