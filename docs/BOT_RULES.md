# Regras dos bots — rascunho

Este documento registra as decisões iniciais para os bots de Medico. As probabilidades e os procedimentos ainda não definidos serão refinados antes da implementação. Os bots usam os componentes físicos para ocupar espaços, consumir recursos e provocar disputas com os jogadores; **não recebem pontos de vitória**.

## Configuração da partida

- Ao iniciar, o aplicativo pergunta quantos jogadores humanos e quantos bots participarão da partida.
- As configurações previstas são: **um jogador humano com dois bots**; **dois jogadores humanos com um ou dois bots**; **três jogadores humanos com um bot**.
- Cada bot recebe uma cor escolhida na preparação e um nome fictício.
- Cada bot começa com seu barbeiro em uma cidade sorteada entre as **seis cidades que não contêm o Medicus** e coloca ali um de seus aprendizes, como na preparação dos jogadores.
- Cada bot possui seu próprio marcador de prestígio.
- Na preparação, após receber a carta de entrega inicial, registrar a cidade de destino indicada nela, que deve ser diferente da cidade inicial do bot. Registrar também os dois remédios exigidos pelo livro de receitas inicial, conforme os símbolos do componente físico. Não registrar um estoque de remédios.
- A duração considera o **total de participantes (humanos + bots)**: **nove rodadas com três participantes** e **oito rodadas com quatro participantes**.

Em cada rodada, o Medicus é acionado primeiro. Os jogadores acionam os bots, sempre na ordem bot 1 e depois bot 2 quando houver dois bots. Após confirmar que todos os turnos humanos terminaram, resolvem-se as disputas. O aplicativo não determina a ordem dos turnos humanos no tabuleiro.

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

O caminho físico entre a cidade atual e o destino não é relevante para as decisões do bot. Cada bot tem dois espaços físicos de reserva para remédios destinados à venda, mantidos durante toda a partida. O aplicativo não conta esses espaços nem registra os tipos dos remédios. Os remédios dos livros vêm da reserva geral e entram diretamente nos espaços indicados dos livros.

Durante o movimento, o bot executa nesta ordem: se não tiver remédio para venda na reserva física, pega o remédio do primeiro espaço livre da banca da cidade de destino e o guarda; tenta pegar e colocar remédios diretamente nos livros pela regra progressiva de 33,3%; e tem 70% de chance de pegar mais um remédio para o próximo espaço livre da banca de destino, somente se houver espaço em sua reserva física. O aplicativo salva o sorteio antes de exibir a instrução. O jogador executa as condições físicas sem informar ao aplicativo quantos remédios foram coletados.

## Prestígio e pontuação

- Cada bot ganha **um ponto de prestígio por rodada**. Livros de receitas concluídos concedem também o prestígio indicado neles; com dois livros concluídos, o ganho da rodada pode chegar a cinco pontos.
- O prestígio participa das disputas no tabuleiro.
- Os bots não registram pontos de vitória nem participam da pontuação final.

## Fim de cada rodada: disputas de prestígio

O procedimento abaixo segue a seção **End of the Round** do manual, página 10:

1. Depois que todos terminarem seus turnos, verificar as cidades começando pela cidade do Medicus e seguindo no sentido horário.
2. Em cada cidade com pelo menos duas figuras (barbeiros ou Medicus), realizar uma disputa de prestígio. Aprendizes não contam como figuras nessa condição.
3. Vence a figura com mais prestígio. Em caso de empate, vence aquela cujo marcador estiver mais alto na trilha de prestígio. Os jogadores verificam essa ordem no tabuleiro físico e informam ao aplicativo quando um bot ou o Medicus vencer.
4. O vencedor recebe **uma ação principal adicional naquela cidade**, diferente da ação principal que realizou em seu turno. Quando o vencedor for um bot, a escolha dessa ação usa suas regras de ações principais e deve respeitar essa restrição.
5. Depois de resolver a ação adicional, o vencedor perde **um ponto de prestígio**, inclusive se for o Medicus.
6. Nas partidas com bots deste aplicativo, colocar **um marcador de conhecimento** na banca de mercado da cidade **somente quando o Medicus vencer**. Quem vender pelo menos um remédio nessa banca em seguida recebe o marcador. Se for um bot, retirar o marcador físico do jogo e aumentar seu total de marcadores obtidos, sem aplicar sua habilidade. O manual também prevê a colocação quando vence uma figura neutra, mas essa parte não se aplica aos bots aqui definidos.
7. Após verificar todas as cidades, passar o marcador de primeiro jogador no sentido horário e então verificar o fim da partida.

