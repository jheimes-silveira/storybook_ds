# Architecture Decision Records — INDEX

> Ultima atualizacao: 2026-12-05 (4 ADRs)

<!-- ADR-INDEX-START -->
| ID | Titulo | Status | Tags | Problema (1-linha) | Decisao (1-linha) |
|----|--------|--------|------|---------------------|--------------------|
| 0001 | Code generation reflection-free com @StorybookModel e storybook_ds_builder | accepted | architecture, build | Flutter não suporta reflexão em runtime (dart:mirrors), e atualizar propriedades de objetos de co... | Adotamos um pacote gerador dedicado (storybookdsbuilder em builder/), baseado em buildrunner e so... |
| 0002 | Padrão Strategy e Registry extensível para editores de atributos | accepted | architecture, ui | O painel de variantes do storybookds precisa renderizar controles interativos para diversos tipos... | Adotamos o padrão Strategy com registro extensível via AttributeEditorStrategy, AttributeEditorRe... |
| 0003 | Estado interno com Provider e escopo de tema isolado (StorybookThemeScope) | accepted | state-management, ui | Como biblioteca reutilizável, o storybookds precisa gerenciar estado reativo do shell (seleção de... | Adotamos provider (^6.1.2) para o gerenciamento de estado interno do pacote e isolamos a estiliza... |
| 0004 | Mini Design System interno isolado em lib/ds/ e preview via device_frame | accepted | architecture, ui | O shell do storybookds necessita de controles especializados (como dropdowns e painéis redimensio... | Mantemos os componentes internos de UI do shell isolados em lib/ds/ (não exportados em lib/storyb... |
<!-- ADR-INDEX-END -->
