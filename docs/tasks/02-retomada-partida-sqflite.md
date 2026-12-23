# 02 — Persistência e retomada da partida

Referência: [backlog](../backlogs/02-retomada-partida-sqflite.md).

## Implementação

- [x] Adicionar `sqflite` e `path` e criar o repositório da partida ativa com contrato em `domain` e repository em `data/repositories` e service SQLite em `data/services`.
- [x] Salvar e validar um snapshot versionado da preparação confirmada, com cidades, cores e ordem dos bots.
- [x] Salvar antes de concluir a confirmação; exibir falhas e permitir nova tentativa.
- [x] Consultar a partida ao entrar após a abertura e restaurar a tela de conclusão sem repetir sorteios.
- [x] Exigir confirmação para descartar a partida ativa e iniciar outra.
- [x] Permitir nova tentativa de leitura ou descarte confirmado quando o estado salvo não puder ser aberto.
- [x] Cobrir codec, SQLite, comandos e interface com testes; executar `flutter analyze` e `flutter test`.

Os dados das rodadas entram no snapshot quando o acompanhamento da partida for implementado.
