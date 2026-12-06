# T3 Q2 measurement

TICK_DIVISOR = 18, run with
`make verilator TICK_DIVISOR=18` and
`make sim TICK_DIVISOR=18 ELF=../build/sw/mycpu/rv32im_zicsr/<program>.elf`

| | default (1) | 18 |
|------|------|------|
| irqtrap cycles | 35528 | 220233 |
| irqtrap instret | 31550 | 165265 |
| irqtrap `perf:` line | 6 of 8 | 1 of 8 |
| perf cycles | 17028 | 17028 |
| perf instret | 12846 | 12846 |

## Output lines

irqtrap: `checksum`, `ticks: 6`, `wfi: 2 more ticks` and `mie` lines do
not change. The program does the same work, it only waits longer.
The `perf:` line changes because a tick now comes every 1500 x 18 cycles,
so only the first tick comes before the checksum ends.

perf: no line changes. It does not use the timer.

## Cycle count

The program ends after 8 ticks. One tick now comes about every 27000
cycles, not 1500, so the cycle count grows.

The first 6 ticks are waited in `while (ticks < TICKS)`. This loop runs
instructions, so instret also grows.

The last 2 ticks are waited in wfi. No instruction retires there, so the
wait shows in cycles - instret:

| | default (1) | 18 |
|------|------|------|
| divisions, 30 x 34 | 1020 | 1020 |
| first wfi | 1485 | 26977 |
| second wfi | 1465 | 26963 |
| traps, 8 x 1 | 8 | 8 |
| cycles - instret | 3978 | 54968 |

## Co-simulation

`make cosim-programs TICK_DIVISOR=18` passes all 16 programs. The golden
model does not keep time. It takes each interrupt where the record of
the core says, and takes values like `mtime` from the record. The divisor
only changes when an interrupt comes, not what each instruction does.

## Comparison

Predicted about 216000 cycles, measured 220233, 2% more. The prediction
only counted the 8 ticks and missed the printing after the last tick.
