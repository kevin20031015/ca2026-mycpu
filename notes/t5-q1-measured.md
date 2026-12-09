# T5 Q1 measurement

qrcode-table-L, rv32im_zicsr, Stall (mine) and Forward (the other).

I use `make bench-one VARIANT=Stall ARCH=rv32im_zicsr BENCH_OUT=../build/t5-q1-stall.csv` and same command with `VARIANT=Forward`.

| | Stall T4 | Stall predicted | Stall measured | Forward T4 | Forward predicted | Forward measured |
|------|------|------|------|------|------|------|
| hpm_cycles | 1279574 | 1493066 | 1489082 | 932500 | 1145992 | 1145992 |
| CPI | 2.031 | 2.37 | 2.363 | 1.480 | 1.82 | 1.819 |
| hpm6 (I-side wait) | 0 | 83410 | 83410 | 0 | 83410 | 83410 |
| hpm7 (D-side wait) | 0 | 130082 | 130082 | 0 | 130082 | 130082 |
| hpm4 (load-use stall) | 390408 | 390408 | 386424 | 43334 | 43334 | 43334 |
| hpm1, hpm2, hpm5, hpm8 | 92174, 83410, 166820, 34 | same | same | 92174, 83410, 166820, 34 | same | same |

Forward result is same as my prediction. for Stall, hpm6 and hpm7 also same, but hpm4 is less 3984. so total cycles also less 3984 than my prediction.

the 3984 cycles is because of this kind of instructions. one instruction use the result from two instructions before, and middle instruction is load or store.

    andi a7, a7, 1
    lw   s0, 12(sp)
    beqz a7, ...

in Stall, the instruction need wait one cycle in ID for write back. in T4 this cycle is a bubble in MEM, so count in hpm4.

but in T5, load or store also wait for bus in MEM at same cycle. the instruction replace the bubble in EX. hpm7 have higher priority than hpm4, so this cycle only count in hpm7, not count twice.

Forward don't have stall at distance 2, so don't have this overlap. this is why Forward result is same as prediction.
