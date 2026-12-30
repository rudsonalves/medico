# Composição e navegação

- Configure o `go_router` em `routing/router.dart` e declare nomes e caminhos em `routing/routes.dart`. `medico_app.dart` apenas instala o roteador no `MaterialApp.router`.
- Cada rota constrói uma página; páginas usam `context.go` ou `context.goNamed` para navegar.
- Use `dependencies/app_container.dart` para compor os registros de serviços, repositórios e ViewModels separados por tipo com `auto_injector`. As rotas obtêm uma instância de ViewModel do contêiner e a injetam na página.
- Não crie regras de jogo, SQL ou estado transitório da página no roteador.
- Ao adicionar uma etapa navegável, crie uma rota própria e teste entrada, retomada e transição.
