# Dados

- Implemente os contratos de `domain` sem importar páginas, ViewModels, widgets ou navegação.
- Mantenha SQLite em `services/game` e a implementação do repositório em `repositories/game`.
- Receba serviços pelo construtor do repositório; o `AppContainer` registra e conecta essas dependências.
- Mantenha JSON, versões e validação do snapshot nos codecs da camada de dados.
- Trate formatos antigos explicitamente; não apague nem substitua uma partida incompatível em silêncio.
- Salve cada transição confirmada de forma atômica e retorne falhas como `Result`/`AppError`.
