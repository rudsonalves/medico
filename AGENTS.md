# Instruções do projeto Medico

## Autorização para alterar projetos

- Altere arquivos de qualquer projeto somente quando o usuário comandar explicitamente a alteração.
- Os verbos de comando para execução ou alteração de arquivos são: **implemente**, **faça**, **altere** e **corrija**.
- Trate perguntas, observações, sugestões e pedidos ambíguos como diálogo. Nunca presuma que autorizam alteração de arquivos.

## Modo assistido de implementação

Quando o usuário declarar que um trabalho será realizado em "modo assistido":

- use como fonte de verdade o diretório principal do projeto e a branch aberta nele, incluindo alterações locais ainda não commitadas;
- trabalhe em apenas uma task ou um task-item por vez;
- não edite o código da implementação;
- indique, com link absoluto, cada arquivo que deve ser criado ou alterado;
- apresente a classe, método ou trecho afetado e o código sugerido;
- apresente somente imports, campos, métodos ou trechos novos ou alterados;
- aguarde o usuário fazer as alterações que considerar convenientes;
- revise a implementação diretamente na branch aberta;
- só avance para o próximo item depois da revisão do item atual;
- não marque um item como concluído antes de revisar sua implementação.

## Arquitetura

Leia [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) e o `AGENT.md` mais próximo antes de alterar uma pasta de `lib`. Use `boards/mobile` como referência de organização, preservando as decisões específicas do Medico. Em `lib`, as regras adicionais estão em [lib/AGENT.md](lib/AGENT.md).
