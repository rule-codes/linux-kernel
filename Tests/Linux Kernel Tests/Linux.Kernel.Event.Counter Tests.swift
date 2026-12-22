#if os(Linux)
    import Linux_Kernel
    import Testing

    extension Linux.Kernel.Event.Counter {
        @Suite struct Test {}
    }

    extension Linux.Kernel.Event.Counter.Test {
        typealias Counter = Linux.Kernel.Event.Counter

        @Test func `only a counter of nothing is zero`() {
            #expect(Counter.zero.isZero)
            #expect(!Counter.one.isZero)
            #expect(Counter(initval: 0) == .zero)
            #expect(Counter(1 as UInt64) == .one)
        }

        @Test func `counters are ordered by their value`() {
            #expect(Counter.zero < 7)
            #expect(!(Counter(initval: 7) < 7))
        }

        @Test func `a counter past 32 bits is clamped to them`() {
            #expect(UInt32(Counter(9 as UInt64)) == 9)
            #expect(UInt32(Counter(UInt64(UInt32.max) + 1)) == .max)
        }

        @Test func `a counter is described by its value`() {
            #expect(Counter(initval: 42).description == "42")
        }
    }
#endif
