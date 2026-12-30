# Injeção de dependências

- Separe os registros do `auto_injector` em `register_services.dart`, `register_repositories.dart` e `register_viewmodels.dart`. `AppContainer` apenas compõe os registros, confirma o contêiner e expõe `get<T>()`.
- Serviços e repositórios compartilhados usam registro singleton; ViewModels de página usam factory e são descartados pela página.
- As rotas obtêm instâncias de ViewModel por `get<T>()` e as passam às páginas. A rota não constrói repositórios nem serviços.
- Permita substituir contratos por implementações de teste na composição da aplicação.
