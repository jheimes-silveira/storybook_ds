---
id: 0001
title: Code generation reflection-free com @StorybookModel e storybook_ds_builder
status: accepted
date: 2026-12-05
tags: [architecture, build]
---

# 0001 - Code generation reflection-free com @StorybookModel e storybook_ds_builder

## Context

Flutter não suporta reflexão em runtime (`dart:mirrors`), e atualizar propriedades de objetos de configuração aninhados em stories de forma manual gera boilerplate repetitivo e propenso a erros. Além disso, bibliotecas de serialização JSON não cobrem tipos nativos do Flutter como `Color`, `TextStyle` ou `Widget`.

## Decision

Adotamos um pacote gerador dedicado (`storybook_ds_builder` em `builder/`), baseado em `build_runner` e `source_gen`, que processa a anotação `@StorybookModel` (`lib/annotations.dart`) e gera funções `merge*` em arquivos `.storybook.g.dart` como `dev_dependency` dos projetos consumidores.

## Consequences

**Pros:**
- Elimina dependência de reflexão em runtime, mantendo compatibilidade total com Flutter (Mobile, Web e Desktop) e tree-shaking.
- Suporta tipos arbitrários do Flutter em modelos aninhados sem exigir serialização JSON.
- Mantém `build`, `source_gen` e `analyzer` fora das dependências de runtime do pacote principal `storybook_ds`.

**Cons:**
- Exige etapa de `build_runner` nos projetos que optam por usar `@StorybookModel`.
- Impõe manutenção de um segundo pacote (`builder/`) sincronizado com a versão do `storybook_ds`.

**Neutros:**
- Projetos consumidores que não usam objetos aninhados podem utilizar o `storybook_ds` sem adicionar o builder.

## Alternatives considered

- **Reflexão via `dart:mirrors`** — inspecionar campos em runtime. Motivo da rejeição: não suportado pelo runtime do Flutter.
- **Serialização via `json_serializable` / `freezed`** — gerar `fromJson`/`toJson` ou `copyWith` completos. Motivo da rejeição: impõe serialização incompatível com tipos de UI (`Widget`, `Color`, `EdgeInsets`) ou acoplamento a um ecossistema externo de geração.
- **`copyWith`/merge manual** — obrigar consumidores a escrever funções de merge manualmente. Motivo da rejeição: alto boilerplate e risco de dessincronização ao adicionar campos.

## Applied in

- example (v1) — example/lib/custom_card.dart
