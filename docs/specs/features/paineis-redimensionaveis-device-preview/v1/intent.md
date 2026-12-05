# INTENT – Painéis Redimensionáveis no Preview de Dispositivo

## 1. Identificação
- **Nome da Tarefa / Feature**: Painéis Redimensionáveis no Preview de Dispositivo
- **Autor**: Usuário
- **Data**: 2026-12-05
- **Status**: Aprovado
- **Relacionados**: [pre-refinement.md](pre-refinement.md)

---

## 2. Contexto & Motivação
- **Problema atual**: Na visão principal de preview de dispositivo, os dois painéis laterais de configuração (painel de atributos/edição à esquerda e painel de configurações do dispositivo à direita) possuem larguras fixas. Ao inspecionar componentes com muitos atributos extensos, o painel lateral fica apertado; ao inspecionar telas maiores no preview central, os painéis laterais fixos reduzem o espaço útil de visualização.
- **Por que fazer agora**: O projeto já conta com um componente interno de redimensionamento de painéis pronto para ser integrado, permitindo desbloquear imediatamente uma experiência mais flexível de inspeção e edição sem retrabalho de base.
- **Impacto de não fazer**: Desenvolvedores e designers continuam presos a proporções fixas ao testar componentes em diferentes tamanhos de tela, perdendo produtividade e conforto visual no uso diário da ferramenta, e times consumidores do pacote ficam sem controle sobre as dimensões e limites dos painéis em seus ambientes.

---

## 3. Objetivo
- Permitir que o usuário redimensione livremente e de forma responsiva ambos os painéis laterais de configuração em torno do preview central de dispositivo, utilizando o componente interno de redimensionamento existente no projeto.
- Oferecer persistência em cache das proporções escolhidas pelo usuário, restauração rápida ao padrão e controle programático opcional de proporções e limites para quem consome o pacote, acompanhado de documentação clara de uso.

---

## 4. Resultado Esperado
Ao abrir a visão de preview de dispositivo em telas largas:
- Ambos os painéis laterais (esquerda e direita) exibem divisórias interativas que permitem ao usuário ajustar suas larguras livremente até o que a tela permitir, partindo das proporções atuais como padrão inicial.
- Os três blocos (painel esquerdo, preview central e painel direito) respeitam mínimos funcionais de segurança para que os controles internos nunca quebrem nem o preview desapareça por acidente, e o conteúdo de cada painel se adapta responsivamente à largura escolhida.
- Ao redimensionar a janela do navegador ou aplicativo, o layout continua responsivo; abaixo do ponto de quebra para telas estreitas, o comportamento compacto atual permanece inalterado.
- Ao recolher (colapsar) qualquer painel lateral, o espaço livre é redistribuído responsivamente; ao reabrir, o painel retoma a última proporção usada.
- As proporções ajustadas pelo usuário permanecem salvas em cache persistente entre recarregamentos e reinícios da aplicação. Um duplo clique na divisória restaura as proporções padrão apenas dos painéis atualmente visíveis, mantendo eventual painel recolhido no estado colapsado.
- Quem consome o pacote pode, opcionalmente, configurar programaticamente as proporções e limites dos painéis por meio de um modelo de configuração e de uma opção de uso em tela completa (ativa por padrão). Quando essa opção está ativa, o layout opera de forma fluida ocupando toda a tela; quando desativada, o layout aplica as dimensões e limites definidos no modelo — respeitando eventual valor salvo em cache desde que esteja dentro dos limites configurados (ajustando para o limite ou padrão configurado caso contrário).
- A documentação principal do projeto descreve de forma clara como configurar essa opção de tela completa e o modelo de proporções e limites.

---

## 5. Restrições
- O redimensionamento deve ser provido a partir do componente interno de redimensionamento já existente no projeto (sem criar um mecanismo paralelo).
- Deve existir mínimo funcional de segurança nos três blocos — não é permitido arrastar um painel até desaparecer completamente (o ocultamento total continua sendo feito pela ação de colapsar).
- O comportamento compacto para telas estreitas deve ser preservado sem redesenho.
- Fora do escopo desta versão: recolhimento automático por arraste (snap-to-collapse), redimensionamento do container externo da ferramenta inteira e redimensionamento vertical da área de visualização de código.
- A opção de uso em tela completa deve ser ativa por padrão para garantir compatibilidade retroativa sem exigir configuração adicional de quem já utiliza o pacote.

---

## 6. Checklist Final
- [x] INTENT descreve apenas O QUE / POR QUE
- [x] Objetivo claro e mensurável
- [x] Sem detalhes de implementação ou arquitetura
- [x] Resultado esperado específico
- [x] Restrições explícitas
- [x] Pronto para definição de SCOPE
