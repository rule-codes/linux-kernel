
#if defined(__linux__)
#include <pthread.h>
#include <stddef.h>
#include <stdint.h>

/* GNU and musl declare it only under _GNU_SOURCE, which this file leaves off. */
extern int pthread_getname_np(pthread_t thread, char *name, size_t size);

int swift_pthread_getname(uintptr_t thread, char *name, size_t size) {
    return pthread_getname_np((pthread_t)thread, name, size);
}
#endif

#if defined(__linux__)
/*
 * mimalloc is the allocator of the static Linux SDK, and only its own thread can give back a heap. glibc's
 * malloc_trim gives back the free memory of every arena, the calling thread's among them.
 */
#if !defined(__GLIBC__) && __has_include(<mimalloc.h>)
#include <mimalloc.h>
#define SWIFT_LINUX_MIMALLOC 1
#elif defined(__GLIBC__)
#include <malloc.h>
#endif

void swift_linux_memory_collect(void) {
#if defined(SWIFT_LINUX_MIMALLOC)
    mi_collect(true);
#elif defined(__GLIBC__)
    malloc_trim(0);
#endif
}
#endif
