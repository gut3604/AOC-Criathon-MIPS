.data
mapa:               .word 1, 0, 2, 0, 3     # vetor de 5 words de 4 bytes cada, com o jogador no setor 0, o gerador no 2 e a capsula no 4
pos_jogador:        .word 0                 # indice, de 0 a 4, do setor onde o jogador esta
pos_alien:          .word 4                 # indice, de 0 a 4, do setor onde o alien esta (ele comeca na capsula)
bateria:            .word 100               # carga do radar em porcentagem, sendo que cada uso gasta 20
gerador_ligado:     .word 0                 # flag que vale 0 quando o gerador esta desligado e 1 quando esta ligado

str_sala0:          .asciiz "Dormitorio"    # nomes dos setores, cada um terminado pelo caractere nulo
str_sala1:          .asciiz "Corredor"
str_sala2:          .asciiz "Gerador"
str_sala3:          .asciiz "Dutos"
str_sala4:          .asciiz "Capsula"
nomes_salas:        .word str_sala0, str_sala1, str_sala2, str_sala3, str_sala4   # vetor de ponteiros, em que cada word guarda o endereco de uma das strings acima

# Strings da interface, usadas no desenho do mapa e na telemetria
str_titulo:         .asciiz "=== ALIEN: MIPS ===\nMissao: Ligue o Gerador (Setor 2) e fuja pela Capsula (Setor 4)!\n"
str_divisor:        .asciiz "\n======================================================\n"
str_nave_header:    .asciiz "NAVE: "
str_box_jog:        .asciiz "[ J ] "        # caixa desenhada quando a casa do mapa vale 1
str_box_ger_off:    .asciiz "[ G ] "        # caixa desenhada quando a casa vale 2 e o gerador esta desligado
str_box_ger_on:     .asciiz "[ G*] "        # caixa desenhada quando a casa vale 2 e o gerador esta ligado
str_box_cap:        .asciiz "[ C ] "        # caixa desenhada quando a casa vale 3
str_box_vazio:      .asciiz "[   ] "        # caixa desenhada quando a casa vale 0
str_telemetria1:    .asciiz "\nSetor Atual: ["
str_telemetria2:    .asciiz "] "
str_telemetria3:    .asciiz " | Bateria: "
str_telemetria4:    .asciiz "% | Gerador: "
str_ger_on_txt:     .asciiz "LIGADO\n"
str_ger_off_txt:    .asciiz "DESLIGADO\n"
str_comandos:       .asciiz "Comandos: [1] Direita  [2] Esquerda  [3] Radar/Repelir  [4] Interagir  [0] Sair\nEscolha: "

# Strings das mensagens e eventos do jogo
str_abortado:       .asciiz "\n>> Missao abortada pelo tripulante.\n"
str_parede_dir:     .asciiz ">> Fim do corredor! Parede a frente.\n"
str_parede_esq:     .asciiz ">> Parede a esquerda! Nao ha como recuar mais.\n"
str_sem_interacao:  .asciiz ">> Nao ha nenhum mecanismo interativo neste setor.\n"
str_gerador_ligou:  .asciiz ">> ALAVANCA PUXADA! Energia restaurada na estacao!\n>> O estrondo do gerador assustou o Alien, afugentando-o para o Setor 0!\n"
str_vitoria:        .asciiz "\nTRAVAS LIBERADAS! CAPSULA LANCADA COM SUCESSO! VOCE ESCAPOU!\n"
str_capsula_sem_eng:.asciiz ">> A capsula de fuga esta sem energia! Ligue o Gerador no Setor 2 primeiro.\n"
str_cmd_invalido:   .asciiz ">> Comando desconhecido! Digite apenas valores de 0 a 4.\n"
str_radar_sem_bat:  .asciiz ">> [AVISO] Bateria insuficiente para operar o radar!\n"
str_radar_bip1:     .asciiz ">> [RADAR BIP... BIP...] Criatura detectada a "
str_radar_bip2:     .asciiz " setor(es) de distancia!\n"
str_repelir_setor4: .asciiz ">> [PULSO SONORO] O alarme do radar afugentou a criatura para o Setor 4!\n"
str_repelir_setor0: .asciiz ">> [PULSO SONORO] O alarme do radar afugentou a criatura para o Setor 0!\n"
str_alien_moveu:    .asciiz ">> Sons metalicos ecoam na tubulacao... a criatura se moveu!\n"
str_alien_devorou:  .asciiz "\nO ALIEN IRROMPEU NO SEU SETOR! Voce foi devorado...\n"
str_fim_de_jogo:    .asciiz "\n=== FIM DE JOGO ===\n"

