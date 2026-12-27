#if os(Linux) && !DEBUG
    import Benchmark
    import Linux_Kernel
    import Testing

    extension Allocations {

        // CEILING: The array of events is one allocation, and the name of its only event is one.
        @Test
        func `Linux.Kernel.Inotify.Event.decode(_:) allocates its events and their names`() {
            let bytes: [UInt8] = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 97, 98, 0, 0]
            Self.record("Linux.Kernel.Inotify.Event.decode(_:)", expected: 2) {
                do throws(Linux.Kernel.Inotify.Error) {
                    Benchmark.consume(try Linux.Kernel.Inotify.Event.decode(bytes.span))
                } catch {}
            }
        }
    }
#endif
