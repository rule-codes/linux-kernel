#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Register {
        @frozen public struct Rings {
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Rings {
        public static let enable = Linux.Kernel.IO.Uring.Register.Opcode(rawValue: 12)

        public static var descriptor: Descriptor.Type { Descriptor.self }
    }

    extension Linux.Kernel.IO.Uring.Register.Opcode {
        public static var rings: Linux.Kernel.IO.Uring.Register.Rings.Type {
            Linux.Kernel.IO.Uring.Register.Rings.self
        }
    }

    extension Linux.Kernel.IO.Uring.Register.Rings: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Register.Rings: Swift.Hashable {}
#endif
