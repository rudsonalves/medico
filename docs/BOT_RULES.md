# Regras dos bots — rascunho

Este documento registra as decisões iniciais para os bots de Medico. As probabilidades e os procedimentos ainda não definidos serão refinados antes da implementação. Os bots usam os componentes físicos para ocupar espaços, consumir recursos e provocar disputas com os jogadores; **não recebem pontos de vitória**.

## Configuração da partida

- Ao iniciar, o aplicativo pergunta quantos jogadores humanos e quantos bots participarão da partida.
- As configurações previstas são: **um jogador humano com dois bots do aplicativo** ou **um bot do aplicativo e o Barbeiro neutro do manual**; **dois jogadores humanos com um bot do aplicativo** ou **o Barbeiro neutro**; **três jogadores humanos com um bot do aplicativo**.
- Cada bot recebe uma cor escolhida na preparação e um nome fictício.
- Cada bot começa com seu barbeiro em uma cidade sorteada entre as **seis cidades que não contêm o Medicus** e coloca ali um de seus aprendizes, como na preparação dos jogadores.
- Cada bot possui seu próprio marcador de prestígio.
- Cada bot dispõe de seis aprendizes. O primeiro é colocado no setup e não concede prestígio; o segundo concede 1 ponto, e cada um do terceiro ao sexto concede 2 pontos. O aplicativo soma esses pontos ao colocar o aprendiz e não oferece essa ação depois do sexto.
- Na preparação, após receber a carta de entrega inicial, registrar a cidade de destino indicada nela, que deve ser diferente da cidade inicial do bot. Registrar também os dois remédios exigidos pelo livro de receitas inicial, conforme os símbolos do componente físico. Não registrar um estoque de remédios.
- A duração considera o **total de participantes ativos (humanos + bots do aplicativo)**: **nove rodadas com três participantes** e **oito rodadas com dois ou quatro participantes**. O Barbeiro neutro não entra nessa conta.

Em cada rodada, o Medicus é acionado primeiro. Na primeira, seu meeple permanece na cidade sorteada durante o setup e seu marcador começa em 2 pontos de prestígio. A partir da segunda, ganha 2 pontos de prestígio e move para a próxima cidade adjacente no sentido horário. Em seguida, o aplicativo apresenta um botão com a imagem de cada bot disponível. O jogador aciona cada bot uma vez, em qualquer ordem; ao concluir o primeiro, o botão seguinte já aciona o bot restante. Com um único bot, apresenta apenas seu botão. Ao concluir o último bot, o botão de próxima rodada leva à resolução das disputas antes de abrir a rodada seguinte. O aplicativo não acompanha os turnos humanos no tabuleiro.

### Barbeiro neutro do manual

O Barbeiro neutro é separado dos perfis internos dos bots do aplicativo. No setup, escolha e registre sua cor entre as cores disponíveis, distinta das cores dos bots do aplicativo e dos jogadores humanos. Sorteie sua cidade inicial após a do Medicus, entre as cidades restantes. Coloque nele dois assistentes brancos e seu marcador em 2 de prestígio. O aplicativo embaralha e registra as sete cidades do baralho de movimento para que a sequência não mude ao reabrir a partida. A partir da rodada 2, mostra a próxima cidade e instrui mover o Barbeiro neutro, colocar o remédio correspondente no próximo espaço vazio da banca, pagar 1 moeda aos aprendizes alheios presentes e ganhar 2 de prestígio. Se a banca completar, devolva-a à caixa.

O Barbeiro neutro participa das disputas na própria cidade. Se vencer, perde 1 de prestígio e coloca um marcador de conhecimento na banca para o próximo vendedor. A vitória pode ser revertida antes de concluir as disputas. Quando não há bot do aplicativo, a tela permite seguir das instruções iniciais diretamente para as disputas.

## Destino e movimento

Na confirmação do setup, cada bot recebe por sorteio uma estratégia interna, sem escolha ou declaração do jogador. Os perfis iniciais são **Padrão** e **Entregador**, com chances iguais (50% cada). A estratégia é registrada na partida e não é sorteada novamente ao reabri-la. Partidas salvas antes desse atributo recebem o perfil Padrão, que reproduz a regra de destino já existente.

Para cada escolha de destino do bot Padrão, usar estes pesos:

