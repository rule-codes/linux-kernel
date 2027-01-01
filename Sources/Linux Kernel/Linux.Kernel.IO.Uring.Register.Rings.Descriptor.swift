#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register.Rings {
        @frozen public struct Descriptor {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Rings.Descriptor {
        public static let register = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 20)

        public static let unregister = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 21)
    }

    extension Linux.Kernel.IO.Uring.Register.Rings.Descriptor: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Rings.Descriptor: Swift.Hashable {}
#endif
