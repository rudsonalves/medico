# Contratos de repositórios

- Organize cada contrato e seu tipo de retorno em `repositories/<feature>/`, uma classe por arquivo.
- Não inclua implementação SQLite ou dependência de UI no domínio.
- As implementações correspondentes ficam em `data/repositories/<feature>/` e são injetadas pelo `AppContainer`.