| Destino | Peso |
| --- | ---: |
| Cidade indicada pela carta de entrega atual do bot | 40% |
| Uma cidade qualquer sorteada entre as cidades válidas, diferente da localização atual do bot | 60% |

O destino não pode ser a cidade onde o barbeiro do bot já está, salvo se uma regra específica permitir isso. No sorteio dos 60%, qualquer outra cidade pode sair, inclusive a cidade do Medicus ou a cidade da carta. Se a cidade da carta coincidir com a localização atual do bot, sortear entre as outras cidades válidas. Se o bot não tiver carta de entrega, usar somente o sorteio entre cidades válidas.

### Estratégia Entregador

O Entregador busca a Rod de **seis cartas entregues**. Em cada escolha de destino, usa a probabilidade abaixo para seguir a cidade da carta atual. Caso contrário, sorteia uma cidade válida diferente da localização atual, como na regra geral; esse sorteio também pode resultar na cidade da carta. Contar como **desvio** somente a decisão de não seguir a carta, mesmo que o destino sorteado coincida com ela.

| Rodadas da partida | Nenhum desvio | Um desvio | Dois desvios | Três desvios |
| --- | ---: | ---: | ---: | ---: |
| 8 | 6/8 | 7/8 | 8/8 | — |
| 9 | 6/9 | 7/9 | 8/9 | 9/9 |

O contador de desvios não é reduzido quando o bot segue a carta. Pelas probabilidades de 100%, não ocorre um terceiro desvio em oito rodadas nem um quarto em nove rodadas. Essas probabilidades orientam a escolha do destino; não garantem seis entregas. A entrega continua sujeita às regras da ação secundária e à disponibilidade de cartas. Se não houver carta atual, sortear uma cidade válida sem contar desvio.

Depois de concluída a **sexta rodada**, se o Entregador ainda não tiver entregue seis cartas, consultar o registro de disponibilidade da Rod de cartas. Se nenhuma peça estiver disponível, abandonar esse objetivo e passar a sortear destinos válidos nas rodadas restantes. Não é necessário perguntar novamente ao jogador sobre a disponibilidade. Após completar seis entregas, o bot também passa a sortear destinos válidos.

A escolha de destino não deve exigir que o jogador examine ferramentas, bancas ou outras oportunidades nas cidades: o aplicativo usa apenas dados já registrados e sorteios. Outros perfis podem ser definidos futuramente.

O caminho físico entre a cidade atual e o destino não é relevante para as decisões do bot. Cada bot tem dois espaços físicos na própria reserva, mantidos durante toda a partida. O aplicativo registra quantos desses espaços estão ocupados, sem registrar os tipos dos remédios. Não registra os espaços livres do mercado da cidade. Os remédios dos livros vêm da reserva do jogo e entram diretamente nos espaços indicados dos livros.

Durante o movimento, o bot tenta pegar e colocar remédios diretamente nos livros pela regra progressiva de 33,3%. Separadamente, tem 70% de chance de pegar **um** remédio da reserva do jogo e colocá-lo no espaço disponível mais à esquerda do mercado de destino. Se a ação secundária também levar ao mercado, a instrução de colocação aparece uma única vez. O aplicativo salva o sorteio antes de exibir as instruções. A indicação do livro mostra o remédio exigido no espaço a preencher com 80% de transparência.

## Prestígio e pontuação

- Os bots começam com **zero prestígio** e não recebem pontos automaticamente ao abrir uma rodada. Cada carta entregue concede **um ponto de prestígio**. Livros de receitas concluídos, aprendizes colocados e instrumentos também concedem o prestígio indicado em suas regras.
- O Medicus ganha **dois pontos de prestígio no início de cada rodada**, inclusive na primeira, e perde um ponto por disputa vencida.
- O prestígio participa das disputas no tabuleiro.
- Os bots não registram pontos de vitória nem participam da pontuação final.

## Fim de cada rodada: disputas de prestígio

O procedimento abaixo segue a seção **End of the Round** do manual, página 10:

