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
            try withUnsafeMutablePointer(to: &registration.cValue) { pointer throws(Error) in
                try unsafe self.register(
                    opcode: .buffers.provided.unregister,
                    argument: pointer,
                    count: 1
                )
            }
        }

        internal func register(_ registration: Buffer.Ring.Registration) throws(Error) {
            var value = registration.cValue
            try withUnsafeMutablePointer(to: &value) { pointer throws(Error) in
                try unsafe self.register(
                    opcode: .buffers.provided.register,
                    argument: pointer,
                    count: 1
                )
            }
        }
    }

#endif
