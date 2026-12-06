# T3 Q3 measurement

Program `myperf`: a copy of `perf` with my own `work()`, 10 divisions
1000 / i for i = 1 to 10. Run with
`make sim ELF=../build/sw/mycpu/rv32im_zicsr/myperf.elf`

| counter | value |
|------|------|
| mcycle | 388 |
| minstret | 48 |
| event 1 (divider busy) | 340 |
| event 2 (taken branch or jump) | 9 |
| event 3 to 8 | 0 |

Partition: mcycle - minstret = 388 - 48 = 340 = event 1 + 0, so it holds.
Event 1 is 10 divisions x 34.

Event 2: predicted 9, measured 9.

## The final csrw one instruction later

The read of `mcycle` moved before the freeze:

| | order | mcycle | minstret | event 1 | event 2 |
|------|------|------|------|------|------|
| before | `csrw mcountinhibit`, `csrr mcycle` | 388 | 48 | 340 | 9 |
| after | `csrr mcycle`, `csrw mcountinhibit` | 387 | 49 | 340 | 9 |

- minstret: the `csrr` retires before the freeze, so it is counted, +1.
- mcycle: the `csrr` reads it before the `csrw` cycle is counted, so the
  value is 1 less.
- event 1 and 2: the `csrr` is not a division or a branch, no change.
- events 3 to 8: the `csrr` takes one cycle with no stall, still 0.

The partition now fails: 387 - 49 = 338, not 340.
