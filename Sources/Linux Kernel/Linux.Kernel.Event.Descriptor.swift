#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    import Error

    internal import ISO_9945_C_Library

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.Event {

        // swift-linter:disable:next unfrozen public type
        // REASON: Its stored descriptor is SPI, which a frozen struct cannot declare.
        public struct Descriptor: ~Copyable, Sendable {

            @_spi(Syscall)
            public let descriptor: ISO.`9945`.Kernel.Descriptor

            @_spi(Syscall)
            @inlinable
            public init(descriptor: consuming ISO.`9945`.Kernel.Descriptor) {
                self.descriptor = descriptor
            }
        }
    }

    extension Linux.Kernel.Event.Descriptor {

        public static func create(
            value: UInt32 = 0,
            flags: Flags = .cloexec
        ) throws(Linux.Kernel.Event.Descriptor.Error) -> Linux.Kernel.Event.Descriptor {
            guard let descriptor = Linux.Kernel.Event.Descriptor(value: value, flags: flags) else {
                throw .create(.posix(errno))
            }
            return descriptor
        }

        internal init?(value: UInt32, flags: Flags) {
            let fd = eventfd(value, Int32(flags))
            guard fd >= 0 else { return nil }
            self.init(descriptor: ISO.`9945`.Kernel.Descriptor(_rawValue: fd))
        }
    }

    extension Linux.Kernel.Event.Descriptor {

        public mutating func read() throws(Linux.Kernel.Event.Descriptor.Error) -> UInt64 {
            var value: UInt64 = 0
            let result = unsafe ISO_9945_C_Library.read(
                descriptor._rawValue,
                &value,
                MemoryLayout<UInt64>.size
            )
            guard result == MemoryLayout<UInt64>.size else {
                let code = Error::Error.Code.posix(errno)
                if code == .posix(EAGAIN) {
                    throw .wouldBlock
                }
                throw .read(code)
            }
            return value
        }

        public mutating func write(_ value: UInt64) throws(Linux.Kernel.Event.Descriptor.Error) {
            guard Self.add(value, to: descriptor._rawValue) == MemoryLayout<UInt64>.size else {
                let code = Error::Error.Code.posix(errno)
                if code == .posix(EAGAIN) {
                    throw .wouldBlock
                }
                throw .write(code)
            }
        }

        public func signal() {
            Linux.Kernel.Event.Descriptor.signal(rawDescriptor: descriptor._rawValue)
        }

        package static func signal(rawDescriptor fd: Int32) {
            _ = add(1, to: fd)
        }

        private static func add(_ value: UInt64, to fd: Int32) -> Int {
            var value = value
            return unsafe ISO_9945_C_Library.write(fd, &value, MemoryLayout<UInt64>.size)
        }
    }

    extension ISO.`9945`.Kernel.Descriptor {

        public init(_ eventDescriptor: consuming Linux.Kernel.Event.Descriptor) {
            self = eventDescriptor.descriptor
        }
    }

    extension Linux.Kernel.Event.Descriptor {

        public consuming func close() {
            _ = consume self
        }
    }

    extension Linux.Kernel.Event.Descriptor: Swift.Equatable {}
    extension Linux.Kernel.Event.Descriptor: Swift.Hashable {}
#endif
