#if os(Linux)

    import ISO_9945
    extension Linux.Kernel.IO.Uring.Submission.Queue {
        @frozen public struct Mask: Equatable {
            @usableFromInline
            let rawValue: UInt32

            @inlinable
            package init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Mask {
        @inlinable
        package func slot(for counter: UInt32) -> Int {
            Int(counter & rawValue)
        }
    }

    extension Linux.Kernel.IO.Uring.Submission.Queue.Mask: Swift.Hashable {}
#endif
