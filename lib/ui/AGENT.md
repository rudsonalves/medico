# Interface

- Widgets exibem dados e coletam entradas; não executam regras de jogo nem acessam SQLite.
- ViewModels recebem contratos de repositório por construtor via `AppContainer`, expõem estado observável e `Command0`/`Command1` e não recebem `BuildContext`.
- A página recebe uma instância de ViewModel injetada pelo construtor, observa seus comandos e a descarta em `dispose`. Se receber outra instância em `didUpdateWidget`, troca os listeners e descarta a anterior.
- Falhas esperadas chegam à página como `Failure` com `AppError`, com opção de tentar novamente.
- Cada seção visual é uma classe `StatelessWidget` ou `StatefulWidget`, nunca uma função que retorna widget.
- Widgets compartilhados entre telas ficam em `ui/components/`; widgets específicos de um fluxo ficam em `ui/pages/<feature>/widgets/`, em arquivos nomeados pelo componente.
- Use a iconografia existente dos componentes físicos (cidades, barbeiros, cartas, livros, remédios, instrumentos e tokens) nas instruções visuais. Mantenha textos visíveis curtos e forneça rótulos semânticos para imagens que comunicam ações.
- Navegação entre telas é feita com `go_router`; não incorpore a tela de outra rota em uma página existente.
