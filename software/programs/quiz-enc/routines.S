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
    slli    t0, a4, 20          # imm[11:0] -> 31..20
    slli    t1, a3, 15
    or      t0, t0, t1
    slli    t1, a1, 12
    or      t0, t0, t1
    slli    t1, a2, 7
    or      t0, t0, t1
    or      t0, t0, a0
    addi    a0, t0, 0
    ret
    .size quiz_mk_i, .-quiz_mk_i

    .globl quiz_mk_s
    .type quiz_mk_s, @function
quiz_mk_s:                      # a0 = funct3, a1 = rs1, a2 = rs2, a3 = imm (-2048 to 2047)
    srai    t0, a3, 5
    slli    t0, t0, 25          # imm[11:5] -> 31..25
    andi    t1, a3, 31
    slli    t1, t1, 7           # imm[4:0] -> 11..7
    or      t0, t0, t1
    slli    t1, a2, 20
    or      t0, t0, t1
    slli    t1, a1, 15
    or      t0, t0, t1
    slli    t1, a0, 12
    or      t0, t0, t1
    ori     t0, t0, 35          # 0x23
    addi    a0, t0, 0
    ret
    .size quiz_mk_s, .-quiz_mk_s

    .globl quiz_mk_b
    .type quiz_mk_b, @function
quiz_mk_b:                      # a0 = funct3, a1 = rs1, a2 = rs2, a3 = off (even, -4096 to 4094)
    slli    a0, a0, 12          # funct3 -> bits 14..12 (a0 becomes the accumulator)
    slli    t1, a1, 15          # rs1 -> bits 19..15
    or      a0, a0, t1
    slli    t1, a2, 20          # rs2 -> bits 24..20
    or      a0, a0, t1
    ori     a0, a0, 99          # opcode 0x63 (branch group)
    andi    t1, a3, 30          # off bits 4..1 (off is even, bit 0 is 0)
    slli    t1, t1, 7           # imm[4:1] -> bits 11..8
    or      a0, a0, t1
    srai    t1, a3, 4           # imm[12:4] at bits 8..0 (one shift feeds three fields)
    andi    t2, t1, 128         # imm[11] already sits at bit 7, no shift needed
    or      a0, a0, t2
    andi    t2, t1, 126         # imm[10:5] at bits 6..1
    slli    t2, t2, 24          # -> bits 30..25
    or      a0, a0, t2
    andi    t2, t1, 256         # imm[12] at bit 8
    slli    t2, t2, 23          # -> bit 31
    or      a0, a0, t2
    ret
    .size quiz_mk_b, .-quiz_mk_b

    .globl quiz_mk_j
    .type quiz_mk_j, @function
quiz_mk_j:                      # a0 = rd, a1 = off (even, -1048576 to 1048574)
    slli    a0, a0, 7           # rd -> bits 11..7 (a0 becomes the accumulator)
    ori     a0, a0, 111         # opcode 0x6F (JAL)
    srli    t1, a1, 11          # imm[31:11] at bits 20..0 (one shift feeds three fields)
    andi    t2, t1, 1           # imm[11] at bit 0
    slli    t2, t2, 20          # -> bit 20
    or      a0, a0, t2
    andi    t2, t1, 510         # imm[19:12] at bits 8..1
    slli    t2, t2, 11          # -> bits 19..12
    or      a0, a0, t2
    andi    t2, t1, 512         # imm[20] at bit 9
    slli    t2, t2, 22          # -> bit 31
    or      a0, a0, t2
    andi    t1, a1, 2046        # imm[10:1] at bits 10..1
    slli    t1, t1, 20          # -> bits 30..21
    or      a0, a0, t1
    ret
    .size quiz_mk_j, .-quiz_mk_j

    .globl quiz_mk_u
    .type quiz_mk_u, @function
quiz_mk_u:                      # a0 = opcode (lui 0x37, auipc 0x17), a1 = rd, a2 = imm20
    slli    t0, a2, 12
    slli    t1, a1, 7
    or      t0, t0, t1
    or      t0, t0, a0
    addi    a0, t0, 0
    ret
    .size quiz_mk_u, .-quiz_mk_u
