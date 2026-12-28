# Injeção de dependências

- Registre serviços, repositórios e ViewModels no `AppContainer` com `auto_injector`.
- Serviços e repositórios compartilhados usam registro singleton; ViewModels de página usam factory e são descartados pela página.
- Exponha às rotas apenas factories de ViewModel. A rota não constrói repositórios nem serviços.
- Permita substituir contratos por implementações de teste na composição da aplicação.
