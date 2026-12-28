# Páginas, ViewModels e widgets locais

- Organize cada fluxo em `pages/<feature>/<feature>_page.dart`, `viewmodel/` e `widgets/` quando houver seções locais.
- A página recebe a factory de seu ViewModel pelo construtor e possui `BuildContext`, controllers, entradas de formulário, navegação e ciclo de vida.
- O ViewModel possui comandos, estado de apresentação e coordenação com domínio e repositório.
- Widgets locais recebem valores e callbacks ou leem estado exposto pela página; não chamam regras de domínio ou repositórios.
- Desabilite ações enquanto o comando estiver executando; mostre progresso e erro do comando.
- Teste carregamento, retomada, falha de salvamento e transições essenciais.
