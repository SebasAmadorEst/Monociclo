.text
    addi x1, x0, -8 # 0x000
    addi x2, x0, 3 # 0x004
    addi x3, x0, 1 # 0x008
    add x5, x1, x2 # 0x00C
    sub x5, x1, x2 # 0x010
    and x5, x1, x2 # 0x014
    or x5, x1, x2 # 0x018
    xor x5, x1, x2 # 0x01C
    sll x5, x2, x3 # 0x020
    srl x5, x1, x3 # 0x024
    sra x5, x1, x3 # 0x028
    slt x5, x1, x2 # 0x02C
    sltu x5, x1, x2 # 0x030
    andi x5, x1, 7 # 0x034
    ori x5, x1, 3 # 0x038
    xori x5, x1, -1 # 0x03C
    slli x5, x1, 2 # 0x040
    srli x5, x1, 2 # 0x044
    srai x5, x1, 2 # 0x048
    slti x5, x1, 0 # 0x04C
    sltiu x5, x1, 3 # 0x050
    lui x6, 0x89abd # 0x054
    addi x6, x6, -273 # 0x058
    sw x6, 0(x0) # 0x05C
    lw x5, 0(x0) # 0x060
    sb x1, 1(x0) # 0x064
    lb x5, 1(x0) # 0x068
    lbu x5, 1(x0) # 0x06C
    sh x6, 2(x0) # 0x070
    lh x5, 2(x0) # 0x074
    lhu x5, 2(x0) # 0x078
    lw x5, 0(x0) # 0x07C
    beq x1, x1, .+8 # 0x080
    addi x7, x0, 99 # 0x084
    beq x1, x2, .+8 # 0x088
    addi x7, x0, 99 # 0x08C
    bne x1, x2, .+8 # 0x090
    addi x7, x0, 99 # 0x094
    bne x1, x1, .+8 # 0x098
    addi x7, x0, 99 # 0x09C
    blt x1, x2, .+8 # 0x0A0
    addi x7, x0, 99 # 0x0A4
    blt x2, x1, .+8 # 0x0A8
    addi x7, x0, 99 # 0x0AC
    bge x2, x1, .+8 # 0x0B0
    addi x7, x0, 99 # 0x0B4
    bge x1, x2, .+8 # 0x0B8
    addi x7, x0, 99 # 0x0BC
    bltu x2, x1, .+8 # 0x0C0
    addi x7, x0, 99 # 0x0C4
    bltu x1, x2, .+8 # 0x0C8
    addi x7, x0, 99 # 0x0CC
    bgeu x1, x2, .+8 # 0x0D0
    addi x7, x0, 99 # 0x0D4
    bgeu x2, x1, .+8 # 0x0D8
    addi x7, x0, 99 # 0x0DC
    jal x8, .+8 # 0x0E0
    addi x7, x0, 99 # 0x0E4
    addi x5, x8, 0 # 0x0E8
    addi x0, x0, 7 # 0x0EC
    addi x5, x0, 0 # 0x0F0
    jal x0, . # 0x0F4
