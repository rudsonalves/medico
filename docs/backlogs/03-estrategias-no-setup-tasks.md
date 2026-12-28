# 03 — Tarefas das estratégias no setup

Referência: [backlog das estratégias no setup](03-estrategias-no-setup.md).

## Decisões

- [x] Definir os perfis iniciais Padrão e Entregador, com 50% de chance para cada um.
- [x] Definir que snapshots anteriores usam Padrão, preservando a regra de destino existente.

## Implementação

- [x] Criar um tipo estável para a estratégia e adicioná-lo ao estado interno de cada bot.
- [x] Sortear a estratégia uma vez para cada bot no fechamento do setup, com fonte de aleatoriedade controlável.
- [x] Preservar a estratégia nas cópias do bot feitas ao informar ou corrigir carta e livro iniciais.
- [x] Serializar, validar e restaurar a estratégia no snapshot da partida ativa.
- [x] Manter a estratégia fora das entradas e do resumo da preparação.

## Verificação

- [x] Testar a distribuição conforme os pesos decididos, com sorteios controlados e múltiplos bots.
- [x] Testar correção dos dados iniciais, confirmação, reabertura e leitura de snapshots anteriores.
- [x] Executar as verificações de análise e testes relevantes do projeto.
