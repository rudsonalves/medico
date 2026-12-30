# Fluxo da partida

- `game_page.dart` apresenta a rodada e navega com `go_router`.
- `GamePage` recebe um `GameViewModel` injetado; `viewmodel/game_viewmodel.dart` executa comandos e persiste a partida antes de atualizar a UI.
- `widgets/` contém uma classe por arquivo para as seções e entradas da partida, com arquivo nomeado pela classe em `snake_case`.
- Não recrie `game_controls.dart` nem agrupe escolhas independentes em um único arquivo. Importe os widgets diretamente, sem `part`, e não crie funções que retornam widgets.
- As regras de destino, ações e Rods pertencem a `domain/game`; o formato do snapshot pertence a `data/services/game`.
- O plano sorteado do bot deve ser salvo antes de ser exibido. Reabrir a tela reapresenta o plano salvo.
- Solicite somente dados dos componentes físicos que o aplicativo não observa; não delegue ao jogador a escolha do destino ou da ação do bot.
- Mostre movimentos com o barbeiro e as imagens das cidades, sem frase de destino. Reutilize `DeliveryLetter`, `RecipeBook` e os seletores visuais do setup para registrar a carta e o livro físicos, sem alterar a tela de setup.
- Mostre somente ações e confirmações necessárias ao jogador. Probabilidades, pesos, sorteios e histórico detalhado pertencem aos logs técnicos e não aparecem na tela da partida.
