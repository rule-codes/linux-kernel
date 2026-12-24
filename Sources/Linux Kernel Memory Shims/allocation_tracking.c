#define _GNU_SOURCE
#include "include/allocation_trace.h"
#include "include/allocation_tracking.h"
#include <dlfcn.h>
#include <pthread.h>
#include <string.h>

// Why this part is C is among the package README's laws. Here the counters are only added to; Linux Kernel Memory
// Standard reads them.

static __thread tracking_counters counters;

// The process-wide count: every thread adds to it, so work on a worker thread is in it. The calling thread's own
// count is `counters.called`.
static uint64_t process_calls = 0;
static uint64_t process_bytes = 0;

static inline void count_call(size_t size, void* caller) {
#if defined(__linux__)
    if (__atomic_load_n(&allocation_trace_active, __ATOMIC_RELAXED) != 0) allocation_trace_add(size, caller);
#else
    (void)caller;
#endif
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
static size_t (*real_usable)(void*) = NULL;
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
    real_usable = dlsym(RTLD_NEXT, "malloc_usable_size");
    resolving = 0;
}

tracking_counters* _Nonnull tracking_thread_counters(void) {
    return &counters;
}

// The C library gives a request a block 16 bytes larger when the rest of a free block is too small to stand alone, so
// the usable size of a block depends on the state of the heap. Swift takes the capacity of an array from the usable
// size, and an array in a larger block grows one time less. So each block here answers the usable size of its request:
// the request is written, marked, in the last word of its block, past what `malloc_usable_size` says is usable.
static const size_t word = sizeof(size_t);

static inline size_t usable(size_t size) {
    size_t block = (size + word + 15) & ~(size_t)15;
    return (block < 32 ? 32 : block) - word;
}

static inline size_t padded(size_t size) {
    return size > PTRDIFF_MAX - 64 ? size : usable(size) + word;
}

static inline size_t mark(void* ptr) {
    return (size_t)(uintptr_t)ptr ^ (size_t)0x9E3779B97F4A7C15u;
}

static inline void write_request(void* ptr, size_t size) {
    size_t marked = size ^ mark(ptr);
    memcpy((char*)ptr + real_usable(ptr) - word, &marked, word);
}

// A block of an entry point that is not counted here, such as `memalign`, has no request in it and keeps the C
// library's answer.
size_t malloc_usable_size(void* ptr) {
    if (ptr == NULL) return 0;
    pthread_once(&init_once, init_hooks);
    size_t whole = real_usable(ptr);
    if (whole < word) return whole;
    size_t size;
    memcpy(&size, (char*)ptr + whole - word, word);
    size ^= mark(ptr);
    return size <= whole - word && usable(size) <= whole - word ? usable(size) : whole;
}

void* malloc(size_t size) {
    pthread_once(&init_once, init_hooks);
    void* ptr = real_malloc(padded(size));
    if (ptr != NULL) {
        write_request(ptr, size);
        count_call(size, __builtin_return_address(0));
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
    size_t total;
    if (__builtin_mul_overflow(count, size, &total)) return real_calloc(count, size);
    void* ptr = real_calloc(1, padded(total));
    if (ptr != NULL) {
        write_request(ptr, total);
        count_call(total, __builtin_return_address(0));
    }
    return ptr;
}

void* realloc(void* old, size_t size) {
    pthread_once(&init_once, init_hooks);
    // A size of 0 frees `old`.
    void* ptr = real_realloc(old, old != NULL && size == 0 ? 0 : padded(size));
    if (ptr != NULL) {
        write_request(ptr, size);
        count_call(size, __builtin_return_address(0));
    }
    return ptr;
}

int posix_memalign(void** out, size_t alignment, size_t size) {
    pthread_once(&init_once, init_hooks);
    int result = real_posix_memalign(out, alignment, padded(size));
    if (result == 0) {
        write_request(*out, size);
        count_call(size, __builtin_return_address(0));
    }
    return result;
}

void* aligned_alloc(size_t alignment, size_t size) {
    pthread_once(&init_once, init_hooks);
    void* ptr = real_aligned_alloc(alignment, padded(size));
    if (ptr != NULL) {
        write_request(ptr, size);
        count_call(size, __builtin_return_address(0));
    }
    return ptr;
}

void free(void* ptr) {
    if ((char*)ptr >= bootstrap && (char*)ptr < bootstrap + sizeof(bootstrap)) return;
    pthread_once(&init_once, init_hooks);
    if (ptr != NULL) counters.counted.deallocations++;
    real_free(ptr);
}
