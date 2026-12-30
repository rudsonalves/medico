# Roteamento

- Declare nomes e caminhos em `routes.dart`.
- Configure `GoRouter` e construa páginas em `router.dart`, injetando instâncias de ViewModel obtidas do `AppContainer`.
- Use rotas nomeadas nas transições das páginas. ViewModels não dependem de `BuildContext`.
- Mantenha regras de jogo e persistência fora do roteador.
