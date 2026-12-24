#if defined(__linux__)

#define _GNU_SOURCE
#include "include/allocation_trace.h"
#include <dlfcn.h>
#include <sched.h>
#include <sys/auxv.h>
#include <sys/mman.h>
#include <unwind.h>

// Why this part is C: it runs inside the allocator, which C interposes (the package README's laws).

enum { slot_count = 16, depth_limit = 128, frames_of_its_own = 8 };

struct allocation_trace {
    size_t depth;
    size_t capacity;
    size_t next;
    size_t mapped;
    // `capacity` records follow, each of `depth` + 2 words: the size asked for, the length, the addresses.
    uintptr_t records[];
};

int allocation_trace_active = 0;
static allocation_trace* slots[slot_count];
static int writers = 0;
static __thread int recording = 0;

typedef struct {
    uintptr_t caller;
    uintptr_t frames[depth_limit];
    size_t length;
    size_t skipped;
    int found;
} walk;

static _Unwind_Reason_Code step(struct _Unwind_Context* context, void* state) {
    walk* stack = state;
    uintptr_t address = (uintptr_t)_Unwind_GetIP(context);
    if (address == 0) return _URC_END_OF_STACK;
    if (!stack->found) {
        if (address != stack->caller) {
            return ++stack->skipped > frames_of_its_own ? _URC_END_OF_STACK : _URC_NO_REASON;
        }
        stack->found = 1;
    }
    stack->frames[stack->length++] = address;
    return stack->length < depth_limit ? _URC_NO_REASON : _URC_END_OF_STACK;
}

static _Unwind_Reason_Code ignore(struct _Unwind_Context* context, void* state) {
    (void)context;
    (void)state;
    return _URC_NO_REASON;
}

void allocation_trace_add(size_t size, void* caller) {
    if (recording) return;
    recording = 1;
    __atomic_fetch_add(&writers, 1, __ATOMIC_SEQ_CST);
    walk stack;
    stack.caller = (uintptr_t)caller;
    stack.length = 0;
    stack.skipped = 0;
    stack.found = 0;
    _Unwind_Backtrace(step, &stack);
    if (stack.length == 0) stack.frames[stack.length++] = (uintptr_t)caller;
    for (size_t slot = 0; slot < slot_count; slot++) {
        allocation_trace* trace = __atomic_load_n(&slots[slot], __ATOMIC_SEQ_CST);
        if (trace == NULL) continue;
        size_t index = __atomic_fetch_add(&trace->next, 1, __ATOMIC_RELAXED);
        if (index >= trace->capacity) continue;
        uintptr_t* record = trace->records + index * (trace->depth + 2);
        size_t length = stack.length < trace->depth ? stack.length : trace->depth;
        record[0] = size;
        record[1] = length;
        for (size_t frame = 0; frame < length; frame++) record[2 + frame] = stack.frames[frame];
    }
    __atomic_fetch_sub(&writers, 1, __ATOMIC_SEQ_CST);
    recording = 0;
}

int allocation_trace_pause(int paused) {
    int before = recording;
    recording = paused;
    return before;
}

allocation_trace* allocation_trace_start(size_t depth, size_t capacity) {
    if (depth > depth_limit) depth = depth_limit;
    size_t words;
    size_t bytes;
    if (__builtin_mul_overflow(capacity, depth + 2, &words)
        || __builtin_mul_overflow(words, sizeof(uintptr_t), &bytes)
        || __builtin_add_overflow(bytes, sizeof(allocation_trace), &bytes)) {
        return NULL;
    }
    // Mapped, not allocated, so that a recording is in no allocation count.
    void* memory = mmap(NULL, bytes, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (memory == MAP_FAILED) return NULL;
    allocation_trace* trace = memory;
    trace->depth = depth;
    trace->capacity = capacity;
    trace->next = 0;
    trace->mapped = bytes;
    // The unwinder's first walk may allocate; it happens here, before the recording runs.
    recording = 1;
    _Unwind_Backtrace(ignore, NULL);
    recording = 0;
    for (size_t slot = 0; slot < slot_count; slot++) {
        allocation_trace* empty = NULL;
        if (__atomic_compare_exchange_n(&slots[slot], &empty, trace, 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST)) {
            __atomic_fetch_add(&allocation_trace_active, 1, __ATOMIC_SEQ_CST);
            return trace;
        }
    }
    munmap(memory, bytes);
    return NULL;
}

void allocation_trace_stop(allocation_trace* trace) {
    for (size_t slot = 0; slot < slot_count; slot++) {
        allocation_trace* expected = trace;
        if (__atomic_compare_exchange_n(&slots[slot], &expected, NULL, 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST)) {
            __atomic_fetch_sub(&allocation_trace_active, 1, __ATOMIC_SEQ_CST);
            break;
        }
    }
    while (__atomic_load_n(&writers, __ATOMIC_SEQ_CST) != 0) sched_yield();
}

size_t allocation_trace_count(const allocation_trace* trace) {
    return trace->next < trace->capacity ? trace->next : trace->capacity;
}

size_t allocation_trace_lost(const allocation_trace* trace) {
    return trace->next - allocation_trace_count(trace);
}

const uintptr_t* allocation_trace_call(const allocation_trace* trace, size_t index, size_t* length, size_t* size) {
    const uintptr_t* record = trace->records + index * (trace->depth + 2);
    *size = record[0];
    *length = record[1];
    return record + 2;
}

void allocation_trace_free(allocation_trace* trace) {
    munmap(trace, trace->mapped);
}

int allocation_trace_locate(uintptr_t address, const char** module, const char** file, uintptr_t* base,
                            const char** symbol, uintptr_t* symbol_address) {
    Dl_info info;
    if (dladdr((void*)(address - 1), &info) == 0 || info.dli_fname == NULL) return 0;
    // The main program's path is what it was started with, which may no longer open; the link in proc does.
    Dl_info program;
    int main_program = dladdr((void*)getauxval(AT_PHDR), &program) != 0 && program.dli_fbase == info.dli_fbase;
    *module = info.dli_fname;
    *file = main_program ? "/proc/self/exe" : info.dli_fname;
    *base = (uintptr_t)info.dli_fbase;
    *symbol = info.dli_sname;
    *symbol_address = (uintptr_t)info.dli_saddr;
    return 1;
}

#endif
