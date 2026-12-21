# Arquitetura do Medico

> Documento inicial. A estrutura será ajustada conforme as responsabilidades do bot forem definidas.

## Visão geral

O Medico será um aplicativo Flutter de apoio à partida. A interface recebe as escolhas e confirmações do jogador, mostra a etapa atual e apresenta as instruções produzidas pelas regras do bot. O tabuleiro e os componentes físicos continuam sendo manipulados pelos jogadores.

A aplicação se divide em três partes:

1. **Interface:** telas e componentes visuais.
2. **Estado da partida:** dados necessários para continuar do ponto atual.
3. **Regras:** sorteios, decisões e transições de estado independentes de widgets.

## Estrutura inicial

```text
lib/
  main.dart
  app/
    medico_app.dart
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
docs/
  ARCHITECTURE.md
  manual/
```

Os nomes representam responsabilidades previstas, não arquivos que precisam existir desde o início. A estrutura pode crescer à medida que as regras do bot forem especificadas.

## Responsabilidades

| Parte | Responsabilidade |
| --- | --- |
| `main.dart` | Inicializar o aplicativo. |
| `app/medico_app.dart` | Configurar tema, idiomas, navegação e tela inicial. |
| `features/setup/` | Coletar a configuração da partida e apresentar a preparação. |
| `features/game/game_page.dart` | Exibir a partida e receber ações do jogador. |
| `features/game/game_state.dart` | Guardar o estado necessário para continuar a partida. |
| `features/game/round_flow.dart` | Determinar a próxima etapa e aplicar transições de rodada. |
| `features/game/location_deck.dart` | Controlar embaralhamento e revelação das cartas de local, quando usados. |
| `features/game/neutral_barber.dart` | Conter o comportamento do barbeiro neutro, quando usado. |
| `features/scoring/` | Calcular e apresentar a pontuação final, se essa função entrar no aplicativo. |
| `l10n/` | Guardar os textos traduzíveis. |
| `test/` | Verificar regras, transições e fluxos essenciais da interface. |

## Fluxo de uma ação

```text
Ação do jogador
      ↓
Tela da partida
      ↓
Regra ou fluxo da rodada + estado atual
      ↓
Novo estado + instrução para o jogador
      ↓
Tela atualizada
```

Uma ação confirmada deve produzir uma única transição. Reconstruir a tela ou reabrir uma etapa não pode repetir sorteios nem aplicar efeitos novamente.

## Limites entre as partes

- Widgets exibem dados e coletam entradas. Regras de movimento, sorteio e pontuação ficam fora dos widgets.
- Classes de regras recebem dados explícitos e devolvem resultados; não dependem de `BuildContext` ou `setState`.
- O estado digital registra somente o que o aplicativo precisa para produzir a próxima instrução. Os demais componentes permanecem no tabuleiro físico.
- Valores do domínio, como locais e etapas, devem ter tipos próprios em vez de depender de textos exibidos na interface.
- Componentes que fazem sorteios recebem uma fonte de aleatoriedade, permitindo testes com sequências reproduzíveis.

## Pontos a definir

- Quais ações o bot executará e quais decisões continuarão com os jogadores.
- Quais elementos do tabuleiro precisam ser registrados no aplicativo.
- Se a partida poderá ser retomada após o fechamento do aplicativo; isso determina a necessidade de persistência.
- Se haverá apoio à pontuação final e localização em vários idiomas na primeira versão.
