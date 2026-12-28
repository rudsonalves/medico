# 04 — Tarefas do início da partida e das ações dos bots

Referência: [backlog do início da partida](04-inicio-da-partida.md).

## Decisões

- [x] Definir a ordem dos participantes e a primeira etapa da rodada, conforme a questão aberta em [BOT_RULES.md](../BOT_RULES.md).
- [x] Definir onde os logs das decisões serão consultados durante o desenvolvimento e quais eventos precisam ficar registrados.

## Implementação

- [x] Modelar número da rodada, participante da vez e etapa ativa, com identificadores estáveis no snapshot da partida.
- [x] Conectar a conclusão do setup à abertura da primeira rodada e persistir a transição antes de apresentá-la.
- [x] Restaurar a etapa ativa da partida na inicialização, sem repetir sorteios ou efeitos já confirmados.
- [x] Exibir instruções de início da rodada que identifiquem claramente o participante e a ação física necessária.
- [x] Gerar logs legíveis para abertura e salvamento, sem expor controles de estratégia ao jogador.

## Estado para as rodadas

- [x] Definir o estado mínimo da rodada e de cada bot para executar as regras de [BOT_RULES.md](../BOT_RULES.md), incluindo destino e carta atuais, entregas, desvios do Entregador, ações já executadas e progresso dos demais componentes acompanhados.
- [x] Registrar, por tipo, a disponibilidade das Rods dourada e prateada e as retiradas por bots e jogadores humanos. Definir uma entrada simples para as retiradas humanas.
- [x] Persistir o estado após cada transição confirmada e restaurar a etapa pendente sem repetir sorteios ou efeitos.

## Destino e movimento

- [x] Implementar a escolha de destino conforme a estratégia salva, respeitando cidades válidas e a carta atual.
- [x] Para o Entregador, aplicar a progressão de 6/8, 7/8 e 8/8 em partidas de oito rodadas; e 6/9, 7/9, 8/9 e 9/9 em partidas de nove rodadas. Contar desvio apenas quando a decisão for não seguir a carta.
- [x] Após a sexta rodada, se o Entregador ainda não tiver feito seis entregas, consultar a disponibilidade registrada da Rod de cartas. Sem peça disponível, passar a sortear destinos válidos.
- [x] Definir o comportamento do Entregador após a sexta entrega e os casos sem carta atual ou com destino da carta inválido.
- [x] Apresentar ao jogador a cidade de destino e as instruções físicas de movimento, sem delegar a escolha da cidade.

## Ações secundárias

- [x] Implementar entrega de carta, venda de remédio, compra de livro e progresso dos livros conforme as regras documentadas.
- [x] Resolver as decisões ainda abertas sobre escolha de livro e remédio e sobre espaços indisponíveis, antes de implementar esses casos.
- [x] Atualizar entregas, livros, bancas, prestígio e Rods quando uma ação cumprir suas condições.

## Ações principais e disputas

- [x] Implementar a escolha entre ações principais elegíveis pelos pesos documentados, com sorteio reproduzível.
- [x] Resolver os casos ainda abertos de instrumentos disponíveis, tipos já possuídos e presença de outra figura na cidade.
- [x] Registrar a ação principal do turno; ao vencer uma disputa, escolher uma ação adicional diferente, aplicar seus efeitos e atualizar o prestígio.
- [x] Integrar a resolução das disputas ao fim da rodada e a retomada de etapas pendentes.
- [x] Registrar em logs legíveis cada escolha do bot, os dados usados, o sorteio, os efeitos e o salvamento.

## Verificação

- [x] Testar abertura a partir do setup confirmado, reabertura do aplicativo e ausência de transições duplicadas.
- [x] Testar destinos, ações e disputas com aleatoriedade controlada, inclusive inelegibilidade, Rod indisponível e retomada de uma etapa pendente.
- [x] Conferir que os logs mostram as decisões e o estado salvo sem substituir a instrução visível ao jogador.
- [x] Executar as verificações de análise e testes relevantes do projeto.
