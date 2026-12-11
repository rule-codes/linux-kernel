#if os(Linux)

    public import ISO_9945
    public import CPU

    extension Linux.Kernel.IO.Uring.Params.Submission {

        @frozen public struct Thread: Sendable, Equatable {

            public var cpu: CPU.Logical.ID

            public var idle: Swift.Duration

            public init(
                cpu: CPU.Logical.ID = CPU.Logical.ID(_unchecked: .zero),
                idle: Swift.Duration = .zero
            ) {
                self.cpu = cpu
                self.idle = idle
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Params.Submission.Thread {

        internal init(cCpu: UInt32, cIdle: UInt32) {
            self.cpu = CPU.Logical.ID(_unchecked: Ordinal(UInt(cCpu)))
            self.idle = .milliseconds(Int(cIdle))
        }

        internal var cCpu: UInt32 {
            guard let value = UInt32(exactly: Int(bitPattern: cpu)) else {
                preconditionFailure("CPU identifier must be representable as UInt32")
            }
            return value
        }

        internal var cIdle: UInt32 {
            let (seconds, attoseconds) = idle.components
            let ms = seconds * 1000 + attoseconds / 1_000_000_000_000_000
            return UInt32(clamping: ms)
        }
    }

#endif
