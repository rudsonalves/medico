# Páginas, ViewModels e widgets locais

- Organize cada fluxo em `pages/<feature>/<feature>_page.dart`, `viewmodel/` e `widgets/` quando houver seções locais.
- Mantenha a página, o ViewModel e os widgets locais em arquivos próprios. Em `widgets/`, use o nome da classe em `snake_case` no arquivo e, em geral, uma classe pública de widget por arquivo. Widgets estreitamente relacionados, como os diálogos do setup, podem compartilhar um arquivo nomeado para esse grupo.
- Importe diretamente cada widget usado. Não use `part`/`part of` nem reúna widgets independentes em arquivos genéricos como `*_controls.dart` ou `*_sections.dart`.
- A página recebe seu ViewModel pelo construtor e possui `BuildContext`, controllers, entradas de formulário, navegação e ciclo de vida. Ela descarta o ViewModel ao sair e troca os listeners se uma nova instância for injetada.
- Extraia seções visuais da página para classes de widget em `widgets/`; deixe na página a composição, os callbacks e o ciclo de vida.
- O ViewModel possui comandos, estado de apresentação e coordenação com domínio e repositório.
- Widgets locais recebem valores e callbacks ou leem estado exposto pela página; não chamam regras de domínio ou repositórios.
- Desabilite ações enquanto o comando estiver executando; mostre progresso e erro do comando.
- Teste carregamento, retomada, falha de salvamento e transições essenciais.
