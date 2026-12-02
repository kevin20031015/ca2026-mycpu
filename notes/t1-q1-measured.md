# T1 Q1 measurement

| UART_DIVIDER | predicted | cycles | instret |
|---|---|---|---|
| 20 | about 44600 | 64254 | 64254 |
| 10 | about 55000 | 45207 | 45207 |

The core waits at both dividers, and cycles equals instret, as
predicted. The totals are off because the output is bursty: at 20 the
UART is slower than the program and almost every character waits; at
10 it is faster and only the densest bursts wait.
