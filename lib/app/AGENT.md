# Composição e navegação

- Configure todas as rotas em `medico_app.dart` usando `go_router`.
- Cada rota constrói uma página; páginas usam `context.go` ou `context.goNamed` para navegar.
- Injete contratos de domínio e factories de ViewModel nas páginas. Não crie regras de jogo, SQL ou estado transitório da página no roteador.
- Ao adicionar uma etapa navegável, crie uma rota própria e teste entrada, retomada e transição.
