# 05 — Tarefas do cadastro e da pontuação final

Referência: [backlog da pontuação final](05-pontuacao-final.md).

## Decisões

- [x] Livros e tendas valem `NL × NT`.
- [x] Cada tipo com três ou mais instrumentos concede 5 pontos de Especialista uma única vez.
- [x] Apenas jogadores humanos pontuam; bots do aplicativo e Bot Padrão não entram no grid.
- [x] Tipos de instrumentos entram em sequência; somente o primeiro e o último podem ser removidos ao chegar a zero.

## Cadastro no setup

- [x] Modelar e persistir nome e cor dos jogadores humanos, com leitura de partidas salvas no formato anterior.
- [x] Mostrar o cadastro humano antes da escolha das cores dos bots, usando imagens dos barbeiros e impedindo cores repetidas.
- [x] Restaurar o cadastro ao reabrir o setup e apresentar nomes e cores onde identificarem os participantes.

## Contagem final

- [x] Modelar as respostas, os subtotais e o total de cada participante, com cálculo separado da interface.
- [x] Abrir a contagem após a última disputa e salvar a posição da sequência de perguntas.
- [x] Mostrar todos os jogadores em cada pergunta, com entradas e salvamento independentes; avançar por pergunta.
- [x] Perguntar trilha de pontos, livros, tendas, aprendizes, cartas, corujinhas nas cartas, Rods, cartas de favor, recursos restantes e corujinha de Especialista.
- [x] Usar os oito ícones de `assets/final_scoring` nas perguntas e no grid.
- [x] Criar um contador visual compartilhado com `−`, token, `+` e balão de quantidade sobreposto ao token.
- [x] Aplicar o contador a livros, tendas, aprendizes, cartas, Rods douradas e prateadas, cartas de favor e ao total de moedas e remédios; derivar um ponto por par de recursos. Mostrar o aprendiz na cor do jogador.
- [x] Adaptar a barra de instrumentos existente para até sete tipos distintos na ordem de entrada. Espaço vazio com `tool-00.png` abre a seleção de tipo; a imagem escolhida mostra balão de quantidade, `+` acima e `−` abaixo; zero remove o tipo.
- [x] Aplicar os pesos por posição `3 | 2 | 1 | 1 | 2 | 3 | 4` às cópias e o bônus confirmado de Especialista aos tipos com três ou mais cópias.
- [x] Somar as posições dos aprendizes `0 | 2 | 3 | 4 | 5 | 6` e multiplicar as cartas por 1, 2 ou 3 conforme 0, 1 ou 2 corujinhas.
- [x] Permitir voltar e corrigir respostas, recalculando os resultados sem descartar o restante.
- [x] Apresentar o grid final com jogadores nas colunas, nomes verticais de baixo para cima e parcelas nas linhas; preservar o alinhamento em telas estreitas.

## Verificação

- [x] Testar as fórmulas com valores conhecidos, inclusive instrumentos `1 | 3 | 2 = 11`, quatro aprendizes = 9, cartas com zero a duas corujinhas, instrumentos repetidos e recursos ímpares.
- [x] Testar os limites dos contadores, a escolha de tipos sem duplicação, a remoção ao atingir zero e a atualização imediata dos subtotais.
- [x] Testar bloqueio de cores repetidas, retomada do setup, retomada da contagem e revisão de respostas.
- [x] Testar que o grid reproduz os subtotais e totais salvos e executar análise e testes relevantes do projeto.
