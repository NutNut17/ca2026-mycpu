// SPDX-License-Identifier: MIT
// quiz-sine: RV32I implementations of Problem D of the quiz.

    .text

    .globl quiz_f32_to_bf16
    .type quiz_f32_to_bf16, @function
quiz_f32_to_bf16:               # a0 = BF16 pattern of binary32 pattern a0 (no NaN)
    srli    t0, a0, 16
    andi    t1, t0, 1
    add     a0, a0, t1
    li      t2, 0x7fff
    add     a0, a0, t2
    srli    a0, a0, 16
    ret
    .size quiz_f32_to_bf16, .-quiz_f32_to_bf16

    .globl quiz_fold
    .type quiz_fold, @function
quiz_fold:                      # a0 = r (0 to Q), a1 = 1 when the sine of angle a0 is negative
    srli    a1, a0, 11
    andi    a1, a1, 1
    andi    a0, a0, 0x7ff
    li      t0, 1024
    ble     a0, t0, 1f
    li      t1, 2048
    sub     a0, t1, a0
1:
    ret
    .size quiz_fold, .-quiz_fold

    .globl quiz_mulq15
    .type quiz_mulq15, @function
quiz_mulq15:                    # a0 = (a0 * a1) >> 15, unsigned, product below 2^32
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
    srli    a0, a0, 15
    ret
    .size quiz_mulq15, .-quiz_mulq15

    .globl quiz_sinq
    .type quiz_sinq, @function
quiz_sinq:                      # a0 = P(x / Q) in Q15, x = a0 from 0 to Q
    addi    sp, sp, -16
    sw      ra, 12(sp)
    slli    a2, a0, 5           # u = x * 32768 / 1024
    mv      a0, a2
    mv      a1, a2
    jal     ra, quiz_mulq15     # u2 = (u * u) >> 15
    mv      a3, a0
    li      a0, 2269            # C
    mv      a1, a3
    jal     ra, quiz_mulq15
    li      t0, 20922           # B
    sub     a4, t0, a0          # t = B - ((C * u2) >> 15)
    mv      a0, a4
    mv      a1, a3
    jal     ra, quiz_mulq15     # (u2 * t) >> 15, u2 as multiplier
    li      t0, 51421           # A
    sub     a4, t0, a0          # t = A - ((u2 * t) >> 15)
    mv      a0, a4
    mv      a1, a2
    jal     ra, quiz_mulq15     # p = (u * t) >> 15, u as multiplier
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size quiz_sinq, .-quiz_sinq
