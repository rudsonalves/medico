# 04 — Tarefas do início da partida e das ações dos bots

Referência: [backlog do início da partida](04-inicio-da-partida.md).

## Decisões

- [ ] Definir a ordem dos participantes e a primeira etapa da rodada, conforme a questão aberta em [BOT_RULES.md](../BOT_RULES.md).
- [ ] Definir onde os logs das decisões serão consultados durante o desenvolvimento e quais eventos precisam ficar registrados.

## Implementação

- [ ] Modelar número da rodada, participante da vez e etapa ativa, com identificadores estáveis no snapshot da partida.
- [ ] Conectar a conclusão do setup à abertura da primeira rodada e persistir a transição antes de apresentá-la.
- [ ] Restaurar a etapa ativa da partida na inicialização, sem repetir sorteios ou efeitos já confirmados.
- [ ] Exibir instruções de início da rodada que identifiquem claramente o participante e a ação física necessária.
- [ ] Gerar logs legíveis para abertura e salvamento, sem expor controles de estratégia ao jogador.

## Estado para as rodadas

- [ ] Definir o estado mínimo da rodada e de cada bot para executar as regras de [BOT_RULES.md](../BOT_RULES.md), incluindo destino e carta atuais, entregas, desvios do Entregador, ações já executadas e progresso dos demais componentes acompanhados.
- [ ] Registrar, por tipo, a disponibilidade das Rods dourada e prateada e as retiradas por bots e jogadores humanos. Definir uma entrada simples para as retiradas humanas.
- [ ] Persistir o estado após cada transição confirmada e restaurar a etapa pendente sem repetir sorteios ou efeitos.

## Destino e movimento

- [ ] Implementar a escolha de destino conforme a estratégia salva, respeitando cidades válidas e a carta atual.
- [ ] Para o Entregador, aplicar a progressão de 6/8, 7/8 e 8/8 em partidas de oito rodadas; e 6/9, 7/9, 8/9 e 9/9 em partidas de nove rodadas. Contar desvio apenas quando a decisão for não seguir a carta.
- [ ] Após a sexta rodada, se o Entregador ainda não tiver feito seis entregas, consultar a disponibilidade registrada da Rod de cartas. Sem peça disponível, passar a sortear destinos válidos.
- [ ] Definir o comportamento do Entregador após a sexta entrega e os casos sem carta atual ou com destino da carta inválido.
- [ ] Apresentar ao jogador a cidade de destino e as instruções físicas de movimento, sem delegar a escolha da cidade.

## Ações secundárias

- [ ] Implementar entrega de carta, venda de remédio, compra de livro e progresso dos livros conforme as regras documentadas.
- [ ] Resolver as decisões ainda abertas sobre escolha de livro e remédio e sobre espaços indisponíveis, antes de implementar esses casos.
- [ ] Atualizar entregas, livros, bancas, prestígio e Rods quando uma ação cumprir suas condições.

## Ações principais e disputas

- [ ] Implementar a escolha entre ações principais elegíveis pelos pesos documentados, com sorteio reproduzível.
- [ ] Resolver os casos ainda abertos de instrumentos disponíveis, tipos já possuídos e presença de outra figura na cidade.
- [ ] Registrar a ação principal do turno; ao vencer uma disputa, escolher uma ação adicional diferente, aplicar seus efeitos e atualizar o prestígio.
- [ ] Integrar a resolução das disputas ao fim da rodada e a retomada de etapas pendentes.
- [ ] Registrar em logs legíveis cada escolha do bot, os dados usados, o sorteio, os efeitos e o salvamento.

## Verificação

- [ ] Testar abertura a partir do setup confirmado, reabertura do aplicativo e ausência de transições duplicadas.
- [ ] Testar destinos, ações e disputas com aleatoriedade controlada, inclusive inelegibilidade, Rod indisponível e retomada de uma etapa pendente.
- [ ] Conferir que os logs mostram as decisões e o estado salvo sem substituir a instrução visível ao jogador.
- [ ] Executar as verificações de análise e testes relevantes do projeto.
