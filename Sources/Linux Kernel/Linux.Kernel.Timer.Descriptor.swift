#if os(Linux)

    @_spi(Syscall) public import ISO_9945
    import Error

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.Timer {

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

    extension Linux.Kernel.Timer.Descriptor {

        public static func create(
            clock: Linux.Kernel.Timer.Clock = .monotonic,
            flags: Int32? = nil
        ) throws(Linux.Kernel.Timer.Descriptor.Error) -> Linux.Kernel.Timer.Descriptor {

            let fd = timerfd_create(clock.id, flags ?? Int32(TFD_CLOEXEC))
            guard fd >= 0 else {
                throw .create(.posix(errno))
            }
            return Linux.Kernel.Timer.Descriptor(
                descriptor: ISO.`9945`.Kernel.Descriptor(_rawValue: fd)
            )
        }
    }

    extension Linux.Kernel.Timer.Descriptor {

        public func arm(at deadline: Linux.Kernel.Time.Specification) throws(Linux.Kernel.Timer.Descriptor.Error) {
            try set(deadline, flags: Int32(TFD_TIMER_ABSTIME))
        }

        public func disarm() throws(Linux.Kernel.Timer.Descriptor.Error) {
            try set(Linux.Kernel.Time.Specification(seconds: 0, nanoseconds: 0), flags: 0)
        }

        private func set(
            _ value: Linux.Kernel.Time.Specification,
            flags: Int32
        ) throws(Linux.Kernel.Timer.Descriptor.Error) {
            var specification = itimerspec()
            specification.it_value.tv_sec = Int(value.seconds)
            specification.it_value.tv_nsec = Int(value.nanoseconds)
            let result = unsafe timerfd_settime(descriptor._rawValue, flags, &specification, nil)
            guard result == 0 else {
                throw .set(.posix(errno))
            }
        }
    }

    extension ISO.`9945`.Kernel.Descriptor {

        public init(_ timerDescriptor: consuming Linux.Kernel.Timer.Descriptor) {
            self = timerDescriptor.descriptor
        }
    }

    extension Linux.Kernel.Timer.Descriptor {

        public consuming func close() {
            _ = consume self
        }
    }

#endif