1. Depois que todos terminarem seus turnos, verificar as cidades começando pela cidade do Medicus e seguindo no sentido horário.
2. Em cada cidade com pelo menos duas figuras (barbeiros ou Medicus), realizar uma disputa de prestígio. Aprendizes não contam como figuras nessa condição.
3. Vence a figura com mais prestígio. Em caso de empate, vence aquela cujo marcador estiver mais alto na trilha de prestígio. Os jogadores verificam essa ordem no tabuleiro físico e informam ao aplicativo quando um bot ou o Medicus vencer.
4. Quando um **bot** vence, recebe **uma ação principal adicional naquela cidade**, diferente da ação principal que realizou em seu turno, e perde um ponto de prestígio após executá-la. Quando o **Medicus** vence, perde um ponto de prestígio e coloca o marcador descrito abaixo.
5. Nas partidas com bots deste aplicativo, colocar **um marcador de conhecimento** na banca de mercado da cidade **somente quando o Medicus vencer**. Quem vender pelo menos um remédio nessa banca em seguida recebe o marcador. Se for um bot, retirar o marcador físico do jogo e aumentar seu total de marcadores obtidos, sem aplicar sua habilidade. O manual também prevê a colocação quando vence uma figura neutra, mas essa parte não se aplica aos bots aqui definidos.
6. Após verificar todas as cidades, passar o marcador de primeiro jogador no sentido horário e então verificar o fim da partida.

Os bots propostos aqui ocupam a posição de **barbeiros** nas disputas. Assim, quando um bot vence, ele faz a ação principal adicional e perde um prestígio, **sem colocar marcador de conhecimento**. Nesse modo, apenas uma vitória do Medicus disponibiliza o marcador na banca.

Para apoiar esse fluxo sem pedir o estado completo das figuras humanas, o aplicativo acompanha a localização e o prestígio dos bots, o prestígio e a cidade do Medicus, a ação principal usada por cada bot no turno, as vitórias já registradas na rodada e os marcadores de conhecimento pendentes nas bancas. Os jogadores resolvem fisicamente as demais disputas e confirmam somente vitórias ocorridas. A tela de disputas pode ser concluída sem registrar vitória. As cidades aparecem começando pela cidade do Medicus e seguindo no sentido horário. Cada vitória é registrada separadamente: o Medicus e um bot podem vencer disputas diferentes na mesma cidade, inclusive contra jogadores humanos. O aplicativo não presume quem foi o adversário. A ação adicional do bot aparece abaixo da escolha do vencedor, na mesma tela, e pode consumir recursos e cumprir uma condição de Rod. Se a ação não pedir dados, a seleção da vitória a registra imediatamente, sem botão adicional; a compra de instrumentos exige apenas o registro dos tipos obtidos. A escolha de vencedor pode ser revertida até concluir as disputas; a reversão desfaz os efeitos registrados da vitória, inclusive o marcador do Medicus ou os recursos, prestígio e Rod da ação adicional do bot. A presença de outra figura já é confirmada pela disputa, sem repetir a pergunta feita após o movimento normal do bot.

## Estado acompanhado por bot

Para ocupar o tabuleiro, retirar componentes de circulação e verificar as Rods of Asclepius, o aplicativo registra para cada bot:

| Dado | Uso |
| --- | --- |
| Localização do barbeiro e localizações dos aprendizes nas sete cidades | Aplicar ocupação e disputas; verificar aprendizes em cidades diferentes. |
| Instrumentos em posse, na ordem em que cada tipo apareceu e com o total de cópias por tipo | Calcular prestígio e contar tipos diferentes para a Rod. |
| Total de prestígio | Resolver disputas e verificar a Rod de prestígio. |
| Total de bancas de mercado obtidas | Verificar a Rod de bancas. |
| Livros de receitas abertos, remédios exigidos e espaços já preenchidos, além do total de livros concluídos | Solicitar os remédios certos, identificar a conclusão do livro e verificar a Rod de livros concluídos. |
| Destino da carta de entrega atual e total de cartas entregues | Verificar a entrega na cidade visitada, pedir nova carta e verificar a Rod de cartas. |
| Total de marcadores de conhecimento retirados pelo bot | Verificar a Rod de conhecimento; os efeitos dos marcadores não são usados. |
| Ação principal executada no turno | Excluir a mesma ação caso o bot ganhe uma disputa naquela rodada. |

O aplicativo registra, para cada tipo de Rod, se as peças **dourada e prateada** ainda estão disponíveis para as retiradas feitas pelos bots. Por enquanto, não registra Rods retiradas por jogadores humanos. Ao cumprir uma condição, o bot solicita a Rod correspondente apenas uma vez. Se houver peça disponível no registro, retira-se a dourada antes da prateada e o aplicativo registra a retirada; o bot consome a peça física sem receber seus pontos de vitória.

