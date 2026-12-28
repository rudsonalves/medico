# Domínio

- Use apenas Dart e tipos do domínio. Não importe Flutter, widgets, `BuildContext`, `go_router` ou SQLite.
- Mantenha sorteios, elegibilidade, transições e invariantes em classes de regras independentes da UI.
- Receba `Random` por parâmetro quando uma decisão for aleatória.
- Modelos persistidos usam identificadores estáveis e campos explícitos; testes cobrem transições que não podem se repetir.
- Contratos de repositório e seus tipos de retorno ficam em `domain/repositories/<feature>/`; implementações ficam em `data/repositories/<feature>/`.
- Mantenha uma classe por arquivo, com arquivo nomeado pela classe em `snake_case`. Arquivos de agregação podem apenas exportar tipos de arquivos separados.
