# MIPS: Isolation

## Apresentação

- **Nome do produto:** MIPS: Isolation
- **Integrantes:** Gustavo Silva de Oliveira; Gabriel Arcanjo Rosa Vieira; Felipe Scarpin Mesquita; Gabriel Santana Albuquerque de Moraes.
- **Objetivo:** Jogo de sobrevivência tática em turnos, inspirado em *Alien: Isolation*, ambientado em uma estação espacial de 5 setores lineares. O jogador deve ligar o gerador (setor 2) e alcançar a cápsula de fuga (setor 4) antes de ser alcançado pelo Alien.

**Funcionalidades:**
- Mapa e telemetria em texto: exibe a cada turno os 5 setores da estação, a posição do jogador, a bateria e o estado do gerador.
- Movimentação entre setores: permite avançar ou recuar pelos setores 0 a 4, respeitando as paredes nas extremidades.
- Radar com pulso repelente: consome 20% de bateria para informar a distância até o Alien e afugentá-lo caso esteja a 2 setores ou menos.
- Interação com mecanismos: permite ligar o gerador (setor 2), restaurando a energia e afastando o Alien, e lançar a cápsula de fuga (setor 4) para vencer.
- Perseguição por turnos: move o Alien 1 setor em direção ao jogador após ações que consomem turno, encerrando o jogo em derrota se ambos coincidirem no mesmo setor.
- Validação de entradas e saída segura: rejeita comandos fora de 0–4 sem avançar o turno e permite encerrar a partida com o comando 0.

---

## Como executar

- **Arquivo principal:** `src/Alien.asm`
- **Versão:** MARS 4.5.
- **Configurações do MARS:** Configurações padrão.

**Passos para iniciar o programa:**
1. Baixe ou clone o repositório do GitHub.
2. Abra o MARS 4.5.
3. Acesse `File -> Open...` e selecione `src/Alien.asm`.
4. Monte o programa em `Run -> Assemble` (`F3`).
5. Inicie a execução em `Run -> Go` (`F5`).
6. Interaja pelo console na aba **Run I/O**, digitando o número do comando desejado e pressionando `Enter`.

**Instruções de Interação:**

A cada rodada, o programa exibe o mapa da estação, o setor atual, a bateria e o estado do gerador, aguardando um número inteiro de `0` a `4`:

| Entrada | Ação | Efeito no turno do Alien |
| :---: | :--- | :--- |
| `1` | Mover para a direita | Avança 1 setor |
| `2` | Mover para a esquerda | Avança 1 setor |
| `3` | Acionar radar (-20% de bateria) | Não avança |
| `4` | Interagir no setor atual (Gerador no setor 2 / Cápsula no setor 4) | Avança turno ao ligar o Gerador / Encerra na Cápsula ligada |
| `0` | Encerra o programa | Encerra o jogo |

- Condição de vitória: ligar o Gerador (comando `4` no setor `2`) e lançar a Cápsula (comando `4` no setor `4`).
- Condição de derrota: o Alien alcançar o mesmo setor do jogador.
- Observação sobre entrada: digite apenas números inteiros.

---

## Organização do Código

**Quantidade total de linhas úteis de instruções MIPS:** 277 linhas.

**Estruturas de dados:**
- `mapa` (linha 2): vetor de 5 inteiros que representa os setores da estação (`0` = vazio, `1` = jogador, `2` = gerador, `3` = cápsula), inicializado em `{1, 0, 2, 0, 3}`.
- Variáveis de estado (linhas 3–6): `pos_jogador` (`0`), `pos_alien` (`4`), `bateria` (`100`) e `gerador_ligado` (`0`).
- `str_sala0`–`str_sala4` e `nomes_salas` (linhas 8–13): strings `.asciiz` com os nomes dos setores e vetor de ponteiros indexado pelo setor atual.
- Strings de interface e eventos (linhas 16–48): textos do mapa, telemetria, menu de comandos e mensagens de eventos do jogo.

**Principais procedimentos:**

| Procedimento | Linhas | Linhas úteis | Papel no programa |
| :--- | :---: | :---: | :--- |
| `main` (`game_loop`, `fim_jogo`) | 54–93 | 26 | Imprime o título, executa o laço de turnos, lê comandos (`syscall 5`), coordena os procedimentos e encerra com `syscall 10`. |
| `mover_no_vetor` | 98–123 | 17 | Restaura o marcador da casa anterior em `mapa` (gerador, cápsula ou vazio) e grava o jogador (`1`) na nova posição. |
| `desenhar_mapa` | 128–238 | 80 | Percorre `mapa[0-4]` em laço, imprime a nave em ASCII, consulta `nomes_salas` e exibe telemetria e menu. |
| `processar_acao_jogador` | 243–367 | 94 | Valida e executa os comandos `0–4`, chama `mover_no_vetor` e `acionar_radar` e retorna status em `$v0` (`0` turno gasto, `1` sem turno, `2` vitória, `3` saída). |
| `acionar_radar` | 371–425 | 40 | Verifica e consome 20% da bateria, calcula a distância absoluta até o Alien, repele a criatura se distância `<= 2` e retorna a distância (ou `-1` sem bateria). |
| `turno_alien` | 429–460 | 20 | Move o Alien 1 setor em direção ao jogador e retorna `1` em caso de captura (derrota) ou `0` caso contrário. |

**Localização dos requisitos técnicos exigidos:**

