#if os(Linux)

    @_spi(Syscall) import ISO_9945
    import Error

    internal import ISO_9945_C_Library

    extension Linux.Kernel.IO.Uring {

        public func createWakeup() throws(Wakeup.Error) -> Wakeup.Result {

            let eventfd = try Self.createEventfd()

            do throws(Linux.Kernel.IO.Uring.Error) {
                try self.register(eventfd: eventfd.descriptor)
            } catch {
                throw .register(error.code)
            }

            let rawEfd = eventfd.descriptor._rawValue
            let signal: @Sendable () -> Void = {
                Linux.Kernel.Event.Descriptor.signal(rawDescriptor: rawEfd)
            }

            return Wakeup.Result(
                signal: signal,
                eventfd: consume eventfd
            )
        }

        private static func createEventfd() throws(Wakeup.Error) -> Linux.Kernel.Event.Descriptor {
            guard let descriptor = Linux.Kernel.Event.Descriptor(value: 0, flags: .cloexec) else {
                throw .eventfd(.posix(errno))
            }
            return descriptor
        }
    }

#endif
