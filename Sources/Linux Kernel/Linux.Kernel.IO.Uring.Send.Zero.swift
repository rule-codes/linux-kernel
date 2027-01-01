#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Send {
        @frozen public struct Zero {
        }
    }

    extension Linux.Kernel.IO.Uring.Send.Zero {
        public static let copy = Linux.Kernel.IO.Uring.Opcode(rawValue: 47)

        public static let msg = Linux.Kernel.IO.Uring.Opcode(rawValue: 48)
    }

    extension Linux.Kernel.IO.Uring.Send.Zero: Swift.Equatable {}
    extension Linux.Kernel.IO.Uring.Send.Zero: Swift.Hashable {}
#endif
