# Arquitetura do Medico

Esta estrutura evolui conforme as responsabilidades do bot forem definidas.

## Padrões adotados

- A interface usa MVVM: páginas exibem estado e encaminham ações ao ViewModel.
- O ViewModel expõe estado observável e `Command0` ou `Command1` para ações. `app/dependencies` registra serviços, repositórios e ViewModels por tipo com `auto_injector`; a rota injeta uma instância do ViewModel na página, que observa os comandos e a descarta em `dispose`.
- `Command`, `Result`, `Success`, `Failure` e `AppError` pertencem a `lib/core/foundation`, dentro deste projeto. Falhas esperadas retornam `Failure`; páginas observam o estado do comando.
- A navegação usa `go_router` em `app/routing/router.dart`, com nomes e caminhos em `app/routing/routes.dart`. `app/medico_app.dart` instala o roteador; ViewModels não recebem `BuildContext`.
- Regras de jogo continuam independentes de widgets e de navegação. Novas camadas são criadas apenas quando houver uma responsabilidade concreta.
- A partida ativa é salva em SQLite por `data/repositories/game` e `data/services/game`, atrás do contrato em `domain/repositories/game`. A confirmação só é concluída depois de salvar; na abertura, a etapa restaurada é exibida sem novo sorteio. As cidades humanas são escolhidas no tabuleiro físico e não entram no estado digital.

## Visão geral

O Medico será um aplicativo Flutter de apoio à partida. A interface recebe as escolhas e confirmações do jogador, mostra a etapa atual e apresenta as instruções produzidas pelas regras do bot. O tabuleiro e os componentes físicos continuam sendo manipulados pelos jogadores.

O comportamento previsto para até três bots está registrado em [BOT_RULES.md](BOT_RULES.md).

A aplicação se divide em três partes:

1. **Interface:** telas e componentes visuais.
2. **Estado da partida:** dados necessários para continuar do ponto atual.
3. **Regras:** sorteios, decisões e transições de estado independentes de widgets.

## Estrutura de diretórios

```text
lib/
  main.dart
  app/
    medico_app.dart          # tema e MaterialApp.router
    routing/
      router.dart            # configuração do go_router
      routes.dart            # nomes e caminhos das rotas
    dependencies/
      app_container.dart     # composição do auto_injector
      register_services.dart
      register_repositories.dart
      register_viewmodels.dart
  core/
    foundation/             # Command, Result, Unit e erros locais
  data/
    repositories/game/      # implementação do contrato de partida
    services/game/          # SQLite e serialização do snapshot
  domain/
    game/
    repositories/game/
      active_game_repository.dart
      active_game_load.dart
    setup/
      setup_state.dart       # modelos e regras da preparação
  ui/
    components/
      smoked_glass.dart
    pages/
      splash/
        splash_page.dart
        viewmodel/splash_viewmodel.dart
      setup/
        setup_page.dart
        viewmodel/
          setup_viewmodel.dart
      game/
        game_page.dart
        viewmodel/game_viewmodel.dart
        widgets/
    theme/
      theme.dart
      util.dart
test/
docs/
  ARCHITECTURE.md
```

`app` compõe a aplicação e as rotas `/splash`, `/setup` e `/game`; `domain` contém regras sem Flutter;
`ui` contém páginas, ViewModels, componentes e tema. Testes acompanham
as responsabilidades correspondentes. Crie novos diretórios apenas quando
houver código para eles.

## Fluxo de uma ação

```text
Ação do jogador
      ↓
Página ou widget
      ↓
ViewModel + Command
      ↓
Regra de domínio + estado atual
      ↓
Repositório salva o novo snapshot
      ↓
Página atualizada com instrução para o jogador
```

Uma ação confirmada deve produzir uma única transição. Reconstruir a tela ou reabrir uma etapa não pode repetir sorteios nem aplicar efeitos novamente.

## Limites entre as partes

- Widgets exibem dados e coletam entradas. Regras de movimento, sorteio e pontuação ficam fora dos widgets.
- Classes de regras recebem dados explícitos e devolvem resultados; não dependem de `BuildContext` ou `setState`.
- O estado digital registra o que o aplicativo precisa para produzir a próxima instrução: rodada e etapa, planos pendentes, cidades dos bots e aprendizes, instrumentos e tipos, prestígio dos bots, ações principais usadas, bancas, livros e seus espaços preenchidos, cartas entregues, marcadores de conhecimento pendentes nas bancas ou obtidos pelos bots, condições de Rod já solicitadas e disponibilidade das Rods douradas e prateadas. Os jogadores resolvem no tabuleiro as disputas que envolvem humanos ou Medicus e informam as vitórias relevantes; a ordem dos marcadores humanos empatados permanece física.
- Valores do domínio, como locais e etapas, devem ter tipos próprios em vez de depender de textos exibidos na interface.
- Componentes que fazem sorteios recebem uma fonte de aleatoriedade, permitindo testes com sequências reproduzíveis.

## Pontos a definir

- Como completar as regras de comportamento ainda abertas em [BOT_RULES.md](BOT_RULES.md).
- Quais elementos do tabuleiro precisam ser registrados no aplicativo.
- Se haverá apoio à pontuação final e localização em vários idiomas na primeira versão.
