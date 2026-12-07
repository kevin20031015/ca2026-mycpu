# T4 Q1 measurement

Dhrystone, Forward, I_WAIT = 1, D_WAIT = 3. Run with
`make bench-one I_WAIT=1 D_WAIT=3 VARIANT=Forward BENCH_OUT=../build/q1.csv`

| | base (README) | predicted | measured |
|------|------|------|------|
| cycles | 341539 | about 675000 | 674551 |
| CPI | 1.405 | about 2.8 | 2.776 |
| hpm6 (I-side wait) | 0 | about 43500 | 43509 |
| hpm7 (D-side wait) | 0 | about 290000 | 289509 |
| hpm2, hpm4, hpm5 | 43509, 11500, 87018 | same | 43509, 11500, 87018 |

The result roughly matches my prediction. hpm7 is 3 x 96503 data accesses and
hpm6 is 1 x 43509 redirects, and the other events do not change.
