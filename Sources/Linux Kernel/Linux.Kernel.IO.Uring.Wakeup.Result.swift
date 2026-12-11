#if os(Linux)

    @_spi(Syscall) import ISO_9945

    extension Linux.Kernel.IO.Uring.Wakeup {

        @frozen public struct Result: ~Copyable {

            public let signal: @Sendable () -> Void

            @usableFromInline internal var _eventfd: Linux.Kernel.Event.Descriptor?

            init(
                signal: @escaping @Sendable () -> Void,
                eventfd: consuming Linux.Kernel.Event.Descriptor
            ) {
                self.signal = signal
                self._eventfd = consume eventfd
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Wakeup.Result {

        public consuming func eventfd() -> Linux.Kernel.Event.Descriptor {
            guard let descriptor = _eventfd.take() else {
                preconditionFailure("The eventfd is present until the result is consumed")
            }
            return descriptor
        }
    }

#endif
