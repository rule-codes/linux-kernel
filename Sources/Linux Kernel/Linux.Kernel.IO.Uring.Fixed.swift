#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring {
        @frozen public struct Fixed {
        }
    }

    extension Linux.Kernel.IO.Uring.Fixed {
        public static let install = Linux.Kernel.IO.Uring.Opcode(rawValue: 54)
    }

    extension Linux.Kernel.IO.Uring.Opcode {
        public static var fixed: Linux.Kernel.IO.Uring.Fixed.Type {
            Linux.Kernel.IO.Uring.Fixed.self
        }
    }

    extension Linux.Kernel.IO.Uring.Fixed: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Fixed: Swift.Hashable {}
#endif
