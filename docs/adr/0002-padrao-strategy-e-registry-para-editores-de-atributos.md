---
id: 0002
title: Padrão Strategy e Registry extensível para editores de atributos
status: accepted
date: 2026-12-05
tags: [architecture, ui]
---

# 0002 - Padrão Strategy e Registry extensível para editores de atributos

## Context

O painel de variantes do `storybook_ds` precisa renderizar controles interativos para diversos tipos de atributos (primitivos, cores, enums, listas e objetos aninhados). Além disso, projetos consumidores frequentemente possuem tipos próprios de Design System que exigem editores customizados sem alterar o código interno do pacote.

## Decision

Adotamos o padrão Strategy com registro extensível via `AttributeEditorStrategy`, `AttributeEditorRegistry` e `AttributeChangeBus`, todos exportados na API pública (`lib/storybook_ds.dart`), desacoplando a resolução de editores e a propagação de mudanças de atributos.

## Consequences

**Pros:**
- Permite adicionar novos tipos de editores (internos ou por consumidores) sem modificar o núcleo do painel de variantes (Open/Closed Principle).
- Facilita testes unitários e de widget isolados por estratégia de editor.
- Padroniza o canal de notificação de alterações via `AttributeChangeBus`.

**Cons:**
- Introduz mais abstrações (contrato de estratégia, registro e barramento) em comparação a um mapeamento direto.
- Exige cuidado para manter compatibilidade retroativa das interfaces exportadas na API pública.

**Neutros:**
- Estratégias padrão vêm pré-registradas em `attribute_editor_strategies.dart`, reduzindo fricção no uso básico.

## Alternatives considered

- **Switch/if centralizado por tipo de atributo** — concentrar a escolha do widget editor em um único método. Motivo da rejeição: fecha o pacote para extensões externas e cresce indefinidamente a cada novo tipo.
- **Builders inline por atributo em cada story** — exigir que o consumidor passe o widget editor diretamente no `AttributeDto`/`AttributeModel`. Motivo da rejeição: gera repetição excessiva e inconsistência visual entre stories.

## Applied in

- attributes-variant (v1) — lib/src/widgets/attributes_variant/strategies/