O aplicativo orienta qual Rod física o bot deve retirar quando ele cumpre uma condição.

| Condição para a Rod | Limiar do manual |
| --- | ---: |
| Cartas entregues | 6 |
| Prestígio | 15 |
| Marcadores de conhecimento | 5 |
| Tipos diferentes de instrumentos | 6 |
| Livros de receitas concluídos | 4 |
| Bancas de mercado obtidas | 5 |
| Aprendizes colocados em cidades diferentes, incluindo o inicial | 5 |

Os limiares acima vêm da seção **Rods of Asclepius** do manual, página 12. A posse de seis instrumentos iguais não cumpre a condição dos instrumentos; são necessários seis tipos diferentes.

## Ações secundárias

| Ação | Regra inicial |
| --- | --- |
| **Sell Remedies** | Quando esta for a ação secundária disponível pela prioridade abaixo, o bot coloca um remédio da reserva do jogo no espaço disponível mais à esquerda do mercado. Se a colocação já foi instruída pelo sorteio do movimento, não a repete. Se completar o mercado, recolhe seu token e o aplicativo aumenta o total de mercados atendidos. O bot não recebe nem controla dinheiro pela venda. |
| **Buy a Recipe Book** | O bot mantém até dois livros abertos. Começa com um e, quando houver um espaço livre, compra o livro do topo. Há sempre livro disponível para essa compra. |
| **Meet the Medicus** | O bot nunca realiza esta ação. |
| **Deliver a Letter** | O bot entrega a carta somente quando a carta em sua posse corresponde à cidade visitada. |

### Progresso dos livros de receitas durante o movimento

- O bot começa com **um livro aberto** e pode manter **até dois livros abertos** ao mesmo tempo. Se houver uma vaga, pega o livro do topo da oferta pela ação secundária **Buy a Recipe Book**.
- A chance inicial de pegar da reserva geral e colocar um remédio diretamente em um livro durante o movimento é **33,3%**.
- Se em uma jogada nenhum remédio for colocado, a chance para a jogada seguinte aumenta em mais **33,3 pontos percentuais**. Esse aumento se acumula até haver uma colocação.
- Ao atingir **99,9%**, o bot coloca **até dois remédios** nos livros nesta rodada, respeitando espaços e símbolos disponíveis. Se houver apenas um espaço livre compatível, preenche somente esse espaço. Após uma colocação, a chance volta ao valor inicial.
- Ao completar os dois espaços de um livro, o bot recebe imediatamente o prestígio indicado, move o livro para o conjunto de concluídos e, havendo vaga, pega um novo livro do topo. O total de livros concluídos é usado para a Rod correspondente.
- A carta de entrega atual é entregue apenas se corresponder à cidade visitada. O bot passa a ter uma nova carta da cidade, conforme a disponibilidade do tabuleiro e a regra de entrega do manual.

Ao registrar um livro novo, pedir ao usuário os remédios indicados em seus dois espaços. Em cada colocação, atualizar o espaço preenchido correspondente. Ao alcançar quatro livros concluídos, solicitar a Rod de livros uma única vez para aquele bot, seguindo a verificação física de disponibilidade descrita acima. Quando o bot chegar à cidade de destino da carta, solicitar a entrega, incrementar o total de cartas entregues e pedir ao usuário o destino da nova carta, diferente da cidade atual. Ao alcançar seis cartas entregues, solicitar a Rod de cartas uma única vez. Essas transições devem ser salvas antes de avançar a partida e não podem se repetir após reabrir o aplicativo.

Quando houver espaço para um segundo livro, o bot pega o livro do topo. Durante o movimento, preenche primeiro o espaço ainda vazio do primeiro livro aberto; depois, os do segundo. O jogador informa os símbolos do livro novo, sem escolher a ação do bot. O aplicativo calcula o prestígio de cada livro concluído: um ponto para dois remédios diferentes, dois pontos para remédios iguais. Ao entregar uma carta, o jogador informa o destino da próxima carta.