.text
.globl main                                 # torna o rotulo main visivel, pois ele e o ponto de entrada do programa

# ---------- main: imprime o titulo uma unica vez e em seguida entra no laco do jogo ----------
main:
    la   $a0, str_titulo                    # $a0 recebe o endereco da string do titulo, que e o argumento do syscall
    li   $v0, 4                             # $v0 recebe 4, que e o codigo do syscall print_string
    syscall                                 # imprime a string cujo endereco esta em $a0

# ---------- game_loop: laco principal, que desenha o mapa, le o comando, executa a acao e depois move o alien ----------
game_loop:
    la   $a0, mapa                          # primeiro argumento: $a0 recebe o endereco base do vetor mapa
    lw   $a1, pos_jogador                   # segundo argumento: $a1 recebe o valor de pos_jogador lido da memoria
    lw   $a2, bateria                       # terceiro argumento: $a2 recebe a carga atual da bateria
    lw   $a3, gerador_ligado                # quarto argumento: $a3 recebe a flag do gerador
    jal  desenhar_mapa                      # salta para desenhar_mapa e guarda em $ra o endereco de retorno

    li   $v0, 5                             # $v0 recebe 5, que e o codigo do syscall read_int
    syscall                                 # le um inteiro do teclado, e o resultado volta em $v0
    move $a0, $v0                           # $a0 recebe o comando digitado, que sera o argumento de processar_acao_jogador

    jal  processar_acao_jogador             # executa a acao escolhida, e o codigo de resultado volta em $v0
    move $s0, $v0                           # $s0 guarda o codigo de resultado, pois registradores $s sobrevivem a outras chamadas

    li   $t0, 3                             # $t0 recebe 3, que e o codigo de abandono da missao
    beq  $s0, $t0, fim_jogo                 # se $s0 for igual a 3, desvia para fim_jogo
    li   $t0, 2                             # $t0 recebe 2, que e o codigo de vitoria
    beq  $s0, $t0, fim_jogo                 # se $s0 for igual a 2, desvia para fim_jogo

    bnez $s0, game_loop                     # se $s0 for diferente de zero (codigo 1), a acao nao gastou turno, entao volta ao inicio sem mover o alien

    jal  turno_alien                        # chegando aqui o codigo foi 0, ou seja, o turno passou e o alien se move
    bnez $v0, fim_jogo                      # se turno_alien devolveu 1, o jogador foi devorado e o jogo termina

    j    game_loop                          # salto incondicional para a proxima rodada

# ---------- fim_jogo: imprime a mensagem final e encerra o programa ----------
fim_jogo:
    la   $a0, str_fim_de_jogo               # $a0 recebe o endereco da string de fim de jogo
    li   $v0, 4                             # codigo do syscall print_string
    syscall

    li   $v0, 10                            # $v0 recebe 10, que e o codigo do syscall exit
    syscall                                 # encerra o programa

# ---------- mover_no_vetor: atualiza o mapa quando o jogador anda ----------
# Recebe em $a0 o endereco base do mapa, em $a1 a posicao antiga e em $a2 a posicao nova.
# Restaura na casa antiga o que existia nela (gerador, capsula ou vazio) e grava 1 (jogador) na casa nova.
mover_no_vetor:
    li   $t0, 2                             # $t0 recebe 2, que e o indice do setor do gerador
    beq  $a1, $t0, rest_gerador             # se a posicao antiga era 2, a casa precisa voltar a ser gerador
    li   $t0, 4                             # $t0 recebe 4, que e o indice do setor da capsula
    beq  $a1, $t0, rest_capsula             # se a posicao antiga era 4, a casa precisa voltar a ser capsula
    li   $t1, 0                             # nos demais casos, $t1 recebe 0, o valor de casa vazia
    j    grava_antiga                       # pula direto para a gravacao

rest_gerador:
    li   $t1, 2                             # $t1 recebe 2, o valor do gerador que sera restaurado
    j    grava_antiga

rest_capsula:
    li   $t1, 3                             # $t1 recebe 3, o valor da capsula que sera restaurado

