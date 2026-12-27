#if os(Linux)

    import ISO_9945

    extension Linux.Kernel.IO.Uring {

        public func register(
            _ ring: borrowing Buffer.Ring,
            group: Buffer.Group,
            options: Buffer.Ring.Options = []
        ) throws(Error) {
            try register(ring.registration(group: group, options: options))
        }

        public func unregister(group: Buffer.Group) throws(Error) {
            var registration = Buffer.Ring.Registration(group: group)
            try unsafe self.register(
                opcode: .buffers.provided.unregister,
                argument: &registration.cValue,
                count: 1
            )
        }

        internal func register(_ registration: Buffer.Ring.Registration) throws(Error) {
            var value = registration.cValue
            try unsafe self.register(
                opcode: .buffers.provided.register,
                argument: &value,
                count: 1
            )
        }
    }

#endif