Os bots propostos aqui ocupam a posição de **barbeiros** nas disputas. Assim, quando um bot vence, ele faz a ação principal adicional e perde um prestígio, **sem colocar marcador de conhecimento**. Nesse modo, apenas uma vitória do Medicus disponibiliza o marcador na banca.

Para apoiar esse fluxo sem pedir o estado completo das figuras humanas, o aplicativo acompanha a localização e o prestígio dos bots, a ação principal usada por cada bot no turno, as vitórias de bots já registradas na rodada e os marcadores de conhecimento pendentes nas bancas. Os jogadores resolvem fisicamente as demais disputas e a ação adicional do Medicus. A ação adicional de um bot também pode consumir recursos e cumprir uma condição de Rod.

## Estado acompanhado por bot

Para ocupar o tabuleiro, retirar componentes de circulação e verificar as Rods of Asclepius, o aplicativo registra para cada bot:

| Dado | Uso |
| --- | --- |
| Localização do barbeiro e localizações dos aprendizes nas sete cidades | Aplicar ocupação e disputas; verificar aprendizes em cidades diferentes. |
| Instrumentos em posse, com seus tipos e cópias | Manter os instrumentos retirados de circulação e contar tipos diferentes. |
| Total de prestígio | Resolver disputas e verificar a Rod de prestígio. |
| Total de bancas de mercado obtidas | Verificar a Rod de bancas. |
| Livros de receitas abertos, remédios exigidos e espaços já preenchidos, além do total de livros concluídos | Solicitar os remédios certos, identificar a conclusão do livro e verificar a Rod de livros concluídos. |
| Destino da carta de entrega atual e total de cartas entregues | Verificar a entrega na cidade visitada, pedir nova carta e verificar a Rod de cartas. |
| Total de marcadores de conhecimento retirados pelo bot | Verificar a Rod de conhecimento; os efeitos dos marcadores não são usados. |
| Ação principal executada no turno | Excluir a mesma ação caso o bot ganhe uma disputa naquela rodada. |

O aplicativo registra, para cada tipo de Rod, se as peças **dourada e prateada** ainda estão disponíveis. Registra também a retirada de Rods por jogadores humanos e bots, para manter esse estado atualizado. Ao cumprir uma condição, o bot solicita a Rod correspondente apenas uma vez. Se houver peça disponível, retira-se a dourada antes da prateada e o aplicativo registra a retirada; o bot consome a peça física sem receber seus pontos de vitória. A interface para registrar Rods retiradas por humanos deve exigir o mínimo de trabalho possível.

O aplicativo mostra no registro da partida qual Rod física o bot deve retirar. O jogador informa a retirada de uma Rod humana escolhendo apenas sua condição; a cor decorre da disponibilidade registrada.

| Condição para a Rod | Limiar do manual |
| --- | ---: |
| Cartas entregues | 6 |
| Prestígio | 15 |
| Marcadores de conhecimento | 5 |
| Tipos diferentes de instrumentos | 6 |
| Livros de receitas concluídos | 4 |
| Bancas de mercado obtidas | 5 |
| Cidades diferentes com aprendizes | 5 |

Os limiares acima vêm da seção **Rods of Asclepius** do manual, página 12. A posse de seis instrumentos iguais não cumpre a condição dos instrumentos; são necessários seis tipos diferentes.

## Ações secundárias

| Ação | Regra inicial |
| --- | --- |
| **Sell Remedies** | Quando esta for a ação secundária disponível pela prioridade abaixo, o bot vende um ou mais remédios de sua reserva física conforme os espaços livres da banca. Se completar as vendas da banca, recolhe o token Market Stall e o aplicativo aumenta seu total de bancas obtidas. O bot não recebe nem controla dinheiro pela venda. |
| **Buy a Recipe Book** | O bot mantém até dois livros abertos. Começa com um e, quando houver um espaço livre, compra um novo livro disponível. |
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

