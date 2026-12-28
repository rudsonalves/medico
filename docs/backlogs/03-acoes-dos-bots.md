# 03 — Preparação das ações dos bots

## Objetivo

Preparar o estado e as regras necessários para que o aplicativo determine e acompanhe as ações dos bots durante as rodadas, com o mínimo de decisões exigidas dos jogadores. O primeiro passo é atribuir e salvar a estratégia interna de cada bot. Só depois serão implementadas as ações por rodada.

Referências: [regras dos bots](../BOT_RULES.md), [arquitetura](../ARCHITECTURE.md) e [persistência da partida](02-retomada-partida-sqflite.md).

## Princípios

- A estratégia é interna: o jogador não escolhe nem precisa declarar a estratégia de cada bot na preparação.
- O aplicativo escolhe destinos e ações a partir do estado que acompanha e de sorteios. Não pede ao jogador que procure cidades com instrumentos, bancas ou outras oportunidades.
- As instruções ao jogador tratam somente da manipulação dos componentes físicos e dos dados que o aplicativo não consegue observar.
- Cada decisão confirmada é salva antes de avançar. Retomar uma partida não sorteia novamente a estratégia nem repete ações.
- Os bots não recebem pontos de vitória. A contagem final de pontos da partida fica para uma discussão futura.

## Itens de trabalho

### 1. Estratégia de cada bot

- [ ] Definir o conjunto inicial de estratégias e a probabilidade de adoção de cada uma. A estratégia **Entregador** já tem sua regra de destino; a regra geral de 40% para a carta pode servir de base para outro perfil, mas sua adoção como estratégia ainda precisa ser decidida.
- [ ] Definir como sortear uma estratégia para cada bot com uma fonte de aleatoriedade controlável.
- [ ] Registrar a estratégia como atributo interno de cada bot no estado da partida e no snapshot persistido. Atribuí-la uma única vez e restaurá-la sem novo sorteio.
- [ ] Manter a estratégia fora das escolhas e do resumo apresentados ao jogador na preparação.
- [ ] Verificar o sorteio reproduzível, a persistência e a retomada da estratégia de cada bot.

### 2. Estado para as rodadas

- [ ] Definir o estado mínimo da rodada e de cada bot para executar as regras de [BOT_RULES.md](../BOT_RULES.md), incluindo destino e carta atuais, entregas, desvios do Entregador, ações já executadas e progresso dos demais componentes acompanhados.
- [ ] Registrar, por tipo, a disponibilidade das Rods dourada e prateada e as retiradas por bots e jogadores humanos. Definir uma entrada simples para as retiradas humanas.
- [ ] Persistir o estado após cada transição confirmada e restaurar a etapa pendente sem repetir sorteios ou efeitos.

### 3. Decisão de destino e movimento

- [ ] Implementar a escolha de destino conforme a estratégia salva, respeitando cidades válidas e a carta atual.
- [ ] Para o Entregador, aplicar a progressão de 6/8, 7/8 e 8/8 em partidas de oito rodadas; e 6/9, 7/9, 8/9 e 9/9 em partidas de nove rodadas. Contar desvio apenas quando a decisão for não seguir a carta.
- [ ] Após a sexta rodada, se o Entregador ainda não tiver feito seis entregas, consultar a disponibilidade registrada da Rod de cartas. Sem peça disponível, passar a sortear destinos válidos.
- [ ] Definir o comportamento do Entregador após a sexta entrega e os casos sem carta atual ou com destino da carta inválido.
- [ ] Apresentar ao jogador a cidade de destino e as instruções físicas de movimento, sem delegar a escolha da cidade.

### 4. Ações secundárias

- [ ] Implementar entrega de carta, venda de remédio, compra de livro e progresso dos livros conforme as regras documentadas.
- [ ] Resolver as decisões ainda abertas sobre escolha de livro e remédio e sobre espaços indisponíveis, antes de implementar esses casos.
- [ ] Atualizar entregas, livros, bancas, prestígio e Rods quando uma ação cumprir suas condições.

### 5. Ações principais e disputas

- [ ] Implementar a escolha entre ações principais elegíveis pelos pesos documentados, com sorteio reproduzível.
- [ ] Resolver os casos ainda abertos de instrumentos disponíveis, tipos já possuídos e presença de outra figura na cidade.
- [ ] Registrar a ação principal do turno; ao vencer uma disputa, escolher uma ação adicional diferente, aplicar seus efeitos e atualizar o prestígio.
- [ ] Integrar a resolução das disputas ao fim da rodada e a retomada de etapas pendentes.

## Critérios de aceite da primeira etapa

- Cada bot recebe uma estratégia interna exatamente uma vez, sem solicitação ao jogador.
- A estratégia é preservada ao fechar e reabrir o aplicativo e ao reconstruir a interface.
- Um sorteio com fonte de aleatoriedade controlada produz resultados reproduzíveis.
- Nenhuma ação por rodada é implementada antes de estar definido e persistido o atributo de estratégia de cada bot.
