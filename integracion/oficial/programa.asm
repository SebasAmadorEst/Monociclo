 .text
.globl _start
_start:
    addi x1,x0,10
    addi x2,x0,20
    add x3,x1,x2
    sw x3,0(x0)
    lw x4,0(x0)
    beq x3,x4,salto
    addi x5,x0,99
salto: jal x6,destino
    addi x5,x0,88
destino: lui x8,0x12345
alto: jal x0,alto
