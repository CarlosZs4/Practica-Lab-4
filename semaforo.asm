.data
# Mensajes para cada estado
msg_verde:      .asciiz "Semáforo en verde, esperando pulsador\n"
msg_pulsado:    .asciiz "Pulsador activado: en 20 segundos, el semáforo cambiará a amarillo\n"
msg_amarillo:   .asciiz "Semáforo en amarillo, en 10 segundos, semáforo en rojo\n"
msg_rojo:       .asciiz "Semáforo en rojo, en 30 segundos, semáforo en verde\n"
nuevaLinea:        .asciiz "\n"

# Constantes de tiempo (en milisegundos)
tiempo_verde:   .word 0           # Espera indefinida hasta pulsar
tiempo_amarillo: .word 20000      # 20 segundos
tiempo_rojo:     .word 10000      # 10 segundos
tiempo_rojo_verde: .word 30000    # 30 segundos

# Variables de estado
estado:         .word 0           # 0=verde, 1=espera_amarillo, 2=amarillo, 3=rojo
tiempo_inicio:  .word 0           # Para almacenar cuando comenzó el estado actual

.text
.globl main

main:
    # Estado inicial: verde
    li $t0, 0
    sw $t0, estado
    jal mostrar_estado
    
cicloMain:
    # Dependiendo del estado, hacer diferentes cosas
    lw $t0, estado
    
    beq $t0, 0, estado_verde
    beq $t0, 1, estado_espera_amarillo
    beq $t0, 2, estado_amarillo
    beq $t0, 3, estado_rojo
    
    j cicloMain

estado_verde:
    # Verificar si se pulsó 's'
    li $v0, 12            # syscall para leer carácter
    syscall
    
    beq $v0, 's', pulsador_activado
    beq $v0, 'S', pulsador_activado
    
    j cicloMain

pulsador_activado:
    # Cambiar a estado espera amarillo
    li $t0, 1
    sw $t0, estado
    
    # Guardar tiempo actual
    li $v0, 30
    syscall
    sw $a0, tiempo_inicio
    
    jal mostrar_estado
    j cicloMain

estado_espera_amarillo:
    # Verificar si han pasado 20 segundos
    li $v0, 30
    syscall
    lw $t1, tiempo_inicio
    sub $t2, $a0, $t1     # Tiempo transcurrido
    
    lw $t3, tiempo_amarillo
    blt $t2, $t3, cicloMain
    
    # Cambiar a estado amarillo
    li $t0, 2
    sw $t0, estado
    
    # Guardar tiempo actual
    li $v0, 30
    syscall
    sw $a0, tiempo_inicio
    
    jal mostrar_estado
    j cicloMain

estado_amarillo:
    # Verificar si han pasado 10 segundos
    li $v0, 30
    syscall
    lw $t1, tiempo_inicio
    sub $t2, $a0, $t1     # Tiempo transcurrido
    
    lw $t3, tiempo_rojo
    blt $t2, $t3, cicloMain
    
    # Cambiar a estado rojo
    li $t0, 3
    sw $t0, estado
    
    # Guardar tiempo actual
    li $v0, 30
    syscall
    sw $a0, tiempo_inicio
    
    jal mostrar_estado
    j cicloMain

estado_rojo:
    # Verificar si han pasado 30 segundos
    li $v0, 30
    syscall
    lw $t1, tiempo_inicio
    sub $t2, $a0, $t1     # Tiempo transcurrido
    
    lw $t3, tiempo_rojo_verde
    blt $t2, $t3, cicloMain
    
    # Volver a estado verde
    li $t0, 0
    sw $t0, estado
    
    jal mostrar_estado
    j cicloMain

mostrar_estado:
    # Mostrar mensaje según el estado actual
    lw $t0, estado
    
    beq $t0, 0, mostrar_verde
    beq $t0, 1, mostrar_pulsado
    beq $t0, 2, mostrar_amarillo
    beq $t0, 3, mostrar_rojo
    
    jr $ra

mostrar_verde:
    li $v0, 4
    la $a0, msg_verde
    syscall
    jr $ra

mostrar_pulsado:
    li $v0, 4
    la $a0, msg_pulsado
    syscall
    jr $ra

mostrar_amarillo:
    li $v0, 4
    la $a0, msg_amarillo
    syscall
    jr $ra

mostrar_rojo:
    li $v0, 4
    la $a0, msg_rojo
    syscall
    jr $ra
