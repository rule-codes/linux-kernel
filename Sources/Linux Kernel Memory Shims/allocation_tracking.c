#define _GNU_SOURCE
#include "include/allocation_tracking.h"
#include <dlfcn.h>
#include <pthread.h>

// Why this part is C is among the package README's laws. Here the counters are only added to; Linux Kernel Memory
// Standard reads them.

static __thread tracking_counters counters;

// The process-wide count: every thread adds to it, so work on a worker thread is in it. The calling thread's own
// count is `counters.called`.
static uint64_t process_calls = 0;
static uint64_t process_bytes = 0;

static inline void count_call(size_t size) {
    __atomic_fetch_add(&process_calls, 1, __ATOMIC_RELAXED);
    __atomic_fetch_add(&process_bytes, (uint64_t)size, __ATOMIC_RELAXED);
    counters.called.calls++;
    counters.called.bytes += (uint64_t)size;
}

tracking_call_count tracking_process(void) {
    tracking_call_count count;
    count.calls = __atomic_load_n(&process_calls, __ATOMIC_RELAXED);
    count.bytes = __atomic_load_n(&process_bytes, __ATOMIC_RELAXED);
    return count;
}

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

tracking_counters* _Nonnull tracking_thread_counters(void) {
    return &counters;
}

void* malloc(size_t size) {
    pthread_once(&init_once, init_hooks);
    void* ptr = real_malloc(size);
    if (ptr != NULL) {
        count_call(size);
        counters.counted.allocations++;
        counters.counted.bytes_allocated += size;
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
    if (ptr != NULL) count_call(count * size);
    return ptr;
}

void* realloc(void* old, size_t size) {
    pthread_once(&init_once, init_hooks);
    void* ptr = real_realloc(old, size);
    if (ptr != NULL) count_call(size);
    return ptr;
}

int posix_memalign(void** out, size_t alignment, size_t size) {
    pthread_once(&init_once, init_hooks);
    int result = real_posix_memalign(out, alignment, size);
    if (result == 0) count_call(size);
    return result;
}

void* aligned_alloc(size_t alignment, size_t size) {
    pthread_once(&init_once, init_hooks);
    void* ptr = real_aligned_alloc(alignment, size);
    if (ptr != NULL) count_call(size);
    return ptr;
}

void free(void* ptr) {
    if ((char*)ptr >= bootstrap && (char*)ptr < bootstrap + sizeof(bootstrap)) return;
    pthread_once(&init_once, init_hooks);
    if (ptr != NULL) counters.counted.deallocations++;
    real_free(ptr);
}
