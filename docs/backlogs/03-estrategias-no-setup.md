# 03 — Estratégias internas na conclusão do setup

## Objetivo

Concluir a preparação atribuindo a cada bot uma estratégia interna, sorteada uma única vez e registrada na partida ativa. O jogador não escolhe nem precisa declarar a estratégia.

Referências: [regras dos bots](../BOT_RULES.md), [arquitetura](../ARCHITECTURE.md) e [persistência da partida](closed/02-retomada-partida-sqflite.md). Tarefas em [03-estrategias-no-setup-tasks.md](03-estrategias-no-setup-tasks.md).

## Escopo

- Usar os perfis internos **Padrão** (regra de 40% para seguir a carta) e **Entregador**, com chances iguais de 50% por bot.
- Sortear a estratégia de cada bot durante a conclusão do setup, usando uma fonte de aleatoriedade controlável.
- Guardar a estratégia como atributo interno do bot no estado confirmado e no snapshot da partida ativa. Uma correção dos dados da carta ou do livro não pode descartar o atributo.
- Restaurar estratégias já salvas sem refazer o sorteio. Partidas criadas antes desse atributo usam Padrão, preservando seu comportamento anterior; o novo formato do snapshot registra a estratégia explicitamente.
- Não acrescentar uma escolha nem uma declaração de estratégia ao fluxo apresentado ao jogador.

## Critérios de aceite

- Cada bot da partida confirmada tem uma estratégia válida, atribuída exatamente uma vez.
- Com aleatoriedade controlada, a atribuição é reproduzível; bots da mesma partida podem receber estratégias iguais ou diferentes conforme os sorteios.
- Fechar e reabrir o aplicativo preserva a estratégia de cada bot e a ordem dos bots.
- Reconstruir a interface ou corrigir os componentes iniciais não refaz a atribuição.
- As telas de preparação não solicitam nem exibem a estratégia como decisão do jogador.
