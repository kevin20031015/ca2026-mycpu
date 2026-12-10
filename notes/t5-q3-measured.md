# T5 Q3 measurement

DEVICE = VGA palette entry 0 (0x20000040), VARIANT = Forward, RAM_WAIT = 0.

i use `make sim VARIANT=Forward ARCH=rv32im_zicsr ELF=../build/sw/mycpu/rv32im_zicsr/mystore.elf`

each loop run 1000 times.

|                          | RAM  | VGA  |
| ------------------------ | ---- | ---- |
| mcycle                   | 7042 | 8046 |
| minstret                 | 3022 | 3026 |
| event 5 (flush bubble)   | 2002 | 2002 |
| event 6 (I-side wait)    | 1001 | 1001 |
| event 7 (D-side wait)    | 1013 | 2013 |
| event 8 (other)          | 4    | 4    |
| cycles per store         | 7    | 8    |
| predicted                | 7    | 8    |

both results are close to my prediction. RAM takes about 7 cycles per store and VGA takes about 8 cycles. the extra cycles come from the instructions before and after the loop.

each loop has 3 instructions, 2 flush bubbles and 1 I-side wait. RAM needs 1 more cycle for the store, and VGA needs 2.

## why VGA is slower

the crossbar does not add extra cycles. AW and W handshake on the D master and on the VGA port in the same cycle.

RAM returns B one cycle after AW and W. VGA goes through MemPortSlave, so it needs one more cycle to send the request to VGA and then return B.

this is why VGA takes one more cycle per store.

## VALID and READY in one VGA store

| cycle | AWVALID | AWREADY | WVALID | WREADY | BVALID | BREADY |
|---|---|---|---|---|---|---|
| 1 | 1 | 1 | 1 | 1 | 0 | 1 |
| 2 | 0 | 0 | 0 | 0 | 0 | 1 |
| 3 | 0 | 0 | 0 | 0 | 1 | 1 |

cycle 1: AW and W handshake.

cycle 2: VGA gets the request.

cycle 3: B handshake and the store finishes.

on the VGA slave side, AWREADY and WREADY are low only in cycle 2.

for RAM, B handshake happens in cycle 2, so it is one cycle faster.
