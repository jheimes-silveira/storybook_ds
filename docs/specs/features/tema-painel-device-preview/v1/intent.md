# INTENT – Tema customizável da janela de opções do pré-visualizador de componentes

## 1. Identificação
- **Nome da Tarefa / Feature**: Tema customizável da janela de opções do pré-visualizador de componentes (`tema-painel-device-preview`)
- **Autor**: Usuário + Product Discovery Partner
- **Data**: 2026-12-05
- **Status**: Aprovado
- **Relacionados**: `docs/specs/features/tema-painel-device-preview/v1/pre-refinement.md`; feature adjacente `paineis-redimensionaveis-device-preview/v1`

---

## 2. Contexto & Motivação
- **Dor atual**: a janela de opções (painéis laterais de ferramentas) abre com aparência escura por padrão e não oferece um modelo dedicado para customizar sua identidade visual (cores, bordas, estilo/tipografia, cor de fundo e linha divisória). Além disso, o campo de seleção de dispositivo não pode ser recolhido/expandido.
- **Urgência**: times que publicam o showroom de um Design System querem que a janela de opções combine com a identidade visual do produto; hoje isso não é possível sem alterar o código interno do pacote.
- **Custo de não fazer**: consumidores permanecem presos ao visual escuro e ao seletor de dispositivo sempre aberto, reduzindo a consistência visual e a apresentação profissional do showroom.

---

## 3. Objetivo
- Existir um modelo de tema público e dedicado que permita customizar a janela de opções dos dois painéis laterais — cores, bordas, estilo/tipografia, cor de fundo e linha divisória liga/desliga.
- A janela de opções abrir no tema claro por padrão, com possibilidade explícita de escolher o escuro.
- O campo de seleção de dispositivo poder ser recolhido/expandido ao clique, com visual personalizável pelo modelo.
- O README documentar como usar e como criar o modelo de tema, incluindo todas as opções e o efeito de cada uma.

---

## 4. Resultado Esperado
Ao abrir o showroom, a janela de opções aparece no tema claro. O consumidor consegue aplicar um modelo de tema documentado para ajustar fundo, cores, bordas, tipografia e a presença da linha divisória, vendo o efeito refletido imediatamente na janela dos dois painéis laterais. Clicar no campo de seleção de dispositivo alterna entre mostrar e ocultar as opções. E o README apresenta uma seção com exemplo de uso e uma tabela descrevendo o efeito de cada opção do modelo.

---

## 5. Restrições
- O tema padrão da janela de opções deve ser claro.
- O modelo de tema deve cobrir os dois painéis laterais (esquerdo e direito).
- O README deve incluir a forma de usar e de criar o modelo, com todas as opções e seus efeitos documentados.
- O campo de seleção de dispositivo deve alternar entre mostrar e ocultar as opções ao clique.
- Deve ser possível personalizar, pelo modelo, a cor de fundo e a presença (liga/desliga) da linha divisória.
- **Fora desta versão**: seguir automaticamente o brilho do app; toggle de estado inicial; submodelos granulares por seção; persistir o estado aberto/fechado do seletor entre sessões; documento de tema em arquivo separado.

---

## 6. Checklist Final
- [x] INTENT descreve apenas O QUE / POR QUE
- [x] Objetivo claro e mensurável
- [x] Sem detalhes de implementação ou arquitetura
- [x] Resultado esperado específico
- [x] Restrições explícitas
- [x] Pronto para definição de SCOPE
