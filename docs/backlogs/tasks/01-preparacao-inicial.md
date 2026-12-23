# 01 — Preparação inicial da partida

Referência: [backlog da preparação inicial](../backlogs/01-preparacao-inicial.md).

## Decisões necessárias antes da implementação

- [x] Definir que somente as cores dos bots serão informadas; o usuário escolhe cores livres no jogo físico.
- [x] Definir que o Medicus e os bots são sorteados primeiro; humanos escolhem entre as cidades restantes no tabuleiro físico.
- [x] Definir o que o aplicativo precisa registrar sobre a carta de entrega e o livro de receitas iniciais de cada bot.

## Implementação

- [x] Criar os tipos de domínio para configuração da partida: quantidade de humanos e bots, cores, cidades, duração e identificação dos bots.
- [x] Implementar as combinações válidas de participantes: 1 humano + 2 bots; 2 humanos + 1 ou 2 bots; 3 humanos + 1 bot. Calcular 9 rodadas para 3 participantes e 8 para 4.
- [x] Criar a primeira etapa da interface para escolher a quantidade de humanos e, somente com 2 humanos, a quantidade de bots.
- [x] Criar a etapa de escolha das cores dos bots com `assets/barbers/blue.png`, `green.png`, `red.png` e `yellow.png`, impedindo cores repetidas entre bots. Atribuir nomes fictícios distintos aos bots.
- [x] Implementar o sorteio reproduzível das cidades iniciais do Medicus e dos bots, excluindo cidades ocupadas conforme as decisões acima.
- [x] Criar a etapa de apresentação das cidades sorteadas com as bandeiras `assets/locations/city-01.png` a `city-07.png`, sem rótulos numéricos, e a imagem `assets/barbers/medicus.png` para o Medicus.
- [x] Criar a etapa que orienta a separação e a colocação dos componentes de cada bot: barbeiro e aprendiz na cidade inicial, marcador de prestígio, carta de entrega e livro de receitas.
- [x] Registrar o destino da carta inicial e os dois remédios exigidos pelo livro de cada bot antes de confirmar a preparação.
- [x] Criar o resumo final com participantes, cores, nomes, cidades, componentes e duração; permitir corrigir a configuração antes da confirmação.
- [x] Gerar o estado inicial uma única vez após a confirmação e conectar o fluxo à saída da animação de abertura, substituindo a tela de prévia atual.

## Verificação

- [x] Testar as quatro combinações de participantes, a duração e o bloqueio de cores repetidas entre bots.
- [x] Testar os sorteios com fonte de aleatoriedade controlada, incluindo exclusões e ausência de repetição de cidades.
- [x] Testar a sequência das etapas, o resumo e a correção da configuração.
- [x] Verificar que reconstruir a interface não refaz sorteios nem duplica o estado inicial.
- [x] Executar `flutter analyze` e `flutter test`.
