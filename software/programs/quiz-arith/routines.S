// SPDX-License-Identifier: MIT
// quiz-arith: RV32I implementations of Problem C of the quiz.

    .text

    .globl quiz_mulu
    .type quiz_mulu, @function
quiz_mulu:                      # a0 = a * b modulo 2^32, a = a0, b = a1
    mv      t0, a0
    li      a0, 0
    beqz    a1, 3f
1:
    andi    t1, a1, 1
    beqz    t1, 2f
    add     a0, a0, t0
2:
    slli    t0, t0, 1
    srli    a1, a1, 1
    bnez    a1, 1b
3:
    ret
    .size quiz_mulu, .-quiz_mulu

    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:                    # a0 = a * b in Q15, rounded, a tie away from zero
    mv      t0, a0
    mv      t1, a1
    xor     t3, a0, a1
    srli    t3, t3, 31          # sign of the product
    bge     t0, zero, 1f
    neg     t0, t0
1:
    bge     t1, zero, 2f
    neg     t1, t1
2:
    li      a0, 0
    beqz    t1, 4f
3:
    andi    t2, t1, 1
    beqz    t2, 31f
    add     a0, a0, t0
31:
    slli    t0, t0, 1
    srli    t1, t1, 1
    bnez    t1, 3b
4:
    li      t2, 0x4000
    add     a0, a0, t2
    srli    a0, a0, 15
    beqz    t3, 5f
    neg     a0, a0
5:
    ret
    .size quiz_qmul15, .-quiz_qmul15

    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:                   # a0 = n / d, a1 = n % d (unsigned, d != 0)
    addi    sp, sp, -16
    sw      ra, 12(sp)
    mv      t2, a0              # n
    mv      t3, a1              # d
    bltu    t2, t3, 3f
    jal     ra, quiz_clz5
    mv      t4, a0              # clz(n)
    mv      a0, t3
    jal     ra, quiz_clz5
    sub     t4, a0, t4          # k = clz(d) - clz(n)
    li      t5, 1
    sll     t5, t5, t4          # bit = 1 << k
    sll     t6, t3, t4          # dshift = d << k
    li      a4, 0               # quotient
    mv      a5, t2              # remainder = n
1:
    bltu    a5, t6, 2f
    sub     a5, a5, t6
    or      a4, a4, t5
2:
    srli    t6, t6, 1
    srli    t5, t5, 1
    bnez    t5, 1b
    mv      a0, a4
    mv      a1, a5
    j       4f
3:
    li      a0, 0
    mv      a1, t2
4:
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size quiz_udivmod, .-quiz_udivmod

    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:                     # a0 = floor(sqrt(x)), a1 = x - a0 * a0
    li      a1, 0               # root
    li      a2, 0x40000000      # bit
    .rept   16
    add     t0, a1, a2
    srli    a1, a1, 1
    bltu    a0, t0, 2f
    sub     a0, a0, t0
    add     a1, a1, a2
2:
    srli    a2, a2, 2
    .endr
    mv      t0, a0
    mv      a0, a1
    mv      a1, t0
    ret
    .size quiz_isqrt, .-quiz_isqrt

    .globl quiz_smin
    .type quiz_smin, @function
quiz_smin:                      # a0 = the smaller of a0 and a1 (signed)
    blt     a0, a1, 1f
    mv      a0, a1
1:
    ret
    .size quiz_smin, .-quiz_smin

    .globl quiz_clz5
    .type quiz_clz5, @function
quiz_clz5:                      # a0 = the leading zeros of a0 (a0 != 0)
    li      a1, 0
    srli    t0, a0, 16
    bnez    t0, 1f
    slli    a0, a0, 16
    li      a1, 16
1:
    srli    t0, a0, 24
    bnez    t0, 2f
    slli    a0, a0, 8
    addi    a1, a1, 8
2:
    srli    t0, a0, 28
    bnez    t0, 3f
    slli    a0, a0, 4
    addi    a1, a1, 4
3:
    srli    t0, a0, 30
    bnez    t0, 4f
    slli    a0, a0, 2
    addi    a1, a1, 2
4:
    srli    t0, a0, 31
    bnez    t0, 5f
    addi    a1, a1, 1
5:
    mv      a0, a1
    ret
    .size quiz_clz5, .-quiz_clz5
