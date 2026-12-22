#ifndef LINUX_KERNEL_REFERENCE_SHIMS_H
#define LINUX_KERNEL_REFERENCE_SHIMS_H

#include <stddef.h>
#include <stdint.h>

struct swift_linux_uapi_entry {
    const char *name;
    uint64_t value;
};

size_t swift_linux_uapi_kernel_count(void);
const struct swift_linux_uapi_entry *swift_linux_uapi_kernel(void);

size_t swift_linux_uapi_declared_count(void);
const struct swift_linux_uapi_entry *swift_linux_uapi_declared(void);

struct swift_linux_time {
    int64_t seconds;
    uint32_t nanoseconds;
};

struct swift_linux_file_times {
    struct swift_linux_time access;
    struct swift_linux_time change;
    struct swift_linux_time modification;
};

int64_t swift_linux_clock_nanoseconds(int32_t clock);
int swift_linux_file_times(const char *path, struct swift_linux_file_times *times);

#endif