grava_antiga:
    sll  $t2, $a1, 2                        # desloca a posicao antiga 2 bits a esquerda, o que multiplica por 4 e gera o deslocamento em bytes
    add  $t3, $a0, $t2                      # soma a base ao deslocamento, entao $t3 passa a apontar para a casa antiga do mapa
    sw   $t1, 0($t3)                        # grava na casa antiga o valor restaurado que esta em $t1

    sll  $t4, $a2, 2                        # multiplica a posicao nova por 4 para obter o deslocamento em bytes
    add  $t5, $a0, $t4                      # $t5 passa a apontar para a casa nova do mapa
    li   $t6, 1                             # $t6 recebe 1, que e o valor do jogador
    sw   $t6, 0($t5)                        # grava o jogador na casa nova

    jr   $ra                                # retorna ao chamador saltando para o endereco guardado em $ra

# ---------- desenhar_mapa: imprime a nave e a telemetria ----------
# Recebe em $a0 a base do mapa, em $a1 a posicao do jogador, em $a2 a bateria e em $a3 a flag do gerador.
# Como e uma funcao folha (nao chama outra com jal), ela nao precisa salvar $ra na pilha.
desenhar_mapa:
    move $t9, $a0                           # $t9 guarda a base do mapa, ja que $a0 sera reaproveitado pelos syscalls
    move $t8, $a1                           # $t8 guarda a posicao do jogador
    move $t7, $a2                           # $t7 guarda a bateria
    move $t6, $a3                           # $t6 guarda a flag do gerador

    la   $a0, str_divisor                   # imprime a linha divisoria
    li   $v0, 4
    syscall
    la   $a0, str_nave_header               # imprime o cabecalho NAVE
    li   $v0, 4
    syscall

    li   $t0, 0                             # $t0 e o indice i do laco e comeca em 0
loop_salas:                                 # laco que percorre i de 0 a 4 desenhando a caixa de cada casa do mapa
    li   $t1, 5                             # $t1 recebe 5, que e o tamanho do vetor e serve de limite do laco
    bge  $t0, $t1, fim_loop_salas           # se i for maior ou igual a 5, sai do laco (bge e uma pseudo-instrucao montada com slt e beq)

    sll  $t2, $t0, 2                        # $t2 recebe i vezes 4, ou seja, o deslocamento em bytes
    add  $t3, $t9, $t2                      # $t3 passa a apontar para a casa i do mapa
    lw   $t4, 0($t3)                        # $t4 recebe o conteudo dessa casa

    li   $t5, 1                             # $t5 recebe a constante que sera comparada
    beq  $t4, $t5, desenha_jog              # se a casa vale 1, desenha o jogador
    li   $t5, 2
    beq  $t4, $t5, desenha_ger              # se a casa vale 2, desenha o gerador
    li   $t5, 3
    beq  $t4, $t5, desenha_cap              # se a casa vale 3, desenha a capsula

    la   $a0, str_box_vazio                 # se nenhum caso bateu, a casa vale 0 e a caixa e vazia
    li   $v0, 4
    syscall
    j    prox_sala_loop                     # segue para a proxima iteracao

desenha_jog:
    la   $a0, str_box_jog                   # imprime a caixa do jogador
    li   $v0, 4
    syscall
    j    prox_sala_loop

desenha_ger:
    bnez $t6, ger_ligado_box                # se a flag do gerador em $t6 for diferente de zero, desenha a versao ligada
    la   $a0, str_box_ger_off               # caso contrario, imprime a caixa do gerador desligado
    li   $v0, 4
    syscall
    j    prox_sala_loop

ger_ligado_box:
    la   $a0, str_box_ger_on                # imprime a caixa do gerador ligado
    li   $v0, 4
    syscall
    j    prox_sala_loop

desenha_cap:
    la   $a0, str_box_cap                   # imprime a caixa da capsula e continua direto em prox_sala_loop
    li   $v0, 4
    syscall

prox_sala_loop:
    addi $t0, $t0, 1                        # soma 1 ao indice i
    j    loop_salas                         # volta para o teste do laco

