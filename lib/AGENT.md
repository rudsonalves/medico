# Arquitetura da aplicação

- `app` configura tema, dependências e rotas com `go_router`.
- `app/dependencies` registra serviços, repositórios e ViewModels em arquivos separados com `auto_injector`; as rotas injetam instâncias de ViewModel nas páginas.
- `domain` contém estado, regras de jogo e contratos de repositório independentes de Flutter.
- `data` implementa persistência e serialização, sem importar UI.
- `ui` contém páginas, ViewModels e widgets.
- Em `ui/pages/<feature>/widgets`, mantenha cada componente visual em arquivo próprio com nome correspondente em `snake_case`; agrupe apenas componentes estreitamente relacionados, como os diálogos do setup. Importe os widgets diretamente, sem `part`.
- Fluxo de ação: widget → ViewModel/Command → regra de domínio → repositório → estado salvo → UI.
- Uma transição confirmada é persistida antes de apresentar sucesso. Reabrir a partida não repete sorteios ou efeitos.
- Crie classes `StatelessWidget` ou `StatefulWidget` para partes da interface; não crie funções que retornem widgets.
