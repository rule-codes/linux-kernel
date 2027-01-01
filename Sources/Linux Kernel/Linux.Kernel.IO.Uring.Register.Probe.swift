#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register {
        @frozen public struct Probe {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Probe {
        public static let register = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 8)
    }

    extension Linux.Kernel.IO.Uring.Register.Opcode {
        public static var probe: Linux.Kernel.IO.Uring.Register.Probe.Type {
            Linux.Kernel.IO.Uring.Register.Probe.self
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Probe: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Probe: Swift.Hashable {}
#endif