| Requisito técnico | Localização em `src/Alien.asm` |
| :--- | :--- |
| Decisões e repetições | Laços `game_loop` (linhas 60–84) e `loop_salas` em `desenhar_mapa` (linhas 142–188); cadeias de desvios (`beq`, `bne`, `bge`, `blez`, `blt`, `bgt`, `bnez`, `beqz`) em `processar_acao_jogador` (linhas 252–360), `acionar_radar` (linhas 374–402) e `turno_alien` (linhas 433–451). |
| Vetores e strings | Vetor de inteiros `mapa` (linha 2) e vetor de strings `nomes_salas` / `.asciiz` (linhas 8–13), indexados com deslocamento de 4 bytes (`sll` por 2 + `add` + `lw`/`sw`) em `mover_no_vetor` (linhas 114–121) e `desenhar_mapa` (linhas 146–148 e 203–206). |
| Pelo menos 3 procedimentos | 6 procedimentos: `main`, `mover_no_vetor`, `desenhar_mapa`, `processar_acao_jogador`, `acionar_radar` e `turno_alien`. |
| Parâmetros e retornos | Passagem de argumentos via `$a0`–`$a3` (linhas 61–65, 69–71, 266–271 e 289–294) e valores de retorno via `$v0` em `processar_acao_jogador`, `acionar_radar` e `turno_alien`. |
| Uso da pilha (`$sp`) | Início (linhas 244–248) e retorno (linhas 361–367) de `processar_acao_jogador`, alocando e liberando 16 bytes para salvar e restaurar `$ra`, `$s0`, `$s1` e `$s2`. |
| Preservação de registradores | Temporários `$t0`–`$t9` nos procedimentos que não fazem chamadas internas; salvamento de `$s0`–`$s2` e `$ra` na pilha em `processar_acao_jogador`; preservação do status da rodada em `$s0` na `main` (linha 72). |
| Entrada inválida e encerramento | `comando_desconhecido` (linhas 355–359) rejeita comandos fora de `0–4` sem consumir turno; comando `0` (linhas 252–257) e `fim_jogo` (linhas 87–93) encerram o programa com `syscall 10`. |

---

## Testes

| Caso de teste | Entradas / Ações | Resultado esperado | Resultado observado |
| :--- | :--- | :--- | :--- |
| 1. Funcionamento normal (vitória) | Sequência de comandos: `1`, `3`, `1`, `4`, `1`, `1`, `4` | Jogador vai ao setor 1 (`Corredor`); radar consome 20% (vai a 80%), detecta o Alien a 2 setores e o repele para o setor 4; jogador vai ao setor 2 (`Gerador`), liga a energia (`[ G* ]`) e afugenta o Alien para o setor 0; avança ao setor 4 (`Capsula`) e vence o jogo. | Executou exatamente como esperado: exibiu `Criatura detectada a 2 setor(es)`, repeliu o Alien para o Setor 4, reduziu a bateria para 80%, ligou o gerador (`LIGADO` / `[ G* ]`), exibiu `TRAVAS LIBERADAS! CAPSULA LANCADA COM SUCESSO! VOCE ESCAPOU!` e encerrou com `=== FIM DE JOGO ===`. |
| 2. Entrada inválida | Comando `7`, seguido de `0` para encerrar | Programa rejeita `7` com aviso de comando desconhecido, mantém o jogador no setor 0 (`Dormitorio`) com 100% de bateria e sem mover o Alien; ao digitar `0`, aborta e encerra normalmente. | Exibiu `>> Comando desconhecido! Digite apenas valores de 0 a 4.`, redesenhou o mapa inalterado (setor 0, bateria 100%, sem movimento do Alien) e, após `0`, exibiu `>> Missao abortada pelo tripulante.` e `=== FIM DE JOGO ===`. |
| 3. Situação limite (parede no setor 0 e bateria esgotada) | No setor 0, digitar `2` (esquerda); em seguida digitar `3` (radar) seis vezes consecutivas; por fim `0` | Comando `2` no setor 0 deve ser bloqueado pela parede esquerda sem consumir turno; os 5 primeiros usos do radar devem reduzir a bateria de 100% até 0% (de 20% em 20%) sem mover o Alien; o 6º uso com 0% deve avisar bateria insuficiente. | O comando `2` exibiu `>> Parede a esquerda! Nao ha como recuar mais.` mantendo o estado; os 5 primeiros comandos `3` reduziram a bateria (`80% -> 60% -> 40% -> 20% -> 0%`) informando distância 4; o 6º comando `3` exibiu `>> [AVISO] Bateria insuficiente para operar o radar!` mantendo 0%; o comando `0` encerrou normalmente. |

---

## Vídeo

[Assistir à demonstração do MIPS: Isolation](https://youtu.be/n87yEPh_S80?is=BKpUMhy4qmRWFImh)

---

## Participação dos Integrantes

| Integrante | Contribuição no desenvolvimento |
| :--- | :--- |
| Gustavo Silva de Oliveira | Implementação dos procedimentos `acionar_radar` e `turno_alien` e organização do repositório no GitHub. |
| Gabriel Arcanjo Rosa Vieira | Implementação da `main` (`game_loop` e `fim_jogo`), do procedimento `mover_no_vetor`, estruturação da seção `.data` e organização da pasta `src/`. |
| Felipe Scarpin Mesquita | Implementação do procedimento `desenhar_mapa` e construção da interface ASCII e telemetria. |
| Gabriel Santana Albuquerque de Moraes | Implementação do procedimento `processar_acao_jogador` (comandos, validações e uso da pilha) e documentação no README. |

---

## Uso de IA e outras fontes

- Ferramentas e materiais utilizados: assistentes de IA (Gemini e Claude) e materiais da aula.
- Finalidade: correção do código em Assembly MIPS e auxílio na estruturação do README.
- Verificação da correção: todo o código e a documentação foram revisados manualmente pelo grupo, montados sem erros no MARS 4.5 e validados por meio da execução prática dos casos de teste.

---

## Limitações conhecidas

Não há limitações identificadas dentro do escopo proposto para o projeto.
