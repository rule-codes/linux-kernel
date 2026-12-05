#define _GNU_SOURCE
#include "include/allocation_tracking.h"
#include <dlfcn.h>
#include <pthread.h>
#include <stdio.h>
#include <string.h>

static __thread int tracking_enabled = 1;
static __thread AllocationStats stats = {0};
// Every allocation call of the thread, of any entry point, counted always: what `tracking_allocation_calls` reads.
static __thread uint64_t allocation_calls = 0;

static void* (*real_malloc)(size_t) = NULL;
static void* (*real_calloc)(size_t, size_t) = NULL;
static void* (*real_realloc)(void*, size_t) = NULL;
static int (*real_posix_memalign)(void**, size_t, size_t) = NULL;
static void* (*real_aligned_alloc)(size_t, size_t) = NULL;
static void (*real_free)(void*) = NULL;
static pthread_once_t init_once = PTHREAD_ONCE_INIT;

// `dlsym` may call `calloc` before `real_calloc` is known; such a call is served from this buffer and never freed.
static __thread int resolving = 0;
static char bootstrap[4096];
static size_t bootstrap_used = 0;

static void init_hooks(void) {
    resolving = 1;
    real_malloc = dlsym(RTLD_NEXT, "malloc");
    real_calloc = dlsym(RTLD_NEXT, "calloc");
    real_realloc = dlsym(RTLD_NEXT, "realloc");
    real_posix_memalign = dlsym(RTLD_NEXT, "posix_memalign");
    real_aligned_alloc = dlsym(RTLD_NEXT, "aligned_alloc");
    real_free = dlsym(RTLD_NEXT, "free");
    resolving = 0;
}

static int is_bootstrap(void* ptr) {
    return (char*)ptr >= bootstrap && (char*)ptr < bootstrap + sizeof(bootstrap);
}

void* malloc(size_t size) {
    pthread_once(&init_once, init_hooks);

    void* ptr = real_malloc(size);

    if (ptr != NULL) allocation_calls++;
    if (tracking_enabled && ptr != NULL) {
        stats.allocations++;
        stats.bytes_allocated += size;
    }

    return ptr;
}

void* calloc(size_t count, size_t size) {
    if (resolving && real_calloc == NULL) {
        size_t total = (count * size + 15) & ~(size_t)15;
        if (bootstrap_used + total > sizeof(bootstrap)) return NULL;
        void* ptr = bootstrap + bootstrap_used;
        bootstrap_used += total;
        return ptr;
    }
    pthread_once(&init_once, init_hooks);
    void* ptr = real_calloc(count, size);
    if (ptr != NULL) allocation_calls++;
    return ptr;
}

void* realloc(void* old, size_t size) {
    pthread_once(&init_once, init_hooks);
    void* ptr = real_realloc(old, size);
    if (ptr != NULL) allocation_calls++;
    return ptr;
}

int posix_memalign(void** out, size_t alignment, size_t size) {
    pthread_once(&init_once, init_hooks);
    int result = real_posix_memalign(out, alignment, size);
    if (result == 0) allocation_calls++;
    return result;
}

void* aligned_alloc(size_t alignment, size_t size) {
    pthread_once(&init_once, init_hooks);
    void* ptr = real_aligned_alloc(alignment, size);
    if (ptr != NULL) allocation_calls++;
    return ptr;
}

void free(void* ptr) {
    if (is_bootstrap(ptr)) return;
    pthread_once(&init_once, init_hooks);

    if (tracking_enabled && ptr != NULL) {
        stats.deallocations++;
    }

    real_free(ptr);
}

void tracking_start(void) {
    memset(&stats, 0, sizeof(stats));
    tracking_enabled = 1;
}

AllocationStats tracking_stop(void) {
    tracking_enabled = 0;
    return stats;
}

AllocationStats tracking_current(void) {
    return stats;
}

void tracking_reset(void) {
    memset(&stats, 0, sizeof(stats));
}

uint64_t tracking_allocation_calls(void) {
    return allocation_calls;
}
