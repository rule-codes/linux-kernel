import Linux_Kernel
import Random
import Testing

enum `Random Tests` {}

extension `Random Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `Random Tests`.Test.Unit {
    @Test func `entropyNotReady error exists`() {
        let error = Random.Error.entropyNotReady
        #expect(error == .entropyNotReady)
    }

    @Test func `systemError carries errno value`() {
        let error = Random.Error.systemError(22)
        if case .systemError(let code) = error {
            #expect(code == 22)
        } else {
            Issue.record("Expected .systemError case")
        }
    }

    @Test func `Error conforms to Swift Error`() {
        let error: any Swift.Error = Random.Error.entropyNotReady
        #expect(error is Random.Error)
    }

    @Test func `Error is Sendable`() {
        let error: any Sendable = Random.Error.entropyNotReady
        #expect(error is Random.Error)
    }

    @Test func `Error is Hashable`() {
        var set = Set<Random.Error>()
        set.insert(.entropyNotReady)
        set.insert(.systemError(1))
        set.insert(.systemError(2))
        set.insert(.entropyNotReady)
        #expect(set.count == 3)
    }

    @Test func `Error cases are distinct`() {
        let a = Random.Error.entropyNotReady
        let b = Random.Error.systemError(1)
        #expect(a != b)
    }
}

extension `Random Tests`.Test.`Edge Case` {
    @Test func `systemError with different codes are distinct`() {
        let a = Random.Error.systemError(1)
        let b = Random.Error.systemError(2)
        #expect(a != b)
    }

    @Test func `systemError with same code are equal`() {
        let a = Random.Error.systemError(42)
        let b = Random.Error.systemError(42)
        #expect(a == b)
    }
}

#if os(Linux)

    extension `Random Tests`.Test.Unit {
        @Test func `fill with non-empty buffer succeeds`() throws {
            var bytes = [UInt8](repeating: 0, count: 32)
            var bytesSpan = bytes.mutableSpan
            var bytesRaw = bytesSpan.mutableBytes
            try Random.fill(&bytesRaw)

            let allZero = bytes.allSatisfy { $0 == 0 }
            #expect(!allZero)
        }

        @Test func `fill with empty buffer returns immediately`() throws {
            var bytes = [UInt8]()
            var bytesSpan = bytes.mutableSpan
            var bytesRaw = bytesSpan.mutableBytes
            try Random.fill(&bytesRaw)
        }

        @Test func `fill produces different output on successive calls`() throws {
            var a = [UInt8](repeating: 0, count: 32)
            var b = [UInt8](repeating: 0, count: 32)
            var aSpan = a.mutableSpan
            var aRaw = aSpan.mutableBytes
            try Random.fill(&aRaw)
            var bSpan = b.mutableSpan
            var bRaw = bSpan.mutableBytes
            try Random.fill(&bRaw)
            #expect(a != b)
        }

        @Test func `fill single byte succeeds`() throws {
            var bytes = [UInt8](repeating: 0, count: 1)
            var bytesSpan = bytes.mutableSpan
            var bytesRaw = bytesSpan.mutableBytes
            try Random.fill(&bytesRaw)
        }

        @Test func `fill large buffer succeeds`() throws {
            var bytes = [UInt8](repeating: 0, count: 4096)
            var bytesSpan = bytes.mutableSpan
            var bytesRaw = bytesSpan.mutableBytes
            try Random.fill(&bytesRaw)
            let allZero = bytes.allSatisfy { $0 == 0 }
            #expect(!allZero)
        }
    }

#endif
