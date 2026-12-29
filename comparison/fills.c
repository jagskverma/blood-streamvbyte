// Expose the exact static upstream generators. Discard its separate entry point.
#define main static_upstream_main
static int static_upstream_main(void);
#include "upstream/tests/perf.c"
#undef main

void perf_fill(uint32_t kind, uint32_t *out, size_t count) {
    srand(12345);
    switch (kind) {
    case 0: fill_log_uniform(out, count); break;
    case 1: fill_full_range(out, count); break;
    case 2: fill_four_byte(out, count); break;
    default: fill_small(out, count); break;
    }
}