fim_loop_salas:                             # terminado o mapa, imprime a telemetria
    la   $a0, str_telemetria1               # imprime o texto Setor Atual
    li   $v0, 4
    syscall

    move $a0, $t8                           # $a0 recebe a posicao do jogador, que e um inteiro
    li   $v0, 1                             # $v0 recebe 1, que e o codigo do syscall print_int
    syscall                                 # imprime o numero do setor

    la   $a0, str_telemetria2               # imprime o fechamento do colchete
    li   $v0, 4
    syscall

    la   $t1, nomes_salas                   # $t1 recebe o endereco base do vetor de ponteiros
    sll  $t2, $t8, 2                        # $t2 recebe a posicao do jogador vezes 4
    add  $t3, $t1, $t2                      # $t3 passa a apontar para o ponteiro do nome do setor atual
    lw   $a0, 0($t3)                        # $a0 recebe esse ponteiro, que e o endereco da string com o nome do setor
    li   $v0, 4
    syscall                                 # imprime o nome do setor atual

    la   $a0, str_telemetria3               # imprime o rotulo da bateria
    li   $v0, 4
    syscall

    move $a0, $t7                           # $a0 recebe o valor da bateria
    li   $v0, 1                             # codigo do syscall print_int
    syscall

    la   $a0, str_telemetria4               # imprime o rotulo do gerador
    li   $v0, 4
    syscall

    bnez $t6, ger_txt_ligado                # se o gerador estiver ligado, imprime LIGADO
    la   $a0, str_ger_off_txt               # caso contrario, imprime DESLIGADO
    li   $v0, 4
    syscall
    j    menu_fim

ger_txt_ligado:
    la   $a0, str_ger_on_txt                # imprime LIGADO
    li   $v0, 4
    syscall

menu_fim:
    la   $a0, str_comandos                  # imprime o menu de comandos
    li   $v0, 4
    syscall

    jr   $ra                                # retorna para o game_loop

# ---------- processar_acao_jogador: interpreta o comando digitado ----------
# Recebe o comando (de 0 a 4) em $a0 e devolve em $v0 o codigo de resultado (0, 1, 2 ou 3).
# Como chama outras funcoes, ela salva $ra e os registradores $s que usa na pilha.
processar_acao_jogador:
    addi $sp, $sp, -16                      # prologo: reserva 16 bytes na pilha, ou seja, espaco para 4 words
    sw   $ra, 12($sp)                       # salva o endereco de retorno, que seria sobrescrito pelos jal internos
    sw   $s0, 8($sp)                        # salva $s0 do chamador, pois pela convencao os registradores $s devem ser preservados
    sw   $s1, 4($sp)                        # salva $s1
    sw   $s2, 0($sp)                        # salva $s2

    move $s0, $a0                           # $s0 guarda o comando, ja que $a0 sera reaproveitado

    bnez $s0, testa_acao_1                  # se o comando for diferente de 0, passa a testar os outros comandos
    la   $a0, str_abortado                  # comando 0: imprime a mensagem de missao abortada
    li   $v0, 4
    syscall
    li   $v0, 3                             # devolve 3, que indica abandono
    j    epilogo_acao

testa_acao_1:                               # comando 1: mover para a direita
    li   $t0, 1
    bne  $s0, $t0, testa_acao_2             # se o comando nao for 1, testa o proximo
    lw   $s1, pos_jogador                   # $s1 recebe a posicao atual do jogador
    li   $t1, 4                             # $t1 recebe 4, que e o ultimo setor
    bge  $s1, $t1, parede_direita_msg       # se o jogador ja esta no setor 4, ele bate na parede

    move $a1, $s1                           # o argumento $a1 recebe a posicao antiga
    addi $s2, $s1, 1                        # $s2 recebe a posicao nova, que e a antiga mais 1
    sw   $s2, pos_jogador                   # grava a nova posicao na memoria
    la   $a0, mapa                          # o argumento $a0 recebe a base do mapa
    move $a2, $s2                           # o argumento $a2 recebe a posicao nova
    jal  mover_no_vetor                     # atualiza o vetor mapa

    li   $v0, 0                             # devolve 0, pois o turno foi gasto e o alien vai se mover
    j    epilogo_acao

parede_direita_msg:
    la   $a0, str_parede_dir                # avisa que nao da para seguir adiante
    li   $v0, 4
    syscall
    li   $v0, 1                             # devolve 1, pois o turno nao conta
    j    epilogo_acao

