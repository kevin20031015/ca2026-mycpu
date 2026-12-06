# T3 Q1 measurement

PERIOD = 2000, program `irqdiv`, run with
`make sim ELF=../build/sw/mycpu/rv32im_zicsr/irqdiv.elf SIM_ARGS="+retire-log=q1.log"`

cycles=144610 instret=37550, perf: 6 of 8 ticks landed in the checksum

| tick | mtime reaches mtimecmp (cycle) | interrupt before | division cycles lost |
|------|------|------|------|
| 1 | 2054 | divu (80000244) | 33 |
| 2 | 4093 | srli (80000248) | 0 |
| 3 | 6132 | divu (80000244) | 25 |
| 4 | 8171 | srli (80000248) | 0 |
| 5 | 10210 | divu (80000244) | 25 |
| 6 | 12249 | srli (80000248) | 0 |
| 7 | 139060 | after the first wfi | - |
| 8 | 141098 | after the second wfi | - |

| cycles - instret | count | cycles |
|------|------|------|
| divisions | 3030 x 34 | 103020 |
| interrupted divisions | 33 + 25 + 25 | 83 |
| wfi waits | 1984 + 1965 | 3949 |
| traps | 8 x 1 | 8 |
| total | | 107060 = 144610 - 37550 |

Predicted 4 or 5 interrupts on a division, measured 3. The other 3 came
in the cycle after the divu retired. After mret each interrupted divu
started again and took 34 more cycles, as predicted.
