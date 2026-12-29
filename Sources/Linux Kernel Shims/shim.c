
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