testa_acao_2:                               # comando 2: mover para a esquerda
    li   $t0, 2
    bne  $s0, $t0, testa_acao_3             # se o comando nao for 2, testa o proximo
    lw   $s1, pos_jogador                   # $s1 recebe a posicao atual
    blez $s1, parede_esquerda_msg           # se a posicao for menor ou igual a 0, o jogador ja esta na borda esquerda

    move $a1, $s1                           # o argumento $a1 recebe a posicao antiga
    addi $s2, $s1, -1                       # $s2 recebe a posicao nova, que e a antiga menos 1
    sw   $s2, pos_jogador                   # grava a nova posicao
    la   $a0, mapa                          # o argumento $a0 recebe a base do mapa
    move $a2, $s2                           # o argumento $a2 recebe a posicao nova
    jal  mover_no_vetor                     # atualiza o mapa

    li   $v0, 0                             # devolve 0, pois o turno foi gasto
    j    epilogo_acao

parede_esquerda_msg:
    la   $a0, str_parede_esq                # avisa que ha uma parede a esquerda
    li   $v0, 4
    syscall
    li   $v0, 1                             # devolve 1, pois o turno nao conta
    j    epilogo_acao

testa_acao_3:                               # comando 3: radar e pulso repelente
    li   $t0, 3
    bne  $s0, $t0, testa_acao_4             # se o comando nao for 3, testa o proximo
    jal  acionar_radar                      # usa o radar, porem o valor que ele devolve em $v0 e ignorado aqui
    li   $v0, 1                             # devolve 1, entao usar o radar nao faz o alien andar
    j    epilogo_acao

testa_acao_4:                               # comando 4: interagir com o setor
    li   $t0, 4
    bne  $s0, $t0, comando_desconhecido     # se o comando tambem nao for 4, ele e invalido
    lw   $s1, pos_jogador                   # $s1 recebe a posicao atual

    li   $t1, 2
    bne  $s1, $t1, checa_setor_capsula      # se o jogador nao esta no setor 2, verifica se ele esta na capsula
    li   $t2, 1                             # o jogador esta no gerador, entao $t2 recebe 1
    sw   $t2, gerador_ligado                # liga o gerador gravando 1 na flag
    sw   $zero, pos_alien                   # grava 0 em pos_alien, afugentando o alien ($zero e o registrador que vale sempre 0)
    la   $a0, str_gerador_ligou             # imprime a mensagem do gerador
    li   $v0, 4
    syscall
    li   $v0, 0                             # devolve 0, pois o turno foi gasto
    j    epilogo_acao

checa_setor_capsula:
    li   $t1, 4
    bne  $s1, $t1, interacao_invalida       # se o jogador nao esta no setor 4, nao ha nada com que interagir
    lw   $t2, gerador_ligado                # $t2 recebe a flag do gerador
    beqz $t2, capsula_travada               # se o gerador estiver desligado, a capsula esta sem energia

    la   $a0, str_vitoria                   # com o gerador ligado e o jogador na capsula, ocorre a vitoria
    li   $v0, 4
    syscall
    li   $v0, 2                             # devolve 2, que indica vitoria
    j    epilogo_acao

capsula_travada:
    la   $a0, str_capsula_sem_eng           # avisa que e preciso ligar o gerador antes
    li   $v0, 4
    syscall
    li   $v0, 1                             # devolve 1, pois o turno nao conta
    j    epilogo_acao

interacao_invalida:
    la   $a0, str_sem_interacao             # avisa que o setor nao tem mecanismo interativo
    li   $v0, 4
    syscall
    li   $v0, 1                             # devolve 1, pois o turno nao conta
    j    epilogo_acao

comando_desconhecido:
    la   $a0, str_cmd_invalido              # avisa que o comando esta fora do intervalo de 0 a 4
    li   $v0, 4
    syscall
    li   $v0, 1                             # devolve 1 e continua direto no epilogo

epilogo_acao:                               # epilogo: restaura os registradores na ordem inversa e libera a pilha
    lw   $s2, 0($sp)                        # restaura $s2
    lw   $s1, 4($sp)                        # restaura $s1
    lw   $s0, 8($sp)                        # restaura $s0
    lw   $ra, 12($sp)                       # restaura o endereco de retorno original
    addi $sp, $sp, 16                       # devolve os 16 bytes reservados na pilha
    jr   $ra                                # volta para o game_loop, com o codigo ja guardado em $v0

