// SPDX-License-Identifier: MIT
// quiz-nn: write the routines of Problem E of the quiz here, in RV32I assembly.
// The contracts are in quiz-nn.h; the checks in main.c say what each routine
// must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// quiz_states (the array of states) is defined by main.c: use
// lui/addi with %hi(quiz_states) and %lo(quiz_states). The tables of the network
// come in through the pointer in a1 of quiz_net.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:                      # a0 = p * 1197 + o, p = a0, o = a1
    addi    sp, sp, -16
    sw      ra, 0(sp)
    sw      s0, 4(sp)
    addi    s0, a1, 0           # o waits in s0 while mulk runs
    jal     ra, mulk
    add     a0, a0, s0
    lw      s0, 4(sp)
    lw      ra, 0(sp)
    addi    sp, sp, 16
    jalr    x0, ra, 0

# unsigned mulk(unsigned x in a0): x * 1197 = x * 33 * ... by shifts and additions
mulk:
    slli    t0, a0, 5
    add     t0, t0, a0          # t0 = 33x
    slli    t1, t0, 2
    add     t0, t1, a0          # t0 = 133x
    slli    t1, t0, 3
    add     a0, t0, t1          # a0 = 1197x
    jalr    x0, ra, 0
    .size quiz_rank, .-quiz_rank

    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:                      # a0 = quiz_states + 130 * i, i = a0
    lui     t4, %hi(quiz_states)
    addi    t4, t4, %lo(quiz_states)
    slli    t3, a0, 7
    slli    t5, a0, 2
    add     t3, t3, t5
    slli    a0, a0, 1
    sub     a0, t3, a0          # 130 * i
    add     a0, a0, t4
    jalr    x0, ra, 0
    .size quiz_slot, .-quiz_slot

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # element dst = element src, dst = a0, src = a1 (even)
    addi    sp, sp, -16
    sw      ra, 0(sp)
    sw      s3, 4(sp)
    sw      s4, 8(sp)
    addi    s3, a1, 0           # s3: src, kept across the first call of slot
    jal     ra, quiz_slot
    addi    s4, a0, 0           # s4: dst address, kept across the second call
    addi    a0, s3, 0
    jal     ra, quiz_slot
    addi    t0, a0, 0           # t0: the address of src
    addi    t1, s4, 0           # t1: the address of dst
    addi    t5, t0, 128         # t5: the end of the whole words of src
cp_lp:
    lw      t2, 0(t0)
    sw      t2, 0(t1)
    addi    t0, t0, 4
    addi    t1, t1, 4
    bne     t0, t5, cp_lp
    lhu     t6, 0(t0)
    sh      t6, 0(t1)
    lw      ra, 0(sp)
    lw      s3, 4(sp)
    lw      s4, 8(sp)
    addi    sp, sp, 16
    jalr    x0, ra, 0
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:                     # a0 = a * b, a = a0, b = a1 from -4096 to 4096
    srai    t1, a1, 31          # t1 = -1 if b is negative, else 0
    xor     a0, a0, t1
    sub     a0, a0, t1          # a = -a when b is negative
    xor     a1, a1, t1
    sub     a1, a1, t1          # b = -b when b is negative, so b >= 0
    addi    t0, x0, 0           # t0 = the sum
    addi    t3, x0, 13          # one step for every bit b can have
mm_lp:
    andi    t2, a1, 1
    sub     t2, x0, t2          # all ones if this bit of b is 1, else 0
    and     t2, t2, a0
    add     t0, t0, t2
    slli    a0, a0, 1
    srli    a1, a1, 1
    addi    t3, t3, -1
    bne     t3, x0, mm_lp
    addi    a0, t0, 0
    jalr    x0, ra, 0
    .size quiz_mul16, .-quiz_mul16

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # a0 = the sine of u in Q4.12, u = a0, tables at a1
    addi    sp, sp, -32
    sw      ra, 28(sp)
    sw      s0, 24(sp)
    sw      s1, 20(sp)
    sw      s2, 16(sp)
    sw      s3, 12(sp)
    sw      s4, 8(sp)
    sw      s5, 4(sp)
    sw      s6, 0(sp)
    addi    s0, a0, 0           # s0 = u in Q4.12
    addi    s2, a1, 0           # s2 -> W[0]; B[j]: 16(s2); V[j]: 32(s2)
    lh      s1, 48(s2)          # the output bias
    slli    s1, s1, 12          # s1 = the running sum, in Q8.24
    addi    s3, s2, 16          # s3 = the end of W
    addi    s5, s2, 50          # s5 -> the table
    lui     s4, 8
    addi    s4, s4, -1          # s4 = 32767
n_lp:
    lh      a0, 0(s2)           # W[j]
    addi    a1, s0, 0
    jal     ra, quiz_mul16
    srai    a0, a0, 12          # (W[j] * u) >> 12, toward minus infinity
    lh      t0, 16(s2)          # B[j]
    add     a0, a0, t0          # a0 = z, the pre-activation
    lui     t0, 4
    add     t1, a0, t0          # t1 = z + 16384
    slt     t2, t1, x0
    addi    t2, t2, -1
    and     t1, t1, t2          # t1 = max(t1, 0)
    sub     t2, t1, s4
    srai    t3, t2, 31
    and     t2, t2, t3
    add     t1, t2, s4          # t1 = min(t1, 32767)
    srli    t2, t1, 10          # t2 = i, the cell of the table
    slli    t2, t2, 1
    add     t2, t2, s5          # t2 -> TAB[i]
    lh      s6, 0(t2)           # s6 = TAB[i]
    lh      t3, 2(t2)
    sub     a0, t3, s6          # a0 = TAB[i+1] - TAB[i]
    andi    a1, t1, 1023        # a1 = f, the position inside the cell
    jal     ra, quiz_mul16
    srai    a0, a0, 10
    add     a1, s6, a0          # a1 = the activation of unit j
    lh      a0, 32(s2)          # V[j]
    jal     ra, quiz_mul16
    add     s1, s1, a0          # sum += V[j] * activation
    addi    s2, s2, 2
    bne     s2, s3, n_lp
    srai    a0, s1, 12
    lw      ra, 28(sp)
    lw      s0, 24(sp)
    lw      s1, 20(sp)
    lw      s2, 16(sp)
    lw      s3, 12(sp)
    lw      s4, 8(sp)
    lw      s5, 4(sp)
    lw      s6, 0(sp)
    addi    sp, sp, 32
    jalr    x0, ra, 0
    .size quiz_net, .-quiz_net

    .globl quiz_dfs
    .type quiz_dfs, @function
    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:                       # a0 = sum over m = n..0 of (x ^ m), n = a0, x = a1
    addi    t1, a0, 0           # t1 = m, counts down from n
    addi    a0, a1, 0           # a0 = the sum, starts with x ^ 0 = x
    beq     t1, x0, d_ret       # n == 0 -> return x without a frame
d_rec:
    addi    sp, sp, -16         # minimal 16-byte frame for this level
    xor     t0, a1, t1          # t0 = x ^ m
    sw      ra, 0(sp)           # save ra at bottom of frame (16 * n stack depth)
    addi    t1, t1, -1          # m--
    add     a0, a0, t0          # sum += x ^ m
    beq     t1, x0, d_pop       # no remaining levels -> skip jal and lw ra
    jal     ra, d_rec           # recurse to next level
    lw      ra, 0(sp)           # restore ra
d_pop:
    addi    sp, sp, 16          # release frame (also separates lw ra and jalr)
d_ret:
    jalr    x0, ra, 0           # return
    .size quiz_dfs, .-quiz_dfs
