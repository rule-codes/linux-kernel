import Path
import Testing

@testable import Linux_Kernel_Process

enum `Linux.Pressure Tests` {}

extension `Linux.Pressure Tests` {
    @Suite
    struct Test {}
}

extension `Linux.Pressure Tests`.Test {
    @Test func `the ten second averages of some and full are read`() throws {
        let pressure = try Linux.Pressure(
            parsing: """
                some avg10=12.50 avg60=3.10 avg300=0.80 total=123456
                full avg10=4.25 avg60=1.00 avg300=0.20 total=65432

                """
        )
        #expect(pressure == Linux.Pressure(some: 12.5, full: 4.25))
    }

    @Test func `a pressure without its full line has no full share`() throws {
        #expect(try Linux.Pressure(parsing: "some avg10=0.00 avg60=0.00 avg300=0.00 total=0\n").full == nil)
    }

    @Test func `a pressure without its some line is malformed`() {
        #expect(throws: Linux.Process.Error.malformed(line: 1)) {
            try Linux.Pressure(parsing: "full avg10=1.00 avg60=0.00 avg300=0.00 total=0\n")
        }
    }
}

#if os(Linux)
    import Glibc

    extension `Linux.Pressure Tests`.Test {
        @Test(arguments: [Linux.Pressure.Resource.memory, .cpu, .io])
        func `the machine's pressure is read, or absent where the kernel does not measure it`(
            resource: Linux.Pressure.Resource
        ) throws {
            let isMeasured = unsafe access("/proc/pressure/\(resource.rawValue)", R_OK) == 0
            let pressure = try Linux.Pressure(of: resource)
            #expect((pressure != nil) == isMeasured)
            if let pressure { #expect((0...100).contains(pressure.some)) }
        }
    }
#endif

extension `Linux.Pressure Tests`.Test {
    @Test func `an empty line, a line of another kind and another field are passed over`() throws {
        let pressure = try Linux.Pressure(parsing: "\nother avg10=9.00\nsome avg300=7.00 avg10=1.50 avg60=2.00\n")
        #expect(pressure == Linux.Pressure(some: 1.5, full: nil))
    }

    @Test(arguments: ["some avg60=1.00\n", "some avg10=x avg10=1.00\n", "some\n"])
    func `a line without a number for ten seconds is malformed`(line: Swift::String) {
        #expect(throws: Linux.Process.Error.malformed(line: 2)) {
            try Linux.Pressure(parsing: "full avg10=1.00\n" + line)
        }
    }
}

#if os(Linux)
    extension `Linux.Pressure Tests`.Test {
        @Test func `a file that is not there gives no pressure, and one that cannot be read throws`() throws {
            let missing: Path = "/nowhere/pressure"
            let directory: Path = "/"
            #expect(try Linux.Pressure(at: missing.view) == nil)
            #expect(throws: Linux.Process.Error.platform(Error::Error(code: .EISDIR))) { try Linux.Pressure(at: directory.view) }
        }
    }
#endif
