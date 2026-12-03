.text
.globl _start
_start:
    addi x1,x0,5                   # PC=00, 00500093
    addi x2,x0,7                   # PC=04, 00700113
    add x3,x1,x2                   # PC=08, 002081B3
    sw x3,0(x0)                    # PC=0C, 00302023
    lw x4,0(x0)                    # PC=10, 00002203
    beq x3,x4,iguales              # PC=14, 00418463
    addi x5,x0,99                  # PC=18, 06300293
    iguales: lui x6,0x12345        # PC=1C, 12345337
    jal x7,fin                     # PC=20, 008003EF
    addi x5,x0,88                  # PC=24, 05800293
    fin: add x8,x7,x5              # PC=28, 00538433
    bne x3,x4,iguales              # PC=2C, FE4198E3
    addi x9,x8,-1                  # PC=30, FFF40493
    alto: jal x0,alto              # PC=34, 0000006F
