# Composição e navegação

- Configure o `go_router` em `routing/router.dart` e declare nomes e caminhos em `routing/routes.dart`. `medico_app.dart` apenas instala o roteador no `MaterialApp.router`.
- Cada rota constrói uma página; páginas usam `context.go` ou `context.goNamed` para navegar.
- Use `dependencies/app_container.dart` com `auto_injector` para registrar serviços, repositórios e ViewModels. As rotas recebem o contêiner e passam factories de ViewModel às páginas.
- Não crie regras de jogo, SQL ou estado transitório da página no roteador.
- Ao adicionar uma etapa navegável, crie uma rota própria e teste entrada, retomada e transição.
