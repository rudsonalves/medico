# Preparação

- `SetupPage` cria o `SetupViewModel` pela factory injetada, descarta-o e navega para `/game` apenas após a partida ter sido salva.
- O ViewModel atribui a estratégia interna uma vez por bot; a UI não oferece escolha nem revela esse atributo como decisão do jogador.
- Alterações de carta e livro preservam a estratégia já atribuída.
- O setup não executa turnos da partida; o fluxo iniciado pertence à rota `/game`.
