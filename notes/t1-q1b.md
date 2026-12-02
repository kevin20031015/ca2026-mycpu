# T1 Q1 second divider prediction

UART_DIVIDER = 10

## Prediction

About 55000 cycles, and instret the same.

## Derivation

A character now takes 100 cycles instead of 200. Bursts of output
still fill the buffer, so the core still waits, but less than at 20
(64254 cycles). The waiting loop is instructions, so cycles equals
instret.
