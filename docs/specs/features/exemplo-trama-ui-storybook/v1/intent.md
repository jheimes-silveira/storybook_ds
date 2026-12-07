# INTENT – Showroom de Exemplo com Biblioteca de Design System

## 1. Identificação
- **Nome da Tarefa / Feature**: Showroom de Exemplo com Biblioteca de Design System (`exemplo-trama-ui-storybook`)
- **Autor**: Usuário
- **Data**: 2026-12-07
- **Status**: Aprovado
- **Relacionados**: [pre-refinement.md](pre-refinement.md), `docs/specs/features/tema-painel-device-preview/v1/intent.md`, `docs/specs/features/paineis-redimensionaveis-device-preview/v1/intent.md`

---

## 2. Contexto & Motivação
- **Problema atual**: O aplicativo de exemplo exibe hoje apenas um único componente isolado, sem menu lateral para navegar entre múltiplos componentes, sem demonstração integrada a uma biblioteca real de Design System e sem uma forma centralizada e visualmente coesa de testar múltiplos temas (claro e escuro) em toda a interface.
- **Urgência**: A biblioteca de Design System recém-publicada e os recursos recentes de personalização visual e redimensionamento de painéis do pré-visualizador já estão prontos, tornando este o momento ideal para validar e demonstrar a integração completa em um cenário realista.
- **Impacto de não fazer**: Mantenedores, desenvolvedores e avaliadores continuam sem um exemplo navegável que demonstre a experiência real de uso com múltiplos componentes e alternância unificada de temas claro/escuro, reduzindo a clareza do showroom como vitrine do produto.

---

## 3. Objetivo
- Transformar o aplicativo de exemplo em um showroom navegável integrado à biblioteca externa de Design System, permitindo testar múltiplos componentes e temas em tempo real.
- Disponibilizar navegação lateral retrátil e responsiva com acesso imediato ao primeiro componente, controle centralizado de 3 identidades de tema (cada uma em versão clara e escura sincronizada em toda a interface) e catálogo interativo de 5 componentes variados, preservando o exemplo de referência já existente.

---

## 4. Resultado Esperado
Ao abrir o aplicativo de exemplo, o usuário entra diretamente na visualização interativa do primeiro componente da biblioteca externa, acompanhado de um menu lateral construído com o componente de barra lateral da própria biblioteca. Nesse menu, o usuário consegue:
1. **Expandir ou esconder totalmente** o menu lateral (com um botão discreto para reabri-lo em telas largas, liberando o máximo de espaço para o pré-visualizador) e acessar o menu sob demanda em telas estreitas.
2. **Alternar entre 3 tipos diferentes de temas**, cada um com variação **clara e escura** (6 combinações ao todo), refletindo a mudança de forma sincronizada no menu lateral, no componente em teste e no painel de opções do pré-visualizador.
3. **Navegar entre 5 componentes variados** da biblioteca externa com controles interativos ricos de variantes e estados, além de acessar o componente de exemplo já existente em um grupo secundário de referência.

---

## 5. Restrições
- Escopo restrito ao aplicativo de exemplo; a biblioteca principal do projeto não deve sofrer alterações de contrato ou comportamento nesta entrega.
- O exemplo de referência já existente deve ser preservado em um grupo secundário do menu lateral, sem quebrar a documentação atual do projeto.
- Fora do escopo desta versão: tela inicial de boas-vindas separada, modo intermediário de barra lateral apenas com ícones, editor livre de cores em tempo real, busca no menu lateral, navegação por endereço de URL, persistência de tema entre sessões e componentes complexos de tabelas/calendários/sobreposições (adiados para versões futuras).

---

## 6. Checklist Final
- [x] INTENT descreve apenas O QUE / POR QUE
- [x] Objetivo claro e mensurável
- [x] Sem detalhes de implementação ou arquitetura
- [x] Resultado esperado específico
- [x] Restrições explícitas
- [x] Pronto para definição de SCOPE
