.data
buffer:         .space 256       # Buffer de 256 bytes 
bufferTamanio:    .word 256        # Tamaño del buffer
cabeza:           .word 0          # Puntero de escritura
cola:           .word 0          # Puntero de lectura
tiempoTerminado:    .asciiz "\nTiempo completado. Contenido del buffer:\n"
nuevaLinea:        .asciiz "\n"

.text
.globl main

main:
    # Inicialización
    la $s0, buffer        # $s0 = dirección base del buffer
    lw $s1, bufferTamanio   # $s1 = tamaño del buffer
    sw $zero, cabeza        # cabeza = 0
    sw $zero, cola        # cola = 0
    
cicloMain:
    # Configurar tiempo inicial
    li $v0, 30            # syscall para obtener tiempo del sistema (ms)
    syscall
    move $s2, $a0         # $s2 = tiempo inicial
    
cicloInterno:
    # Verificar si han pasado 20 segundos (20000 ms)
    li $v0, 30            # obtener tiempo actual
    syscall
    sub $t0, $a0, $s2     # $t0 = tiempo transcurrido
    li $t1, 20000         # 20 segundos en ms
    bge $t0, $t1, print_buffer  # si tiempo >= 20s, imprimir buffer
    
    # Intentar leer un carácter del teclado
    li $v0, 12            # syscall para leer carácter
    syscall
    
    # Si no hay carácter disponible, continuar
    beq $v0, $zero, cicloInterno
    
    # Almacenar el carácter en el buffer
    lw $t2, cabeza          # $t2 = índice cabeza
    add $t3, $s0, $t2     # $t3 = dirección de buffer + cabeza
    sb $v0, 0($t3)        # almacenar carácter
    
    # Actualizar cabeza (buffer circular)
    addi $t2, $t2, 1      # cabeza++
    blt $t2, $s1, no_reiniciar_cabeza
    move $t2, $zero       # si cabeza >= tamaño, volver a 0
no_reiniciar_cabeza:
    sw $t2, cabeza          # guardar nuevo cabeza
    
    j cicloInterno
    
print_buffer:
    # Imprimir mensaje de tiempo completado
    li $v0, 4
    la $a0, tiempoTerminado
    syscall
    
    # Imprimir contenido del buffer
    lw $t2, cola          # $t2 = índice cola
    lw $t3, cabeza          # $t3 = índice cabeza
    
    beq $t2, $t3, bufferVacio  # si cola == cabeza, buffer vacío
    
print_loop:
    # Obtener carácter del buffer
    add $t4, $s0, $t2     # $t4 = dirección de buffer + cola
    lb $a0, 0($t4)        # cargar carácter
    
    # Imprimir carácter
    li $v0, 11
    syscall
    
    # Actualizar cola (buffer circular)
    addi $t2, $t2, 1      # cola++
    blt $t2, $s1, no_reiniciar_cola
    move $t2, $zero       # si cola >= tamaño, volver a 0
no_reiniciar_cola:
    
    # Verificar si hemos llegado al cabeza
    beq $t2, $t3, bufferVacio
    j print_loop
    
bufferVacio:
    # Imprimir nueva línea
    li $v0, 4
    la $a0, nuevaLinea
    syscall
    
    # Reiniciar punteros del buffer
    sw $zero, cabeza
    sw $zero, cola
    
    # Volver al bucle principal
    j cicloMain
