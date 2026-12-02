# T1 Q3 measurement

| LOOPS | perf: cycles | perf: instret | perf: cycles/loop |
|---|---|---|---|
| 800 | 391283 | 391282 | 489 |
| 1500 | 733583 | 733582 | 489 |

489 cycles per loop and 83 outside it. cycles and instret differ by
1 because the program reads INSTRET 40 records after CYCLE at the
start but 39 at the end.
