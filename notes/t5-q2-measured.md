# T5 Q2 measurement

qrcode-table-L, rv32im_zicsr, Forward, RAM_WAIT = 4.

i use `make bench-one RAM_WAIT=4 VARIANT=Forward ARCH=rv32im_zicsr BENCH_OUT=../build/t5-q2.csv`

|                        | T5 RAM_WAIT=0 (Q1)          | predicted | measured |
| ---------------------- | --------------------------- | --------- | -------- |
| hpm_cycles             | 1145992                     | 4520512   | 3647547  |
| CPI                    | 1.819                       | 7.17      | 5.789    |
| hpm6 (I-side wait)     | 83410                       | 2937602   | 2064671  |
| hpm7 (D-side wait)     | 130082                      | 650410    | 650410   |
| hpm8 (other)           | 34                          | 34        | 0        |
| hpm1, hpm2, hpm4, hpm5 | 92174, 83410, 43334, 166820 | same      | same     |

hpm7 is same as my prediction. every load and store need wait 5 cycles in MEM.

hpm7 = 130082 * 5 = 650410.

hpm6 is less 872931 than my prediction. because i did not think about the wait cycles can overlap. when pipeline wait for data or divider is working, fetch unit can still fetch instructions. so not all fetch wait cycles will count in hpm6.

hpm8 also become 0 from 34. i think these cycles may already count in other events.

the total cycles is less 872965 than my prediction. the real CPI is 5.789, not 7.17 like i predicted.
