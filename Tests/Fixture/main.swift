// A process for the tests of `Linux.Thread.Stack` to measure from outside.
//
//   stacks <count> <size> <depth>
//       Starts <count> threads with a stack of <size> bytes that the C library allocates. The
//       first one recurses <depth> frames that each fill 1024 bytes of stack. Writes "ready" to
//       standard output when every thread is started and the recursion has returned, then waits
//       for standard input to close.
//
//   guarded <count> <size> <depth>
//       As `stacks`, but the stacks are slots of <size> bytes in one mapping, each with a guard
//       page installed with madvise(MADV_GUARD_INSTALL) at its bottom, as glibc 2.42 and later
//       lay them out. Writes "unsupported" when the kernel has no guard regions.
//
//   denied <pid>
//       Measures the stacks of process <pid>, as the user `nobody` when started as root.
//       Ends with 0 when that fails with `.denied`, 1 when it succeeds, 2 for another error.

#if os(Linux)

    import Linux_Kernel_Thread

    #if canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    @inline(never)
    func descend(_ depth: Int) -> Int {
        guard depth > 0 else { return 0 }
        return withUnsafeTemporaryAllocation(byteCount: 1024, alignment: 16) { frame in
            unsafe frame.initializeMemory(as: UInt8.self, repeating: 0xA5)
            let below = descend(depth - 1)
            return unsafe below &+ Int(frame[depth % 1024])
        }
    }

    final class Start {
        let depth: Int
        let signal: Int32

        init(depth: Int, signal: Int32) {
            self.depth = depth
            self.signal = signal
        }
    }

    /// The stack of each thread: `nil` lets the C library allocate one of `size` bytes.
    func run(stacks: [UnsafeMutableRawPointer?], size: Int, depth: Int) -> Int32 {
        var started: [Int32] = [0, 0]
        guard unsafe pipe(&started) == 0 else { return 3 }

        var depths = unsafe Array(repeating: 0, count: stacks.count)
        if !depths.isEmpty { depths[0] = depth }

        for unsafe (stack, depth) in unsafe zip(stacks, depths) {
            let start = Start(depth: depth, signal: started[1])
            let result = withUnsafeTemporaryAllocation(of: pthread_attr_t.self, capacity: 1) { storage in
                guard let attributes = storage.baseAddress, unsafe pthread_attr_init(attributes) == 0 else { return Int32(-1) }
                defer { unsafe pthread_attr_destroy(attributes) }
                if let stack = unsafe stack {
                    guard unsafe pthread_attr_setstack(attributes, stack, size) == 0 else { return -1 }
                } else {
                    guard unsafe pthread_attr_setstacksize(attributes, size) == 0 else { return -1 }
                }
                var thread: pthread_t = 0
                return unsafe pthread_create(
                    &thread,
                    attributes,
                    { argument in
                        guard let argument = unsafe argument else { return nil }
                        let start = unsafe Unmanaged<Start>.fromOpaque(argument).takeRetainedValue()
                        var byte = UInt8(truncatingIfNeeded: descend(start.depth)) | 1
                        _ = unsafe write(start.signal, &byte, 1)
                        while true { pause() }
                    },
                    unsafe Unmanaged.passRetained(start).toOpaque()
                )
            }
            guard result == 0 else { return 3 }
        }

        var byte: UInt8 = 0
        var seen = 0
        while unsafe seen < stacks.count {
            let result = unsafe read(started[0], &byte, 1)
            if result == 1 { seen += 1 } else if result == 0 || errno != EINTR { return 3 }
        }

        say("ready")
        while true {
            let result = unsafe read(0, &byte, 1)
            if result == 0 || (result < 0 && errno != EINTR) { return 0 }
        }
    }

    func guarded(count: Int, size: Int, depth: Int) -> Int32 {
        let page = Int(sysconf(Int32(_SC_PAGESIZE)))
        let flags = MAP_PRIVATE | MAP_ANONYMOUS | MAP_STACK
        guard let base = unsafe mmap(nil, count * size, PROT_READ | PROT_WRITE, flags, -1, 0), unsafe base != MAP_FAILED else {
            return 3
        }
        let slots = unsafe stride(from: 0, to: count * size, by: size).map { unsafe base + $0 }
        for unsafe slot in unsafe slots {
            // MADV_GUARD_INSTALL, Linux 6.13 and later.
            guard unsafe madvise(slot, page, 102) == 0 else {
                say("unsupported")
                return 0
            }
        }
        return unsafe run(stacks: slots.map { unsafe $0 + page }, size: size - page, depth: depth)
    }

    func denied(_ process: Int32) -> Int32 {
        if getuid() == 0 {
            guard setgid(65534) == 0, setuid(65534) == 0 else { return 3 }
        }
        do throws(Linux.Process.Error) {
            _ = try Linux.Thread.Stack.Use(of: .init(process))
            return 1
        } catch {
            return error == .denied ? 0 : 2
        }
    }

    func say(_ line: String) {
        let text = line + "\n"
        _ = text.withCString { unsafe write(1, $0, strlen($0)) }
    }

    let arguments = CommandLine.arguments
    if arguments.count == 5, let count = Int(arguments[2]), let size = Int(arguments[3]), let depth = Int(arguments[4]) {
        switch arguments[1] {
        case "stacks": exit(unsafe run(stacks: Array(repeating: nil, count: count), size: size, depth: depth))
        case "guarded": exit(guarded(count: count, size: size, depth: depth))
        default: exit(64)
        }
    } else if arguments.count == 3, arguments[1] == "denied", let process = Int32(arguments[2]) {
        exit(denied(process))
    } else {
        exit(64)
    }

#endif
