# Arquitetura do aplicativo Medico

## Visão geral

O aplicativo é um assistente Flutter para acompanhar uma partida de Medico e executar as regras automatizadas do bot. A interface apresenta a etapa atual, recebe as escolhas e confirmações do jogador e exibe os efeitos que devem ser aplicados ao tabuleiro físico.

As regras do jogo ficam em classes Dart separadas dos widgets. A tela mantém o estado da apresentação e chama essas classes para avançar a partida. Sorteios recebem uma instância de `Random`, permitindo reproduzir sequências em testes. O estado da partida fica em memória enquanto o aplicativo estiver aberto; persistência pode ser adicionada quando houver necessidade de retomar uma partida.

## Estrutura de diretórios

```text
lib/
  main.dart
  app/
    medico_app.dart
    about_page.dart
    widgets/
  features/
    setup/
      setup_page.dart
      widgets/
    game/
      game_page.dart
      game_state.dart
      round_flow.dart
      location_deck.dart
      neutral_barber.dart
      widgets/
    scoring/
      scoring_page.dart
  l10n/
test/
  location_deck_test.dart
  neutral_barber_test.dart
  round_flow_test.dart
  widget_test.dart
docs/
  manual/
```

Os diretórios e arquivos de funcionalidades são criados conforme cada parte do aplicativo for implementada.

## Componentes

| Componente | Responsabilidade |
| --- | --- |
| `main.dart` | Inicializar o aplicativo. |
| `MedicoApp` | Configurar `MaterialApp`, tema, idiomas e tela inicial. |
| `SetupPage` | Coletar a configuração da partida e orientar a preparação dos componentes físicos. |
| `GamePage` | Mostrar a rodada e a etapa atuais; receber confirmações e escolhas; apresentar os efeitos calculados pelas regras. |
| `GameState` | Representar os dados necessários para continuar a partida: configuração, rodada, posições acompanhadas, prestígio, cartas restantes e etapa pendente. |
| `RoundFlow` | Controlar a ordem das etapas, a passagem de turno, o fim da rodada e o encerramento da partida. |
| `LocationDeck` | Embaralhar, revelar e consumir cartas de local sem repetir um sorteio ao reconstruir a interface. |
| `NeutralBarber` | Calcular movimento e efeitos do barbeiro neutro nas partidas em que ele é usado. |
| `ScoringPage` | Receber as quantidades informadas pelos jogadores e calcular a pontuação final, caso esse apoio faça parte do aplicativo. |
| `widgets/` | Guardar componentes visuais reutilizáveis dentro do respectivo contexto. |
| `l10n/` | Guardar textos traduzíveis em arquivos ARB e as classes geradas pelo Flutter. |

## Fluxo de dados

```text
SetupPage -- configuração --> GameState
                                 |
                                 v
GamePage -- ação do usuário --> RoundFlow
                                 |
                          +------+------+
                          v             v
                    LocationDeck   NeutralBarber
                          +------+------+ 
                                 v
                           novo GameState
                                 |
                                 v
                             GamePage
```

O tabuleiro físico é a fonte dos componentes que o aplicativo não registra. O estado digital guarda apenas os dados necessários para produzir a próxima instrução e impedir que um avanço seja aplicado duas vezes.

## Limites entre interface e regras

- Widgets exibem informações e coletam entradas. Não contêm regras de sorteio, pontuação, movimento ou progressão da rodada.
- Classes de regras não dependem de `BuildContext`, widgets ou `setState`. Elas recebem dados explícitos e devolvem resultados que a interface pode apresentar.
- Valores de domínio, como locais e etapas, usam tipos explícitos em vez de textos ou números soltos.
- Uma confirmação do usuário produz uma transição de estado. Reconstruir a tela não executa novamente essa transição.
- Iniciar outra partida cria um novo estado e uma nova sequência de sorteio.
- Testes unitários verificam regras e transições; testes de widget verificam os fluxos essenciais da interface.
