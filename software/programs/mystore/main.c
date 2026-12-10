// SPDX-License-Identifier: MIT
// T5 Q3: two loops of my own that store a word in every iteration, one to a
// device register (entry 0 of the VGA palette, through the MemPortSlave) and
// one to a word of the RAM. Each loop runs ITERS iterations of
//     loop: sw   value, 0(address)
//           addi n, n, -1
//           bnez n, loop
// between the counters (a copy of myserial's set-up), so its cycles per
// iteration and the hpm events show what one store costs on each slave.
//
// The counts depend on the core and are printed on perf: lines; what the other
// lines say holds on every core with the VGA (T5).

#include <mmio.h>
#include <stdint.h>
#include <stdio.h>

// Every program is built for every ARCH (also without Zicsr, where this one is
// never run): its CSR instructions are assembled with Zicsr enabled locally.
#define ZICSR_ON ".option push\n.option arch, +zicsr\n"
#define ZICSR_OFF "\n.option pop"

#define CSRR(csr)                                                         \
    ({                                                                    \
        uint32_t v_;                                                      \
        __asm__ volatile(ZICSR_ON "csrr %0, " #csr ZICSR_OFF : "=r"(v_)); \
        v_;                                                               \
    })
#define CSRW(csr, v) \
    __asm__ volatile(ZICSR_ON "csrw " #csr ", %0" ZICSR_OFF : : "r"(v))

#define INHIBIT_ALL 0x7fdu  // CY, IR, HPM3..HPM10
#define ITERS 1000u

static const char *const names[8] = {
    "divider busy", "taken branch or jump", "trap taken",  "load-use stall",
    "flush bubble", "I-side wait",          "D-side wait", "other",
};

static volatile uint32_t ram_word;

// My measured work: ITERS stores of value to *p.
static void store_loop(volatile uint32_t *p, uint32_t value, uint32_t n)
{
    __asm__ volatile(
        "1: sw   %2, 0(%1)\n"
        "   addi %0, %0, -1\n"
        "   bnez %0, 1b"
        : "+r"(n)
        : "r"(p), "r"(value)
        : "memory");
}

static void start(void)
{
    CSRW(mcountinhibit, INHIBIT_ALL);
    CSRW(mhpmevent3, HPM_EVENT_DIVIDER_BUSY);
    CSRW(mhpmevent4, HPM_EVENT_TAKEN_BRANCH);
    CSRW(mhpmevent5, HPM_EVENT_TRAP_TAKEN);
    CSRW(mhpmevent6, HPM_EVENT_LOAD_USE_STALL);
    CSRW(mhpmevent7, HPM_EVENT_FLUSH_BUBBLE);
    CSRW(mhpmevent8, HPM_EVENT_INSTRUCTION_WAIT);
    CSRW(mhpmevent9, HPM_EVENT_DATA_WAIT);
    CSRW(mhpmevent10, HPM_EVENT_OTHER);
    CSRW(mcycle, 0);
    CSRW(minstret, 0);
    CSRW(mhpmcounter3, 0);
    CSRW(mhpmcounter4, 0);
    CSRW(mhpmcounter5, 0);
    CSRW(mhpmcounter6, 0);
    CSRW(mhpmcounter7, 0);
    CSRW(mhpmcounter8, 0);
    CSRW(mhpmcounter9, 0);
    CSRW(mhpmcounter10, 0);
    CSRW(mcountinhibit, 0);
}

// Freezes the counters and prints them; returns whether the partition holds.
static int stop(const char *what)
{
    uint32_t c[10];

    CSRW(mcountinhibit, INHIBIT_ALL);
    c[0] = CSRR(mcycle);
    c[1] = CSRR(minstret);
    c[2] = CSRR(mhpmcounter3);
    c[3] = CSRR(mhpmcounter4);
    c[4] = CSRR(mhpmcounter5);
    c[5] = CSRR(mhpmcounter6);
    c[6] = CSRR(mhpmcounter7);
    c[7] = CSRR(mhpmcounter8);
    c[8] = CSRR(mhpmcounter9);
    c[9] = CSRR(mhpmcounter10);

    printf("perf: %s mcycle %u\n", what, (unsigned) c[0]);
    printf("perf: %s minstret %u\n", what, (unsigned) c[1]);
    for (int e = 1; e <= 8; e++)
        printf("perf: %s event %d (%s) %u\n", what, e, names[e - 1],
               (unsigned) c[e + 1]);

    uint32_t partition = c[2] + c[5] + c[6] + c[7] + c[8] + c[9];
    int exact = c[0] - c[1] == partition;
    printf("%s: mcycle - minstret %s the sum of events 1, 4, 5, 6, 7, 8\n",
           what, exact ? "equals" : "differs from");
    printf("%s: traps in the loop: %u\n", what, (unsigned) c[4]);
    return exact;
}

int main(void)
{
    volatile uint32_t *palette = (volatile uint32_t *) (VGA_BASE + VGA_PALETTE);

    start();
    store_loop(palette, 0x123456u, ITERS);
    int ok = stop("vga");

    start();
    store_loop(&ram_word, 0x123456u, ITERS);
    ok &= stop("ram");

    printf("stored: vga %06x ram %06x\n", (unsigned) (*palette & 0xffffffu),
           (unsigned) ram_word);
    CSRW(mcountinhibit, 0);
    return ok ? 0 : 1;
}
