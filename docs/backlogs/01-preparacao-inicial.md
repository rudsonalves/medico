# 01 — Preparação inicial da partida

## Objetivo

Substituir a tela de prévia exibida após a animação de abertura por um fluxo de preparação que configure jogadores humanos e bots e produza o estado inicial da partida. O aplicativo deve orientar a colocação dos componentes no tabuleiro físico. O comportamento dos bots durante as rodadas fica para os próximos itens.

Referências: [regras dos bots](../BOT_RULES.md), [arquitetura](../ARCHITECTURE.md) e [manual](../manual/medico_rulebook_347449.pdf), especialmente as páginas 5 a 7.

## Escopo

### Participantes

A primeira escolha da preparação é a quantidade de jogadores humanos, entre **1 e 3**. Com **1 humano**, a partida tem automaticamente **2 bots**. Com **3 humanos**, tem automaticamente **1 bot**. Somente com **2 humanos** o jogador escolhe entre **1 ou 2 bots**. A duração considera o total de participantes: **9 rodadas com 3** e **8 rodadas com 4**.

### Cores dos bots

Depois de definida a quantidade de humanos e bots, o usuário escolhe a cor de cada bot entre as cores ainda livres na partida. Os botões de seleção mostram apenas as imagens dos barbeiros em `assets/barbers/blue.png`, `green.png`, `red.png` e `yellow.png`. O aplicativo impede que dois bots recebam a mesma cor; as cores dos humanos não são registradas. Os bots recebem nomes fictícios distintos para identificação na interface.

### Cidades iniciais

Após a escolha das cores, o aplicativo sorteia a cidade inicial do **Medicus** e a de **cada bot**. As sete cidades têm identificadores internos estáveis. A interface identifica as cidades somente pelas bandeiras em `assets/locations/city-01.png` a `city-07.png`, sem rótulos como “Cidade 1”. O sorteio dos bots exclui a cidade do Medicus e não repete uma cidade já ocupada por outro barbeiro. O Medicus é representado pela imagem `assets/barbers/medicus.png`. Os sorteios devem admitir uma fonte de aleatoriedade controlável para serem reproduzidos em testes.

### Componentes dos bots

Depois de mostrar as cidades iniciais, o aplicativo orienta o usuário a separar e colocar os componentes de cada bot. Cada bot começa com seu barbeiro e **um aprendiz na mesma cidade**, marcador de prestígio inicial, carta de entrega obtida na cidade de partida e um livro de receitas inicial. O aplicativo guarda apenas o necessário para as ações futuras e apresenta uma orientação por bot, usando sua cor e seu nome para identificar as peças.

### Interface e início da partida

A tela de preparação substitui a prévia atual após a animação de abertura, preservando o tema e o fundo ilustrado. A sequência é: **quantidade de humanos e bots → cores dos bots → sorteio e apresentação das cidades → orientação dos componentes**. Antes do início, apresenta um resumo dos participantes, cores, nomes dos bots, cidades sorteadas, peças a colocar e quantidade de rodadas. A configuração pode ser corrigida até a confirmação. Após confirmar, o estado inicial é criado uma única vez; reconstruir a tela não refaz sorteios.

## Critérios de aceite

- A escolha inicial aceita 1, 2 ou 3 humanos. A opção para escolher a quantidade de bots aparece somente quando são selecionados 2 humanos; com 1 ou 3 humanos, a quantidade de bots é definida automaticamente.
- As únicas combinações possíveis são 1 humano + 2 bots, 2 humanos + 1 ou 2 bots e 3 humanos + 1 bot.
- A escolha das cores dos bots vem depois da quantidade de participantes e usa as imagens dos barbeiros por cor. O aplicativo impede cores repetidas entre bots e orienta o usuário a escolher cores não usadas pelos humanos; cada bot tem nome e cor visíveis no resumo.
- O aplicativo sorteia as cidades do Medicus e dos bots após a escolha das cores, mostra suas bandeiras correspondentes e usa a imagem própria do Medicus para identificá-lo.
- Nenhum bot começa na cidade do Medicus nem compartilha a cidade inicial com outro barbeiro.
- Cada bot começa com um barbeiro e um aprendiz na cidade sorteada, prestígio inicial registrado, uma carta de entrega e um livro de receitas.
- A quantidade de rodadas é 9 para as configurações com 3 participantes e 8 para as com 4.
- Com a mesma sequência aleatória de teste e a mesma configuração, o estado inicial é reproduzível. Reabrir ou reconstruir a tela não altera um sorteio já confirmado.
- A tela orienta as ações físicas necessárias sem exigir que o aplicativo controle dinheiro, remédios ou pontos de vitória dos bots.
- A orientação para separar e colocar os componentes aparece depois da apresentação das cidades sorteadas.

## Decisões de implementação

- O aplicativo solicita somente as cores dos bots. O usuário verifica no jogo físico quais cores estão livres.
- Primeiro é sorteada a cidade do Medicus; em seguida, as cidades dos bots, sem repetição. Os humanos escolhem suas cidades entre as restantes no tabuleiro físico, sem registrá-las no aplicativo.
- O estado inicial registra, para cada bot, o destino da carta de entrega inicial (diferente da cidade do bot) e os dois remédios exigidos pelo livro de receitas inicial. Os componentes continuam no tabuleiro físico; o aplicativo não controla estoque de remédios.
