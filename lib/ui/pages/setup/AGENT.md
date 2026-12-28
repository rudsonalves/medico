# Preparação

- Mantenha `setup_page.dart` como composição e coordenação da tela. As partes visuais ficam em arquivos nomeados pelo componente em `widgets/`: participantes, seleção de bots, preparação, componentes, resumo, conclusão, navegação e reinício.
- Separe os componentes visuais reutilizados dentro do setup, como `SetupBotSection`, `SetupMedicusSection` e `SetupResultTile`, em seus próprios arquivos. Os diálogos relacionados permanecem agrupados em `widgets/setup_dialogs.dart`.
- Não recrie `setup_controls.dart` ou `setup_sections.dart` para agrupar widgets que já têm arquivos próprios. Importe cada widget diretamente, sem `part`.
- `SetupPage` cria o `SetupViewModel` pela factory injetada, descarta-o e navega para `/game` apenas após a partida ter sido salva.
- O ViewModel atribui a estratégia interna uma vez por bot; a UI não oferece escolha nem revela esse atributo como decisão do jogador.
- Alterações de carta e livro preservam a estratégia já atribuída.
- O setup não executa turnos da partida; o fluxo iniciado pertence à rota `/game`.
