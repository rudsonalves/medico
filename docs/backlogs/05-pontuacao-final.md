# 05 — Cadastro dos jogadores e pontuação final

## Objetivo

Registrar nome e cor dos jogadores humanos no início da preparação e, ao encerrar a partida, conduzir uma sequência de perguntas para calcular e apresentar a pontuação final em um grid comparativo.

Referências: [arquitetura](../ARCHITECTURE.md), [regras dos bots](../BOT_RULES.md) e [manual](../manual/medico_rulebook_347449.pdf). Tarefas em [05-pontuacao-final-tasks.md](05-pontuacao-final-tasks.md).

## Preparação dos participantes

- Antes da seleção das cores dos bots, pedir o nome e a cor de cada jogador humano.
- Mostrar as quatro cores com a iconografia dos barbeiros; impedir a repetição de cores entre humanos, bots do aplicativo e Bot Padrão.
- Salvar nomes e cores na partida ativa, restaurá-los ao reabrir o aplicativo e incluí-los nas instruções e no resultado final quando pertinente.
- Preservar as combinações de participantes e a duração das partidas já definidas.

## Coleta da pontuação

Ao fim da última rodada e das disputas, apresentar uma pergunta por etapa com as entradas de todos os jogadores humanos na mesma página. Avançar para a próxima pergunta somente depois de mostrar as entradas de todos. Salvar cada resposta por jogador para permitir retomar e corrigir a contagem sem perder as anteriores. Bots do aplicativo e Bot Padrão interferem na partida, mas não pontuam. Usar os ícones preparados em [`assets/final_scoring`](../../assets/final_scoring) nas perguntas e no grid, e mostrar a composição do subtotal antes do resultado final.

| Parcela | Entrada e cálculo previstos |
| --- | --- |
| Trilha de pontos | Valor alcançado no tabuleiro. |
| Livros e tendas de mercado | Quantidade de livros (NL), quantidade de tendas completadas (NT) e subtotal `NL × NT`. |
| Instrumentos | Mostrar uma barra de até sete tipos distintos, ordenados pela entrada. Tocar em um espaço vazio abre a escolha do tipo. O instrumento escolhido aparece na barra com um balão sobreposto mostrando a quantidade; botões `+` acima e `−` abaixo alteram as cópias. Apenas o primeiro ou o último tipo pode chegar a zero e sair da barra; um tipo interno conserva pelo menos uma cópia. Cada cópia na posição recebe seu peso final: **3, 2, 1, 1, 2, 3, 4**. Exemplo: contagens `1, 3, 2` rendem `1×3 + 3×2 + 2×1 = 11` pontos. |
| Aprendizes | Somar os valores das posições ocupadas, na ordem de colocação: **0, 2, 3, 4, 5, 6**. Com quatro aprendizes: `0+2+3+4 = 9` pontos. Totais para 0 a 6 aprendizes: **0, 0, 2, 5, 9, 14, 20**. |
| Cartas | Cada carta vale `1 + número de marcadores de conhecimento (corujinhas) na posição de cartas`, limitada a duas corujinhas. Multiplicadores: **0 → ×1, 1 → ×2, 2 → ×3**. |
| Rods | 2 pontos por Rod prateada e 4 por Rod dourada. |
| Cartas de favor | 2 pontos por carta não usada. |
| Recursos | Contar moedas e remédios em um único contador; cada par concede um ponto: `floor(total de recursos / 2)`. |
| Coruja especialista | Com uma corujinha na posição Especialista, cada tipo com **três ou mais cópias** rende 5 pontos uma única vez. Seis cópias do mesmo tipo continuam rendendo 5 pontos. |

Os ícones disponíveis são `01-recipe_books_market_stalls.png`, `02-instruments.png`, `03-apprentice.png`, `04-letters.png`, `05-rods_of_asclepius.png`, `06-favors_cards.png`, `07-resources.png` e `08-specialist.png`.

## Controles de entrada

- Criar um contador visual compartilhado: botão `−` à esquerda, token do componente ao centro, botão `+` à direita. Um balão sobreposto ao token mostra a quantidade. Exibir o subtotal calculado junto à pergunta.
- Reutilizar esse contador para livros, tendas de mercado, aprendizes, cartas, Rods douradas, Rods prateadas, cartas de favor não usadas e o total de moedas e remédios. Os pares são calculados a partir desse total. Mostrar o aprendiz na cor do jogador.
- Para instrumentos, reutilizar a apresentação da barra já existente no jogo, adaptada à contagem final. O espaço vazio mostra `tool-00.png`; ao tocá-lo, o jogador escolhe um dos tipos ainda ausentes. Cada tipo ocupa automaticamente a próxima posição, com sua imagem e balão de quantidade. O `+` acima e o `−` abaixo alteram suas cópias; ao reduzir a zero, apenas um tipo na primeira ou na última posição é removido. A posição e a quantidade alimentam os pontos dos instrumentos e o bônus de Especialista.
- A apresentação deve continuar manipulável durante a revisão das respostas; mudanças atualizam os subtotais imediatamente.

## Resultado

- Exibir um grid com uma coluna por jogador e linhas para cada parcela e o total. Mostrar os nomes na vertical, de baixo para cima, para acomodar todos os jogadores.
- Permitir revisar e corrigir as respostas antes de encerrar a contagem. Recalcular os subtotais e o total após cada correção.
- Manter os resultados na partida salva para que a tela possa ser reaberta.
- Em telas estreitas, preservar o alinhamento das colunas e permitir consultar todas as parcelas.

## Decisões pendentes

- Nenhuma decisão de regra está pendente para a primeira implementação. A fórmula `NL × NT` é a escolha explícita deste projeto, mesmo sendo diferente da fórmula do manual.

## Critérios de aceite

- Nomes e cores humanos são registrados antes das cores dos bots, sem duplicações, e sobrevivem à retomada da partida.
- A sequência de perguntas pode ser interrompida, retomada e revisada sem duplicar nem perder respostas.
- Cada subtotal corresponde às entradas e às regras confirmadas; o bônus da coruja especialista depende da corujinha e das contagens de cópias por tipo.
- O grid final apresenta todas as parcelas e o total de cada jogador humano, com valores consistentes com as respostas salvas.