# ---------- acionar_radar: mede a distancia ate o alien e, caso ele esteja perto, o repele ----------
# Devolve em $v0 a distancia medida, ou -1 quando falta bateria. Trata-se de uma funcao folha.
acionar_radar:
    lw   $t0, bateria                       # $t0 recebe a carga atual
    li   $t1, 20                            # $t1 recebe 20, que e o custo de cada uso do radar
    blt  $t0, $t1, sem_carga_bateria        # se a bateria for menor que 20, o radar nao funciona

    sub  $t0, $t0, $t1                      # subtrai 20 da carga
    sw   $t0, bateria                       # grava a nova carga na memoria

    lw   $t2, pos_alien                     # $t2 recebe a posicao do alien
    lw   $t3, pos_jogador                   # $t3 recebe a posicao do jogador
    sub  $t4, $t2, $t3                      # $t4 recebe a posicao do alien menos a do jogador, valor que pode ser negativo
    bgez $t4, distancia_ok                  # se $t4 for maior ou igual a zero, ele ja e o valor absoluto
    sub  $t4, $zero, $t4                    # caso contrario, subtrai $t4 de zero, invertendo o sinal para obter o valor absoluto

distancia_ok:
    la   $a0, str_radar_bip1                # imprime o inicio da mensagem do radar
    li   $v0, 4
    syscall

    move $a0, $t4                           # $a0 recebe a distancia
    li   $v0, 1                             # codigo do syscall print_int
    syscall

    la   $a0, str_radar_bip2                # imprime o final da mensagem do radar
    li   $v0, 4
    syscall

    li   $t5, 2                             # $t5 recebe 2, que e o alcance do pulso repelente
    bgt  $t4, $t5, fim_radar                # se a distancia for maior que 2, o radar apenas detecta e nao repele

    li   $t6, 3
    bge  $t3, $t6, repele_para_zero         # se o jogador esta no setor 3 ou 4, manda o alien para o extremo oposto, o setor 0
    li   $t7, 4                             # se o jogador esta entre os setores 0 e 2, $t7 recebe 4
    sw   $t7, pos_alien                     # o alien e jogado para o setor 4, a capsula
    la   $a0, str_repelir_setor4
    li   $v0, 4
    syscall
    j    fim_radar

repele_para_zero:
    sw   $zero, pos_alien                   # o alien e jogado para o setor 0, o dormitorio
    la   $a0, str_repelir_setor0
    li   $v0, 4
    syscall

fim_radar:
    move $v0, $t4                           # $v0 recebe a distancia medida como valor de retorno
    jr   $ra                                # volta para processar_acao_jogador

sem_carga_bateria:
    la   $a0, str_radar_sem_bat             # avisa que a bateria e insuficiente
    li   $v0, 4
    syscall
    li   $v0, -1                            # devolve -1, indicando que o radar nao operou
    jr   $ra

# ---------- turno_alien: o alien da um passo em direcao ao jogador ----------
# Devolve em $v0 o valor 1 se alcancou o jogador, o que significa derrota, ou 0 caso contrario. Trata-se de uma funcao folha.
turno_alien:
    lw   $t0, pos_alien                     # $t0 recebe a posicao do alien
    lw   $t1, pos_jogador                   # $t1 recebe a posicao do jogador

    bgt  $t0, $t1, alien_recua_esq          # se o alien esta a direita do jogador, ele anda para a esquerda
    blt  $t0, $t1, alien_avanca_dir         # se o alien esta a esquerda do jogador, ele anda para a direita
    j    alien_pos_atualizada               # se estao na mesma posicao, o alien nao anda, pois o jogador entrou no setor dele

alien_recua_esq:
    addi $t0, $t0, -1                       # subtrai 1 da posicao do alien
    j    alien_pos_atualizada

alien_avanca_dir:
    addi $t0, $t0, 1                        # soma 1 a posicao do alien

alien_pos_atualizada:
    sw   $t0, pos_alien                     # grava a nova posicao do alien na memoria

    la   $a0, str_alien_moveu               # avisa que o alien se moveu
    li   $v0, 4
    syscall

    bne  $t0, $t1, alien_sobreviveu         # se o alien esta num setor diferente do jogador, o jogador escapou neste turno
    la   $a0, str_alien_devorou             # se estao no mesmo setor, o jogador foi devorado
    li   $v0, 4
    syscall
    li   $v0, 1                             # devolve 1, que indica derrota
    jr   $ra

alien_sobreviveu:
    li   $v0, 0                             # devolve 0, entao o jogo continua
    jr   $ra
