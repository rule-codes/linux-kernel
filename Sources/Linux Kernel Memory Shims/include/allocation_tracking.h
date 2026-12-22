#ifndef ALLOCATION_TRACKING_H
#define ALLOCATION_TRACKING_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
    uint64_t allocations;
    uint64_t deallocations;
    uint64_t bytes_allocated;
} tracking_statistics;

/// Allocation calls, and the bytes they asked for.
typedef struct {
    /// Every allocation call: malloc, calloc, realloc, posix_memalign and aligned_alloc.
    uint64_t calls;
    /// The sizes those calls asked for.
    uint64_t bytes;
} tracking_call_count;

/// The calling thread's counters. The interposed allocator only adds to `counted` and `called`; the other fields are
/// Swift's own (Linux Kernel Memory Standard), and C never reads them.
typedef struct {
    /// The `malloc` calls, the `free` calls of a non-null pointer, and the sizes `malloc` was asked for.
    tracking_statistics counted;
    /// Every allocation call of this thread, realloc and calloc included.
    tracking_call_count called;
    int stopped;
    tracking_statistics start;
    tracking_statistics stop;
} tracking_counters;

/// The count of the whole process, all threads together.
tracking_call_count tracking_process(void);

/// The calling thread's counters. The address is valid on the calling thread only, while it lives.
tracking_counters* _Nonnull tracking_thread_counters(void) __attribute__((returns_nonnull));

#ifdef __cplusplus
}
#endif

#endif
