#if os(Linux)
    import Cardinal
    @_spi(Syscall) import Linux_Kernel
    import Testing

    #if canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    extension Linux.Kernel.Timer.Descriptor {
        @Suite struct Test {
            @Suite struct Unit {}
        }
    }

    extension Linux.Kernel.Timer.Descriptor.Test.Unit {

        static func boottime(after milliseconds: Int64) -> Linux.Kernel.Time.Specification {
            var now = timespec()
            unsafe clock_gettime(CLOCK_BOOTTIME, &now)
            let total = Int64(now.tv_nsec) + milliseconds * 1_000_000
            return Linux.Kernel.Time.Specification(
                seconds: Int64(now.tv_sec) + total / 1_000_000_000,
                nanoseconds: total % 1_000_000_000
            )
        }

        static func readable(
            _ timer: borrowing Linux.Kernel.Timer.Descriptor,
            within timeout: Duration
        ) throws(Linux.Kernel.Event.Poll.Error) -> Bool {
            let poll = try Linux.Kernel.Event.Poll()
            try poll.add(fd: timer.descriptor, event: Linux.Kernel.Event.Poll.Event(events: [.in]))
            var events = [Linux.Kernel.Event.Poll.Event](repeating: .init(), count: 1)
            while true {
                do throws(Linux.Kernel.Event.Poll.Error) {
                    return try poll.poll(events: &events, timeout: timeout) == 1
                } catch .interrupted {
                    continue
                }
            }
        }

        @Test func `a timer on the boot-time clock expires at its absolute time`() throws {
            let timer = try Linux.Kernel.Timer.Descriptor.create(clock: .boottime)
            try timer.arm(at: Self.boottime(after: 20))
            #expect(try Self.readable(timer, within: .seconds(5)))
        }

        @Test func `arming again moves the timer`() throws {
            let timer = try Linux.Kernel.Timer.Descriptor.create(clock: .boottime)
            try timer.arm(at: Self.boottime(after: 20))
            try timer.arm(at: Self.boottime(after: 60_000))
            #expect(try !Self.readable(timer, within: .milliseconds(200)))
        }

        @Test func `a disarmed timer does not expire`() throws {
            let timer = try Linux.Kernel.Timer.Descriptor.create(clock: .boottime)
            try timer.arm(at: Self.boottime(after: 20))
            try timer.disarm()
            #expect(try !Self.readable(timer, within: .milliseconds(200)))
        }

        @Test func `an absolute time in the past expires at once`() throws {
            let timer = try Linux.Kernel.Timer.Descriptor.create(clock: .boottime)
            try timer.arm(at: Linux.Kernel.Time.Specification(seconds: 0, nanoseconds: 1))
            #expect(try Self.readable(timer, within: .seconds(5)))
        }
    }
#endif
