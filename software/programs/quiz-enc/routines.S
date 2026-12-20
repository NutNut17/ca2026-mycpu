// SPDX-License-Identifier: MIT
// quiz-enc: write the instruction builders of Problem A of the quiz here, in RV32I
// assembly. The contracts are in quiz-enc.h; the checks in main.c say what each
// routine must return, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); the arguments are in a0, a1, ... and the word comes back in a0; s0 to
// s11 and sp must come back as they were; a routine may call another one of this file.
// Every routine below returns zero, so every check fails until you replace it.

 .text

    .globl quiz_mk_i
    .type quiz_mk_i, @function
quiz_mk_i:                      # a0 = opcode, a1 = funct3, a2 = rd, a3 = rs1, a4 = imm (12 bits)
    andi    a0, a0, 0x7f        # opcode [6:0]
    andi    a2, a2, 0x1f        # rd     [11:7]
    slli    a2, a2, 7
    or      a0, a0, a2
    andi    a1, a1, 0x7         # funct3 [14:12]
    slli    a1, a1, 12
    or      a0, a0, a1
    andi    a3, a3, 0x1f        # rs1    [19:15]
    slli    a3, a3, 15
    or      a0, a0, a3
    slli    a4, a4, 20          # imm[11:0] -> [31:20] (drops upper 20 bits automatically)
    or      a0, a0, a4
    ret
    .size quiz_mk_i, .-quiz_mk_i

    .globl quiz_mk_s
    .type quiz_mk_s, @function
quiz_mk_s:                      # a0 = funct3, a1 = rs1, a2 = rs2, a3 = imm (-2048 to 2047)
    li      t0, 0x23            # S-type opcode = 0b0100011 (0x23)
    andi    a0, a0, 0x7         # funct3 [14:12]
    slli    a0, a0, 12
    or      t0, t0, a0
    andi    a1, a1, 0x1f        # rs1    [19:15]
    slli    a1, a1, 15
    or      t0, t0, a1
    andi    a2, a2, 0x1f        # rs2    [24:20]
    slli    a2, a2, 20
    or      t0, t0, a2
    andi    t1, a3, 0x1f        # imm[4:0]  -> [11:7]
    slli    t1, t1, 7
    or      t0, t0, t1
    srli    t1, a3, 5           # drops imm[4:0], moves [11:5] -> [6:0]
    slli    t1, t1, 25          # moves [6:0] -> [31:25], drops upper bits
    or      a0, t0, t1
    ret
    .size quiz_mk_s, .-quiz_mk_s

    .globl quiz_mk_b
    .type quiz_mk_b, @function
quiz_mk_b:                      # a0 = funct3, a1 = rs1, a2 = rs2, a3 = off (even, -4096 to 4094)
    li      t0, 0x63            # B-type opcode = 0b1100011 (0x63)
    andi    a0, a0, 0x7         # funct3 [14:12]
    slli    a0, a0, 12
    or      t0, t0, a0
    andi    a1, a1, 0x1f        # rs1    [19:15]
    slli    a1, a1, 15
    or      t0, t0, a1
    andi    a2, a2, 0x1f        # rs2    [24:20]
    slli    a2, a2, 20
    or      t0, t0, a2
    srli    t1, a3, 12          # off[12]   -> [31]
    andi    t1, t1, 0x1
    slli    t1, t1, 31
    or      t0, t0, t1
    srli    t1, a3, 5           # off[10:5] -> [30:25]
    andi    t1, t1, 0x3f
    slli    t1, t1, 25
    or      t0, t0, t1
    srli    t1, a3, 1           # off[4:1]  -> [11:8]
    andi    t1, t1, 0xf
    slli    t1, t1, 8
    or      t0, t0, t1
    srli    t1, a3, 11          # off[11]   -> [7]
    andi    t1, t1, 0x1
    slli    t1, t1, 7
    or      a0, t0, t1
    ret
    .size quiz_mk_b, .-quiz_mk_b

    .globl quiz_mk_j
    .type quiz_mk_j, @function
quiz_mk_j:                      # a0 = rd, a1 = off (even, -1048576 to 1048574)
    li      t0, 0x6f            # J-type opcode = 0b1101111 (0x6f)
    andi    a0, a0, 0x1f        # rd [11:7]
    slli    a0, a0, 7
    or      t0, t0, a0
    srli    t1, a1, 20          # off[20]    -> [31]
    andi    t1, t1, 0x1
    slli    t1, t1, 31
    or      t0, t0, t1
    srli    t1, a1, 1           # off[10:1]  -> [30:21]
    andi    t1, t1, 0x3ff
    slli    t1, t1, 21
    or      t0, t0, t1
    srli    t1, a1, 11          # off[11]    -> [20]
    andi    t1, t1, 0x1
    slli    t1, t1, 20
    or      t0, t0, t1
    srli    t1, a1, 12          # off[19:12] -> [19:12]
    andi    t1, t1, 0xff
    slli    t1, t1, 12
    or      a0, t0, t1
    ret
    .size quiz_mk_j, .-quiz_mk_j

    .globl quiz_mk_u
    .type quiz_mk_u, @function
quiz_mk_u:                      # a0 = opcode (lui 0x37, auipc 0x17), a1 = rd, a2 = imm20
    andi    a0, a0, 0x7f        # opcode [6:0]
    andi    a1, a1, 0x1f        # rd     [11:7]
    slli    a1, a1, 7
    or      a0, a0, a1
    slli    a2, a2, 12          # imm20  [31:12]
    or      a0, a0, a2
    ret
    .size quiz_mk_u, .-quiz_mk_u