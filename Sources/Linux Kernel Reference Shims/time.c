#include "reference.h"

#if defined(__linux__)

#include <sys/stat.h>
#include <time.h>

int64_t swift_linux_clock_nanoseconds(int32_t clock) {
    struct timespec now;
    if (clock_gettime(clock, &now) != 0) return -1;
    return (int64_t)now.tv_sec * 1000000000 + now.tv_nsec;
}

int swift_linux_file_times(const char *path, struct swift_linux_file_times *times) {
    struct stat status;
    if (stat(path, &status) != 0) return -1;
    times->access = (struct swift_linux_time){status.st_atim.tv_sec, (uint32_t)status.st_atim.tv_nsec};
    times->change = (struct swift_linux_time){status.st_ctim.tv_sec, (uint32_t)status.st_ctim.tv_nsec};
    times->modification = (struct swift_linux_time){status.st_mtim.tv_sec, (uint32_t)status.st_mtim.tv_nsec};
    return 0;
}

#endif
