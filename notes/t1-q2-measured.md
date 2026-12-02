# T1 Q2 measurement

RAM_BYTES = 2097152: exit code 69,
`halted: cause=5 (bad-address) pc=0x80000194 cycles=820 instret=819`.

As predicted: the last record is `sw s1,20(sp)` to 0x803FFFF4, the
first store to the stack, because `link.ld` still puts the stack top
at 0x80400000. With `LENGTH = 2M` in `link.ld` the program runs
(sorted=1, 31237 cycles).
