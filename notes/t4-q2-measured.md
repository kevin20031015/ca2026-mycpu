# T4 Q2 measurement

Program `myhazard`: my sequence `lw a1, 8(t2); nop; sw t1, 4(a1)` in a loop
of 10. Run with
`make sim VARIANT=<variant> ELF=../build/sw/mycpu/rv32im_zicsr/myhazard.elf SIM_ARGS="+retire-log=q2.log"`

The `idle` line before each `sw` record (pc 0x80000078) gives the stall, and
the `idle` line before the next record gives the flush.

| | Stall | Forward | EarlyBranch |
|------|------|------|------|
| predicted stall | 1 | 0 | 0 |
| measured stall (10 loops) | 1 each | 0 each | 0 each |
| predicted flush | 0 | 0 | 0 |
| measured flush | 0 | 0 | 0 |
| cycles / instret | 982 / 495 | 809 / 495 | 727 / 495 |

The result matches my prediction on all three variants.
