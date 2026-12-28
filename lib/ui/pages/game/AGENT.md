# Fluxo da partida

- `game_page.dart` apresenta a rodada e navega com `go_router`.
- `GamePage` recebe uma factory injetada; `viewmodel/game_viewmodel.dart` executa comandos e persiste a partida antes de atualizar a UI.
- `widgets/` contém classes de widgets para turnos, disputas e entradas; não contém funções que retornam widgets.
- As regras de destino, ações e Rods pertencem a `domain/game`; o formato do snapshot pertence a `data/services/game`.
- O plano sorteado do bot deve ser salvo antes de ser exibido. Reabrir a tela reapresenta o plano salvo.
- Solicite somente dados dos componentes físicos que o aplicativo não observa; não delegue ao jogador a escolha do destino ou da ação do bot.
