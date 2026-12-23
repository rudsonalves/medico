# 02 — Persistência e retomada da partida

## Objetivo

Registrar a partida ativa em SQLite com `sqflite` para que, ao fechar e reabrir o aplicativo, o usuário continue do último estado confirmado, sem repetir sorteios nem ações já aplicadas.

Referências: [arquitetura](../ARCHITECTURE.md), [preparação inicial](01-preparacao-inicial.md) e [regras dos bots](../BOT_RULES.md).

## Estado atual e limite da entrega

Hoje `InitialGameState` contém participantes, cidade do Medicus, bots e duração, mas `SetupViewModel.confirmed` existe apenas em memória. Ainda não há tela nem estado das rodadas. A primeira entrega persistirá a preparação confirmada e a restaurará na tela de conclusão. A estrutura de persistência deverá permitir acrescentar os dados da rodada quando essa funcionalidade existir; não se deve inventar agora campos para regras ainda indefinidas.

## Escopo

### Modelo e armazenamento

- Adicionar `sqflite` e `path` às dependências. Criar um contrato de repositório de partida ativa em `domain` e o repository em `data/repositories` e o service SQLite em `data/services`, mantendo SQL e mapas fora da UI e das regras de jogo.
- Manter **uma partida ativa** por instalação. Registrar identificador, versão do formato, estado confirmado e data da última atualização. A decisão de iniciar outra partida deve substituir a ativa somente após uma ação explícita do usuário.
- Serializar valores do domínio por identificadores estáveis: número da cidade do Medicus e de cada bot, nome da cor e campos próprios dos bots. Restaurar as listas na ordem original e validar o estado lido antes de apresentá-lo.
- Criar a versão inicial do banco e prever migrações de esquema. Tratar versões ou dados incompatíveis como falha recuperável, sem apagar silenciosamente a partida.

### Salvamento e retomada

- Ao confirmar a preparação, salvar o `InitialGameState` **antes** de apresentar a confirmação como concluída. Se a gravação falhar, manter a tela na etapa atual, mostrar o erro e permitir tentar novamente.
- Na inicialização, consultar a partida ativa por um comando do ViewModel. Enquanto a consulta estiver em andamento, mostrar um estado de carregamento; em falha, mostrar uma opção de nova tentativa. Se não houver partida, seguir para a preparação.
- Se houver partida salva, abrir a tela correspondente ao estado restaurado. Nesta primeira entrega, isso significa a conclusão da preparação; quando as rodadas forem implementadas, a retomada deverá abrir a rodada e a etapa salvas.
- Usar `go_router` para encaminhar a entrada após a animação de abertura. A navegação não lê SQLite diretamente; recebe a decisão do fluxo de inicialização.
- Em futuras transições da partida, persistir o novo estado completo de forma atômica antes de informar sucesso ao usuário. Reabrir o app não pode repetir o sorteio ou uma transição já confirmada.

### Encerramento

- Definir uma ação explícita para encerrar ou reiniciar a partida ativa, com confirmação antes de substituir os dados salvos. Não apagar a partida ao sair da tela, fechar o app ou reconstruir widgets.

## Critérios de aceite

- Confirmar a preparação, encerrar o processo e abrir o aplicativo novamente restaura a mesma quantidade de humanos, nomes, cores e cidades dos bots, cidade do Medicus e quantidade de rodadas.
- A restauração não chama `SetupRules.draw` novamente e não altera a ordem dos bots.
- Enquanto o salvamento não termina, a confirmação não pode ser disparada duas vezes. Falha ao gravar ou ler produz `Failure`/`AppError` observável pela UI e permite nova tentativa, sem indicar sucesso indevidamente.
- Uma instalação sem partida salva entra na preparação normalmente.
- A criação de uma nova partida não sobrescreve a anterior sem ação explícita; após confirmação, só a nova partida é restaurada.
- Dados persistidos inválidos ou de versão não suportada não provocam tela quebrada nem exclusão silenciosa.
- A UI e os ViewModels não executam SQL. O repositório retorna `Result` e recebe dependências por construtor.
- Testes cobrem serialização e restauração, ausência de partida, falha de leitura e gravação, reabertura do fluxo e substituição explícita da partida. Executar `flutter analyze` e `flutter test`.

## Decisões de implementação

- Usar um snapshot da partida ativa em uma transação SQLite. Isso preserva uma única versão consistente do estado após cada ação confirmada. Detalhes de tabelas e colunas ficam para a task de implementação.
- Rascunhos da preparação ainda não confirmados não serão persistidos nesta entrega.
- O tabuleiro físico continua sendo a fonte dos componentes que o aplicativo não acompanha.
