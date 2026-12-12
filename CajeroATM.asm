.data
pin_ok:     .word 1234                  # 1. Declarativa (PIN correcto)
saldo:      .word 100000                # 1. Declarativa (Saldo inicial)

msg_pin:    .asciiz "\nIngrese PIN (1234): "
msg_err:    .asciiz "Error en la operacion o PIN.\n"
msg_menu:   .asciiz "\n1. Ver Saldo\n2. Girar Dinero\n3. Salir\nOpcion: "
msg_saldo:  .asciiz "Saldo disponible: $"
msg_monto:  .asciiz "Monto a girar: $"
msg_ok:     .asciiz "Giro exitoso.\n"

.text
.globl main

main:
    # --- VALIDACION DE PIN ---
    la   $a0, msg_pin
    addi $v0, $zero, 4                  # Carga 4 en $v0 (syscall imprimir string)
    syscall

    addi $v0, $zero, 5                  # Carga 5 en $v0 (syscall leer entero)
    syscall
    la   $t9, pin_ok                    # Direccion base de pin_ok
    lw   $t0, 0($t9)                    # Lee PIN desde RAM (Tipo I)
    bne  $v0, $t0, error_salir          # Seleccion: si PIN != 1234, sale (Tipo I)

menu:                                   # --- REPETICION (Bucle principal) ---
    la   $a0, msg_menu
    addi $v0, $zero, 4
    syscall

    addi $v0, $zero, 5                  # Lee opcion del usuario
    syscall
    add  $t0, $v0, $zero                # 2. Asignacion nativa ($t0 = $v0 + 0) (Tipo R)

    addi $t1, $zero, 1                  # $t1 = 1
    beq  $t0, $t1, op_saldo             # 4. Seleccion: if (opcion == 1)
    addi $t1, $zero, 2                  # $t1 = 2
    beq  $t0, $t1, op_girar             # 4. Seleccion: if (opcion == 2)
    addi $t1, $zero, 3                  # $t1 = 3
    beq  $t0, $t1, salir                # 4. Seleccion: if (opcion == 3)
    j    menu                           # Repite el menu (Tipo J)

op_saldo:
    la   $a0, msg_saldo
    addi $v0, $zero, 4
    syscall
    la   $t9, saldo                     # Direccion base de saldo
    lw   $a0, 0($t9)                    # Lee saldo desde RAM
    addi $v0, $zero, 1                  # Syscall 1: imprimir entero
    syscall
    j    menu

op_girar:
    la   $a0, msg_monto
    addi $v0, $zero, 4
    syscall
    addi $v0, $zero, 5                  # Lee monto a girar
    syscall
    add  $a0, $v0, $zero                # Pasa monto como argumento en $a0
    jal  realizar_giro                  # 6. Funcion invocada (Tipo J)
    j    menu

# --- FUNCION INVOCADA ---
realizar_giro:
    la   $t9, saldo                     # Direccion base de saldo
    lw   $t1, 0($t9)                    # Carga saldo actual en $t1

    # Validar si monto <= 0 (equivalente nativo a blez)
    slt  $t2, $zero, $a0                # $t2 = 1 si 0 < monto; $t2 = 0 si monto <= 0 (Tipo R)
    beq  $t2, $zero, giro_invalido      # Si $t2 == 0, el monto es <= 0 -> error

    # Validar si monto > saldo (equivalente nativo a bgt)
    slt  $t2, $t1, $a0                  # $t2 = 1 si saldo < monto (Tipo R)
    bne  $t2, $zero, giro_invalido      # Si $t2 != 0, saldo insuficiente -> error

    sub  $t1, $t1, $a0                  # 3. Operacion matematica: saldo - monto (Tipo R)
    sw   $t1, 0($t9)                    # Guarda nuevo saldo en RAM (Tipo I)
    la   $a0, msg_ok
    addi $v0, $zero, 4
    syscall
    jr   $ra                            # Retorna al menu (Tipo R)

giro_invalido:
    la   $a0, msg_err
    addi $v0, $zero, 4
    syscall
    jr   $ra                            # Retorna al menu

error_salir:
    la   $a0, msg_err
    addi $v0, $zero, 4
    syscall

salir:
    addi $v0, $zero, 10                 # Termina el programa
    syscall