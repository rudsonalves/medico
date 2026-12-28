# 04 — Início da partida e ações dos bots

## Objetivo

Após a preparação confirmada, abrir a primeira rodada a partir da partida ativa salva e acompanhar as decisões e ações dos bots ao longo da partida. A estratégia de cada bot já deve estar atribuída e persistida pelo [backlog do setup](03-estrategias-no-setup.md).

Referências: [regras dos bots](../BOT_RULES.md), [arquitetura](../ARCHITECTURE.md) e [persistência da partida](closed/02-retomada-partida-sqflite.md). Tarefas em [04-inicio-da-partida-tasks.md](04-inicio-da-partida-tasks.md).

## Escopo

- Definir o estado inicial da primeira rodada e a etapa ativa, incluindo o participante da vez conforme a ordem de jogo que ainda precisa ser definida.
- Ao confirmar a preparação, salvar a transição para a partida iniciada antes de apresentar a primeira rodada. Ao reabrir o aplicativo, retomar a etapa salva sem reiniciar a partida.
- Acompanhar, para cada bot, carta e destino atuais, entregas, desvios do Entregador, ações executadas e progresso dos componentes descritos em [BOT_RULES.md](../BOT_RULES.md). Registrar a disponibilidade de cada Rod dourada e prateada e as retiradas por humanos e bots.
- Escolher destinos conforme a estratégia salva; executar movimento, ações secundárias, ações principais e disputas pelos critérios documentados. Resolver as exceções ainda abertas nas regras antes de implementar cada caso.
- Mostrar orientações claras para o jogador e registrar abertura, decisões e efeitos dos bots em logs legíveis, com rodada, bot, estratégia interna, dados usados, sorteio, decisão, efeitos e confirmação do salvamento. Os logs servem para acompanhar e conferir o comportamento; não exigem uma declaração de estratégia do jogador.
- Manter as decisões automáticas dentro do aplicativo. O jogador só informa ou manipula componentes físicos que o aplicativo não acompanha.
- Cada decisão confirmada deve ser salva antes de avançar. Retomar uma partida não refaz sorteios nem repete ações.
- Os bots não recebem pontos de vitória. A contagem final de pontos da partida fica para uma discussão futura.

## Critérios de aceite

- A preparação confirmada conduz à primeira rodada, sem repetir sorteios do setup.
- A primeira rodada tem etapa e participante ativos identificáveis; fechar e reabrir o aplicativo restaura essa mesma posição.
- Uma transição confirmada não é aplicada duas vezes após reconstrução da tela ou retomada da partida.
- As decisões de destino, ações e disputas seguem [BOT_RULES.md](../BOT_RULES.md), respeitam elegibilidade e produzem instruções para os componentes físicos.
- Os logs identificam os dados usados, a decisão, os efeitos e o estado salvo, sem pedir ao jogador que escolha destino ou ação pelos bots.
