#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    @_spi(Syscall) public import ISO_9945_Kernel_Signal
    import Error

    internal import ISO_9945_C_Library

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.Signal {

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

    extension Linux.Kernel.Signal.Descriptor {

        public static func create(
            mask: borrowing ISO.`9945`.Kernel.Signal.Set,
            flags: Int32? = nil
        ) throws(Linux.Kernel.Signal.Descriptor.Error) -> Linux.Kernel.Signal.Descriptor {

            let resolvedFlags = flags ?? Int32(truncatingIfNeeded: SFD_CLOEXEC)

            let fd = unsafe mask.withUnsafeRawPointer { raw in
                unsafe signalfd(-1, raw.assumingMemoryBound(to: sigset_t.self), resolvedFlags)
            }
            guard fd >= 0 else {
                throw .create(.posix(errno))
            }
            return Linux.Kernel.Signal.Descriptor(
                descriptor: ISO.`9945`.Kernel.Descriptor(_rawValue: fd)
            )
        }
    }

    extension ISO.`9945`.Kernel.Descriptor {

        public init(_ signalDescriptor: consuming Linux.Kernel.Signal.Descriptor) {
            self = signalDescriptor.descriptor
        }
    }

    extension Linux.Kernel.Signal.Descriptor {

        public consuming func close() {
            _ = consume self
        }
    }

    extension Linux.Kernel.Signal.Descriptor: Swift.Equatable {}
    extension Linux.Kernel.Signal.Descriptor: Swift.Hashable {}
#endif