Quando houver espaço para um segundo livro, o bot pega o livro do topo. Durante o movimento, preenche primeiro o espaço ainda vazio do primeiro livro aberto; depois, os do segundo. O jogador informa os símbolos do livro novo e o prestígio de cada livro concluído, sem escolher a ação do bot. Se não houver o remédio exigido na reserva, registra a indisponibilidade e não preenche espaços nessa jogada. Se não houver nova carta ou livro disponível, registra a ausência e continua sem o componente.

Na escolha das ações secundárias da cidade visitada, a prioridade é: entregar a carta correspondente; pegar um livro quando houver menos de dois abertos e um livro disponível; caso contrário, vender remédios da reserva física na banca. A entrega e a reposição imediata de um livro concluído podem ocorrer na mesma jogada. O bot nunca executa Meet the Medicus.
O aplicativo não solicita a escolha do remédio, do destino ou da ação do bot e não acompanha os espaços da reserva ou da banca. Após vender, o jogador confirma apenas se a banca foi completada; nesse caso recolhe o token e o aplicativo registra mais uma barraca para verificar as Rods.

## Ações principais

O bot escolhe **uma ação principal por turno**. Se vencer uma disputa de prestígio, escolhe **mais uma ação principal**, diferente da ação executada no turno. A ação escolhida é registrada para aplicar essa restrição. A ação adicional pode consumir recursos e cumprir condições de Rod.

| Ação | Peso inicial e execução |
| --- | --- |
| **Buy Instruments** | Peso **40%** quando há pelo menos um instrumento disponível de tipo ainda ausente da coleção do bot; peso **60%** quando também houver outra figura na cidade e dois instrumentos disponíveis de tipos ainda ausentes. O bot pega dois instrumentos se puder. Os instrumentos retirados são registrados em sua posse. |
| **Train an Apprentice** | Peso **50%** se o próximo aprendiz disponível custar 2; **30%** se custar 4; **10%** se custar 6 ou mais. Só é elegível se o bot ainda não tiver aprendiz na cidade e houver um aprendiz para colocar. |
| **Take a Favor Card** | Peso **30%**, quando houver carta disponível. O bot retira sempre a carta do topo e não aplica seu efeito; a ação apenas consome o recurso. |
| **Take Money** | Peso **10%**. O bot não controla seu dinheiro; a ação ocupa sua escolha principal sem alterar saldo. |

Os valores acima são **pesos para escolher uma única ação**, não testes independentes. Antes de cada escolha, retirar ações inelegíveis; numa ação de disputa, retirar também a ação usada no turno. Para cada ação restante, calcular `probabilidade = peso da ação / soma dos pesos elegíveis`. Essa normalização é repetida para a ação adicional de uma disputa. Por exemplo, com pesos 40, 50, 30 e 10, as chances normalizadas são 40/130, 50/130, 30/130 e 10/130.

O aplicativo não consulta previamente a oferta da cidade. Usa os tipos já registrados para ponderar Buy Instruments e a presença de outras figuras que acompanha. Se uma ação sorteada não puder ser executada com os componentes físicos disponíveis, o jogador sinaliza a indisponibilidade e o aplicativo sorteia outra ação entre as restantes. Após a compra, o jogador registra somente o tipo dos instrumentos efetivamente retirados. A condição de peso 60% considera outra figura conhecida na cidade (barbeiro bot ou Medicus na cidade inicial registrada); a presença de barbeiros humanos ou o movimento posterior do Medicus não é acompanhada automaticamente.

## Questões para refinamento

- Refinar como o aplicativo acompanhará a posição do Medicus após a primeira rodada e a presença de figuras humanas para aplicar o peso 60% de Buy Instruments sem aumentar o trabalho do jogador.
- Avaliar futuramente a contagem final dos pontos da partida no aplicativo; a ideia ainda não faz parte das regras dos bots.