Na escolha das ações secundárias da cidade visitada, a prioridade é: entregar a carta correspondente; pegar o livro do topo quando houver menos de dois abertos; caso contrário, colocar um remédio da reserva do jogo no mercado. A entrega e a reposição imediata de um livro concluído podem ocorrer na mesma jogada. O bot nunca executa Meet the Medicus.
O aplicativo não solicita a escolha do remédio, do destino ou da ação do bot. Não consulta os espaços do mercado. Imediatamente após instruir a colocação de um remédio, pergunta se o mercado foi completado: ✓ confirma; ✕ indica que não. A resposta afeta somente o mercado e pode ser alterada durante o turno; as demais ações continuam visíveis e os dados já informados são preservados. A confirmação registra mais um mercado atendido, mostra a contagem atualizada e orienta recolher seu token. A reversão desfaz essa contagem e, se necessário, devolve a Rod de bancas à disponibilidade. Ao atingir cinco mercados, orienta recolher a Rod de bancas disponível. Cada mudança é salva para retomar a partida sem repetir seus efeitos. Probabilidades, sorteios e efeitos detalhados ficam nos logs técnicos, não na tela dos jogadores.

Na tela, cada ação apresenta o título em negrito e a instrução abaixo. Uma colocação no mercado aparece uma única vez mesmo quando o sorteio do movimento e a ação secundária coincidem. A resposta padrão para o mercado é ✕, portanto não exige interação para avançar. O botão de avanço permanece desabilitado até informar os dados exigidos pela carta, pelo livro e pela ação principal.

## Ações principais

O bot escolhe **uma ação principal por turno**. Se vencer uma disputa de prestígio, escolhe **mais uma ação principal**, diferente da ação executada no turno. A ação escolhida é registrada para aplicar essa restrição. A ação adicional pode consumir recursos e cumprir condições de Rod.

| Ação | Peso inicial e execução |
| --- | --- |
| **Buy Instruments** | Peso **40%**; peso **60%** quando houver outra figura na cidade. O bot pega um instrumento e, quando puder, um segundo se houver outra figura. Registra o tipo de cada instrumento, inclusive cópias de tipos já obtidos. |
| **Train an Apprentice** | Peso **50%** se o próximo aprendiz disponível custar 2; **30%** se custar 4; **10%** se custar 6 ou mais. Só é elegível se o bot ainda não tiver aprendiz na cidade e houver um aprendiz para colocar. |
| **Take a Favor Card** | Peso **30%**, quando houver carta disponível. O bot retira sempre a carta do topo e não aplica seu efeito; a ação apenas consome o recurso. |
| **Take Money** | Peso **10%**. O bot não controla seu dinheiro; a ação ocupa sua escolha principal sem alterar saldo. |

Os valores acima são **pesos para escolher uma única ação**, não testes independentes. Antes de cada escolha, retirar ações inelegíveis; numa ação de disputa, retirar também a ação usada no turno. Para cada ação restante, calcular `probabilidade = peso da ação / soma dos pesos elegíveis`. Essa normalização é repetida para a ação adicional de uma disputa. Por exemplo, com pesos 40, 50, 30 e 10, as chances normalizadas são 40/130, 50/130, 30/130 e 10/130.

Após mostrar o movimento do bot e antes de sortear a ação principal, o aplicativo pergunta se há outro barbeiro ou o Medicus na cidade. Usa a resposta para ponderar Buy Instruments. O aplicativo não consulta previamente a oferta da cidade; após a compra, o jogador registra os tipos efetivamente retirados por um diálogo de ícones. A coleção mostra somente os tipos coletados, da esquerda para a direita na ordem em que entraram; a posição é automática e não é escolhida pelo jogador. As posições 2, 4 e 6 concedem respectivamente 1, 2 e 1 ponto de prestígio por cópia do tipo naquela posição. Os totais de cópias são acompanhados por tipo. Por exemplo, as contagens `[1, 2, 1, 3, 0, 0, 0]` nas quatro primeiras posições concedem `2 × 1 + 3 × 2 = 8` pontos. O prestígio é atualizado pelo ganho adicional de cada compra, sem contabilizar novamente cópias anteriores. Ao completar seis tipos diferentes, o bot pode recolher a Rod de instrumentos disponível. Não há botão de indisponibilidade da ação.

## Questões para refinamento

- Avaliar futuramente a contagem final dos pontos da partida no aplicativo; a ideia ainda não faz parte das regras dos bots.
