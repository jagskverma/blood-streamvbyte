#include <stdint.h>

// Observe a slice address before timing. No codec or allocation here.
uint64_t svba_offset(const void *base) {
    return (uintptr_t)base & 127u;
}
