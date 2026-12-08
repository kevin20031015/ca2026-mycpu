# T4 Q3 measurement

Program `myserial`: my loop `csrr t0, mhpmcounter7; add s0, s0, t0; addi t1, t1, -1; bnez t1, loop`,
1000 iterations between the counter start and stop. Run with
`make sim VARIANT=<variant> ELF=../build/sw/mycpu/rv32im_zicsr/myserial.elf SIM_ARGS="+retire-log=q3.log"`

The numbers are the program's perf: lines (minstret is 4002 on all three).

| | Stall | Forward | EarlyBranch |
|------|------|------|------|
| mcycle | 10006 | 8006 | 9006 |
| cycles per iteration | 10 | 8 | 9 |
| CPI | 2.50 | 2.00 | 2.25 |
| predicted CPI | 2.5 | 2.0 | 2.0 |
| event 4 (load-use stall) | 2000 | 0 | 1000 |
| event 5 (flush bubble) | 1998 | 1998 | 999 |
| event 8 (other) | 2006 | 2006 | 3005 |

Stall and Forward match my prediction. The 2 "other" cycles per iteration are the 2 cycles that add waits in ID while csrr is in EX and MEM.

EarlyBranch is 1 cycle per iteration more than I predicted, and the extra cycle is one more "other". The branch is decided in ID, so the next csrr reaches ID one cycle earlier, when bnez is still in MEM and has not committed. csrr has to wait until EX and MEM are empty, so it waits 1 cycle in ID. On Forward bnez is already in WB at that time, so there is no wait.

The younger add that reads t0 waits for the csrr to commit. It would wait even if it did not read t0, because the rule is about serialization, not about the data. So these cycles are counted as event 8 (other), not as a load-use stall: event 4 is 0 on Forward.
