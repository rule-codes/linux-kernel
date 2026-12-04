#if os(Linux)
    import Testing

    import Error
    import Memory
    @testable import Linux_Kernel

    private typealias Kernel = Linux.Kernel

    extension Kernel.Event.Poll.Create.Options {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Kernel.Event.Poll.Create.Options.Test.Unit {
        @Test
        func `init with rawValue stores value`() {
            let flags = Kernel.Event.Poll.Create.Options(rawValue: 42)
            #expect(flags.rawValue == 42)
        }

        @Test
        func `none has rawValue of 0`() {
            #expect(Kernel.Event.Poll.Create.Options.none.rawValue == 0)
        }

        @Test
        func `cloexec has non-zero rawValue`() {
            #expect(Kernel.Event.Poll.Create.Options.cloexec.rawValue != 0)
        }

        @Test
        func `flags can be combined with union`() {
            let combined = Kernel.Event.Poll.Create.Options.cloexec.union(.none)
            #expect(combined.rawValue == Kernel.Event.Poll.Create.Options.cloexec.rawValue)
        }

        @Test
        func `rawValue roundtrip preserves value`() {
            let original: Int32 = 0x7FFF_FFFF
            let flags = Kernel.Event.Poll.Create.Options(rawValue: original)
            #expect(flags.rawValue == original)
        }
    }

    extension Kernel.Event.Poll.Create.Options.Test.Unit {
        @Test
        func `Create.Options is Sendable`() {
            let flags: any Sendable = Kernel.Event.Poll.Create.Options.cloexec
            #expect(flags is Kernel.Event.Poll.Create.Options)
        }

        @Test
        func `Create.Options is Equatable`() {
            let a = Kernel.Event.Poll.Create.Options.cloexec
            let b = Kernel.Event.Poll.Create.Options.cloexec
            let c = Kernel.Event.Poll.Create.Options.none
            #expect(a == b)
            #expect(a != c)
        }

        @Test
        func `Create.Options is Hashable`() {
            var set = Set<Kernel.Event.Poll.Create.Options>()
            set.insert(.cloexec)
            set.insert(.none)
            set.insert(.cloexec)
            #expect(set.count == 2)
        }
    }

    extension Kernel.Event.Poll.Create.Options.Test.EdgeCase {
        @Test
        func `combining same flag is idempotent`() {
            let combined: Kernel.Event.Poll.Create.Options = [.cloexec, .cloexec]
            #expect(combined == .cloexec)
        }

        @Test
        func `combining with none is identity`() {
            let combined = Kernel.Event.Poll.Create.Options.cloexec.union(.none)
            #expect(combined == .cloexec)
        }

        @Test
        func `none combined with none is none`() {
            let combined = Kernel.Event.Poll.Create.Options.none.union(.none)
            #expect(combined == .none)
        }
    }
#endif
