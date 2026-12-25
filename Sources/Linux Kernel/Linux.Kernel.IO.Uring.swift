#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    import ISO_9945_Kernel_File
    import Error
    public import Memory
    internal import Difference

    import CPU

    internal import ISO_9945_C_Library

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.IO {

        @safe
        @frozen public struct Uring: ~Copyable {

            @usableFromInline let ringDescriptor: ISO.`9945`.Kernel.Descriptor

            @usableFromInline let sqHead: UnsafeMutablePointer<UInt32>
            @usableFromInline let sqTail: UnsafeMutablePointer<UInt32>
            @usableFromInline let sqMask: Submission.Queue.Mask
            @usableFromInline let sqEntries: Submission.Count
            @usableFromInline let sqArray: UnsafeMutablePointer<UInt32>
            @usableFromInline let sqes: UnsafeMutablePointer<Submission.Queue.Entry>

            @usableFromInline let cqHead: UnsafeMutablePointer<UInt32>
            @usableFromInline let cqTail: UnsafeMutablePointer<UInt32>
            @usableFromInline let cqMask: Completion.Queue.Mask
            @usableFromInline let cqes: UnsafePointer<Completion.Queue.Entry>

            @usableFromInline var sqeHead: UInt32 = 0
            @usableFromInline var sqeTail: UInt32 = 0

            @usableFromInline let singleMmap: Bool

            public let features: Params.Features
            public let setupOptions: Setup.Options

            @usableFromInline let sqRingAddr: Memory::Memory.Address
            @usableFromInline let sqRingSize: ISO.`9945`.Kernel.File.Size
            @usableFromInline let cqRingAddr: Memory::Memory.Address
            @usableFromInline let cqRingSize: ISO.`9945`.Kernel.File.Size
            @usableFromInline let sqeAddr: Memory::Memory.Address
            @usableFromInline let sqeSize: ISO.`9945`.Kernel.File.Size

            @unsafe
            init(
                ringDescriptor: consuming ISO.`9945`.Kernel.Descriptor,
                sqHead: UnsafeMutablePointer<UInt32>,
                sqTail: UnsafeMutablePointer<UInt32>,
                sqMask: Submission.Queue.Mask,
                sqEntries: Submission.Count,
                sqArray: UnsafeMutablePointer<UInt32>,
                sqes: UnsafeMutablePointer<Submission.Queue.Entry>,
                cqHead: UnsafeMutablePointer<UInt32>,
                cqTail: UnsafeMutablePointer<UInt32>,
                cqMask: Completion.Queue.Mask,
                cqes: UnsafePointer<Completion.Queue.Entry>,
                singleMmap: Bool,
                features: Params.Features,
                sqRingAddr: Memory::Memory.Address,
                sqRingSize: ISO.`9945`.Kernel.File.Size,
                cqRingAddr: Memory::Memory.Address,
                cqRingSize: ISO.`9945`.Kernel.File.Size,
                sqeAddr: Memory::Memory.Address,
                sqeSize: ISO.`9945`.Kernel.File.Size,
                setupOptions: Setup.Options
            ) {
                self.ringDescriptor = consume ringDescriptor
                unsafe self.sqHead = unsafe sqHead
                unsafe self.sqTail = unsafe sqTail
                self.sqMask = sqMask
                self.sqEntries = sqEntries
                unsafe self.sqArray = unsafe sqArray
                unsafe self.sqes = unsafe sqes
                unsafe self.cqHead = unsafe cqHead
                unsafe self.cqTail = unsafe cqTail
                self.cqMask = cqMask
                unsafe self.cqes = unsafe cqes
                self.sqeHead = 0
                self.sqeTail = 0
                self.singleMmap = singleMmap
                self.features = features
                self.setupOptions = setupOptions
                self.sqRingAddr = sqRingAddr
                self.sqRingSize = sqRingSize
                self.cqRingAddr = cqRingAddr
                self.cqRingSize = cqRingSize
                self.sqeAddr = sqeAddr
                self.sqeSize = sqeSize
            }

            deinit {
                unsafe munmap(UnsafeMutableRawPointer(sqRingAddr), Int(sqRingSize))

                if !singleMmap {
                    unsafe munmap(UnsafeMutableRawPointer(cqRingAddr), Int(cqRingSize))
                }
                unsafe munmap(UnsafeMutableRawPointer(sqeAddr), Int(sqeSize))
            }
        }
    }

    extension Linux.Kernel.IO.Uring {

        public static func setup(
            entries: Submission.Count,
            params: inout Params
        ) throws(Linux.Kernel.IO.Uring.Error) -> ISO.`9945`.Kernel.Descriptor {
            var cParams = params.cValue
            let fd = unsafe swift_io_uring_setup(UInt32(entries), &cParams)
            guard fd >= 0 else {
                throw .setup(.posix(errno))
            }

            params = Params(cParams)
            return ISO.`9945`.Kernel.Descriptor(_rawValue: fd)
        }

        public static func enter(
            _ fd: borrowing ISO.`9945`.Kernel.Descriptor,
            toSubmit: Submission.Count,
            minComplete: Completion.Count,
            flags: Enter.Options
        ) throws(Linux.Kernel.IO.Uring.Error) -> Submission.Count {
            let result = swift_io_uring_enter(
                fd._rawValue,
                UInt32(toSubmit),
                UInt32(minComplete),
                .init(flags),
                nil,
                0
            )
            return try submitted(result)
        }

        public static func enter(
            _ fd: borrowing ISO.`9945`.Kernel.Descriptor,
            toSubmit: Submission.Count,
            minComplete: Completion.Count,
            timeout: Swift.Duration,
            flags: Enter.Options
        ) throws(Linux.Kernel.IO.Uring.Error) -> Submission.Count {
            let (seconds, attoseconds) = max(timeout, .zero).components
            let result = swift_io_uring_enter_timeout(
                fd._rawValue,
                UInt32(toSubmit),
                UInt32(minComplete),
                .init(flags.union([.getEvents, .extArg])),
                seconds,
                attoseconds / 1_000_000_000
            )
            return try submitted(result)
        }

        private static func submitted(
            _ result: Int32
        ) throws(Linux.Kernel.IO.Uring.Error) -> Submission.Count {
            guard result >= 0 else {
                let code = Error::Error.Code.posix(errno)
                if code.posix == EINTR { throw .interrupted }
                if code.posix == ETIME { throw .expired }
                throw .enter(code)
            }
            return Submission.Count(_unchecked: Cardinal(UInt(result)))
        }

        @unsafe
        public static func register(
            _ fd: borrowing ISO.`9945`.Kernel.Descriptor,
            opcode: Register.Opcode,
            argument: UnsafeMutableRawPointer?,
            count: UInt32
        ) throws(Linux.Kernel.IO.Uring.Error) {
            let result = unsafe swift_io_uring_register(
                fd._rawValue,
                .init(opcode),
                argument,
                count
            )
            guard result >= 0 else {
                throw .register(.posix(errno))
            }
        }

        public static func close(_ fd: consuming ISO.`9945`.Kernel.Descriptor) {
            do throws(ISO.`9945`.Kernel.Close.Error) {
                try ISO.`9945`.Kernel.Close.close(consume fd)
            } catch {

            }
        }
    }

    extension Linux.Kernel.IO.Uring {

        public func enter(
            toSubmit: Submission.Count,
            minComplete: Completion.Count,
            flags: Enter.Options
        ) throws(Error) -> Submission.Count {
            try Self.enter(
                ringDescriptor,
                toSubmit: toSubmit,
                minComplete: minComplete,
                flags: flags
            )
        }

        public func enter(
            toSubmit: Submission.Count,
            minComplete: Completion.Count,
            timeout: Swift.Duration,
            flags: Enter.Options
        ) throws(Error) -> Submission.Count {
            try Self.enter(
                ringDescriptor,
                toSubmit: toSubmit,
                minComplete: minComplete,
                timeout: timeout,
                flags: flags
            )
        }

        @unsafe
        internal func register(
            opcode: Register.Opcode,
            argument: UnsafeMutableRawPointer?,
            count: UInt32
        ) throws(Error) {
            try unsafe Self.register(
                ringDescriptor,
                opcode: opcode,
                argument: argument,
                count: count
            )
        }

        public func register(
            eventfd descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Error) {
            var fd = descriptor._rawValue
            try withUnsafeMutablePointer(to: &fd) {
                (ptr: UnsafeMutablePointer<Int32>) throws(Error) in
                try unsafe self.register(
                    opcode: .eventfd.register,
                    argument: ptr,
                    count: 1
                )
            }
        }
    }

    extension Linux.Kernel.IO.Uring {

        public init(
            descriptor: consuming ISO.`9945`.Kernel.Descriptor,
            params: Linux.Kernel.IO.Uring.Params
        ) throws(Linux.Kernel.IO.Uring.Error) {
            let fd = descriptor._rawValue
            let isSingleMmap = params.features.contains(.singleMmap)

            let sqEntryCount = Int(bitPattern: params.sqEntries)
            let cqEntryCount = Int(bitPattern: params.cqEntries)
            let sqRingSz =
                _ringByteOffset(params.sqOff.array) + sqEntryCount * MemoryLayout<UInt32>.size
            let cqRingSz =
                _ringByteOffset(params.cqOff.cqes) + cqEntryCount
                * MemoryLayout<Linux.Kernel.IO.Uring.Completion.Queue.Entry>.size
            let sqeSz =
                sqEntryCount * MemoryLayout<Linux.Kernel.IO.Uring.Submission.Queue.Entry>.size

            let sqMmapSz = isSingleMmap ? max(sqRingSz, cqRingSz) : sqRingSz

            guard
                let sq = unsafe mmap(
                    nil,
                    sqMmapSz,
                    PROT_READ | PROT_WRITE,
                    MAP_SHARED | MAP_POPULATE,
                    fd,
                    0
                ),
                unsafe sq != MAP_FAILED
            else {
                throw .setup(.posix(errno))
            }

            let cq: UnsafeMutableRawPointer
            let cqMmapSz: Int
            if isSingleMmap {
                unsafe cq = unsafe sq
                cqMmapSz = 0
            } else {
                cqMmapSz = cqRingSz
                guard
                    let cqPtr = unsafe mmap(
                        nil,
                        cqRingSz,
                        PROT_READ | PROT_WRITE,
                        MAP_SHARED | MAP_POPULATE,
                        fd,
                        Int(Linux.Kernel.IO.Uring.Mmap.Offset.cqRing)
                    ),
                    unsafe cqPtr != MAP_FAILED
                else {
                    unsafe munmap(sq, sqMmapSz)
                    throw .setup(.posix(errno))
                }
                unsafe cq = unsafe cqPtr
            }

            guard
                let sqe = unsafe mmap(
                    nil,
                    sqeSz,
                    PROT_READ | PROT_WRITE,
                    MAP_SHARED | MAP_POPULATE,
                    fd,
                    Int(Linux.Kernel.IO.Uring.Mmap.Offset.sqes)
                ),
                unsafe sqe != MAP_FAILED
            else {
                unsafe munmap(sq, sqMmapSz)
                if !isSingleMmap { unsafe munmap(cq, cqMmapSz) }
                throw .setup(.posix(errno))
            }

            // SAFETY: `sq`, `cq` and `sqe` are the rings the kernel mapped for this descriptor, and every offset is
            // one the kernel reported in `params` for its own layout, so each address lies inside its mapping.
            unsafe self.init(
                ringDescriptor: consume descriptor,
                sqHead: sq.advanced(by: _ringByteOffset(params.sqOff.head)).assumingMemoryBound(
                    to: UInt32.self
                ),
                sqTail: sq.advanced(by: _ringByteOffset(params.sqOff.tail)).assumingMemoryBound(
                    to: UInt32.self
                ),
                sqMask: Submission.Queue.Mask(
                    rawValue: sq.load(
                        fromByteOffset: _ringByteOffset(params.sqOff.ringMask),
                        as: UInt32.self
                    )
                ),
                sqEntries: params.sqEntries,
                sqArray: sq.advanced(by: _ringByteOffset(params.sqOff.array)).assumingMemoryBound(
                    to: UInt32.self
                ),
                sqes: sqe.assumingMemoryBound(
                    to: Linux.Kernel.IO.Uring.Submission.Queue.Entry.self
                ),
                cqHead: cq.advanced(by: _ringByteOffset(params.cqOff.head)).assumingMemoryBound(
                    to: UInt32.self
                ),
                cqTail: cq.advanced(by: _ringByteOffset(params.cqOff.tail)).assumingMemoryBound(
                    to: UInt32.self
                ),
                cqMask: Completion.Queue.Mask(
                    rawValue: cq.load(
                        fromByteOffset: _ringByteOffset(params.cqOff.ringMask),
                        as: UInt32.self
                    )
                ),
                cqes: UnsafePointer(
                    cq.advanced(by: _ringByteOffset(params.cqOff.cqes))
                        .assumingMemoryBound(
                            to: Linux.Kernel.IO.Uring.Completion.Queue.Entry.self
                        )
                ),
                singleMmap: isSingleMmap,
                features: params.features,
                sqRingAddr: unsafe Memory::Memory.Address(sq),
                sqRingSize: ISO.`9945`.Kernel.File.Size(sqMmapSz),
                cqRingAddr: unsafe Memory::Memory.Address(cq),
                cqRingSize: ISO.`9945`.Kernel.File.Size(cqMmapSz),
                sqeAddr: unsafe Memory::Memory.Address(sqe),
                sqeSize: ISO.`9945`.Kernel.File.Size(sqeSz),
                setupOptions: params.flags
            )
        }
    }

    extension Linux.Kernel.IO.Uring {

        public var next: Slot {
            mutating _read {
                let slot = sqMask.slot(for: sqeTail)
                // SAFETY: `slot` is the tail masked by the ring mask, so it indexes one of the ring's entries.
                let ptr = unsafe sqes.advanced(by: slot)
                yield unsafe Slot(ptr)
            }
        }

        public var hasCapacity: Bool {
            mutating get {
                let head = unsafe CPU.Atomic.load(sqHead, ordering: .acquiring)
                return UInt32(sqEntries) > sqeTail &- head
            }
        }

        public mutating func advance() {
            sqeTail &+= 1
        }

        public mutating func flush() -> Submission.Count {
            let localTail = sqeTail
            let flushed = localTail &- sqeHead
            var toFlush = sqeHead
            while toFlush != localTail {
                let slot = sqMask.slot(for: toFlush)
                unsafe sqArray[slot] = UInt32(slot)
                toFlush &+= 1
            }
            sqeHead = localTail

            unsafe CPU.Atomic.store(sqTail, localTail, ordering: .releasing)

            return Submission.Count(_unchecked: Cardinal(UInt(flushed)))
        }

        public var pending: Submission.Count {
            Submission.Count(_unchecked: Cardinal(UInt(sqeTail &- sqeHead)))
        }

        public var unconsumed: Submission.Count {
            let head = unsafe CPU.Atomic.load(sqHead, ordering: .acquiring)
            return Submission.Count(_unchecked: Cardinal(UInt(sqeHead &- head)))
        }
    }

    extension Linux.Kernel.IO.Uring {

        public func take() -> Completion.Queue.Entry? {
            let head = unsafe cqHead.pointee
            let tail = unsafe CPU.Atomic.load(cqTail, ordering: .acquiring)
            guard head != tail else { return nil }

            // SAFETY: the slot is the head masked by the ring mask, and the entry is copied out before the
            // head is published, which is when the kernel may write the slot again.
            let entry = unsafe cqes[cqMask.slot(for: head)]
            unsafe CPU.Atomic.store(cqHead, head &+ 1, ordering: .releasing)
            return entry
        }

        public func drain(
            limit: Completion.Count,
            _ visitor: (Completion.Queue.Entry) -> Void
        ) -> Completion.Count {
            let maximum = min(Int(bitPattern: limit), Int(bitPattern: completionsAvailable))
            var count = 0

            while count < maximum, let entry = take() {
                visitor(entry)
                count += 1
            }
            return Completion.Count(_unchecked: Cardinal(UInt(count)))
        }

        public var completionsAvailable: Completion.Count {
            let tail = unsafe CPU.Atomic.load(cqTail, ordering: .acquiring)
            let head = unsafe cqHead.pointee
            return Completion.Count(_unchecked: Cardinal(UInt(tail &- head)))
        }
    }

    @usableFromInline
    internal func _ringByteOffset(_ offset: Memory.Address.Offset) -> Int {
        guard let bytes = Int(exactly: offset) else {
            preconditionFailure("io_uring ring offset \(offset) does not fit Int")
        }
        return bytes
    }

#endif
