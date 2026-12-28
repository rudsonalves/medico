# Fluxo da partida

- `game_page.dart` apresenta a rodada e navega com `go_router`.
- `GamePage` recebe uma factory injetada; `viewmodel/game_viewmodel.dart` executa comandos e persiste a partida antes de atualizar a UI.
- `widgets/` contém uma classe por arquivo para as seções e entradas da partida: `BotSection`, `DisputeSection`, `RodSection`, `CityChoice`, `NumberChoice` e `RemedyChoice`. Os arquivos usam os nomes das classes em `snake_case`.
- Não recrie `game_controls.dart` nem agrupe escolhas independentes em um único arquivo. Importe os widgets diretamente, sem `part`, e não crie funções que retornam widgets.
- As regras de destino, ações e Rods pertencem a `domain/game`; o formato do snapshot pertence a `data/services/game`.
- O plano sorteado do bot deve ser salvo antes de ser exibido. Reabrir a tela reapresenta o plano salvo.
- Solicite somente dados dos componentes físicos que o aplicativo não observa; não delegue ao jogador a escolha do destino ou da ação do bot.
