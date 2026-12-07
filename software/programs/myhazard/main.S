// SPDX-License-Identifier: MIT
// T4 Q2: my hazard sequence, load-nop-store (address), in a loop.
// t1 = 7, t2 = the address of cell, and cell+8 holds the address of cell,
// so lw a1, 8(t2) loads the address of cell and sw t1, 4(a1) stores 7 to
// cell+4. Four nops come before the producer and after the consumer, as in
// hazards, so the loop branch does not touch the sequence. main checks the
// stored value, prints a line and returns 0.

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    li      t1, 7
    la      t2, cell
    sw      t2, 8(t2)
    li      t4, 10
loop:
    nop
    nop
    nop
    nop
    lw      a1, 8(t2)
    nop
c:  sw      t1, 4(a1)
    nop
    nop
    nop
    nop
    addi    t4, t4, -1
    bnez    t4, loop

    lw      t5, 4(t2)
    li      a0, 1
    bne     t5, t1, done
    la      a0, message
    call    puts
    li      a0, 0
done:
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size main, . - main

    .data
    .balign 16
cell:
    .word 0, 0, 0, 0

    .section .rodata
message:
    .string "myhazard: load-nop-store (address) x10"
