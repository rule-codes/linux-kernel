#if os(Linux) && !DEBUG
    import Benchmark
    import Linux_Kernel_Control_Group
    import Testing

    extension Allocations {

        // CEILING: A quota is two durations and holds no storage. The reading call reads the control group files of its machine, so the parsing of a fixed one is counted for it.
        @Test
        func `Linux.Control.Group.CPU.Quota.init(of:) allocates nothing for its quota`() {
            Self.record("Linux.Control.Group.CPU.Quota.init(of:)", expected: 0) {
                do throws(Linux.Process.Error) {
                    Benchmark.consume(try Linux.Control.Group.CPU.Quota(maximum: "200000 100000\n"))
                } catch {}
            }
        }

        // CEILING: The set of one processor is one allocation. The reading call reads the control group files of its machine, so the parsing of a fixed one is counted for it.
        @Test
        func `Linux.Control.Group.CPU.Set.init(of:) allocates what its set holds`() {
            Self.record("Linux.Control.Group.CPU.Set.init(of:)", expected: 1) {
                do throws(Linux.Process.Error) {
                    Benchmark.consume(try Linux.Control.Group.CPU.Set(parsing: "0\n"))
                } catch {}
            }
        }
    }
#endif
