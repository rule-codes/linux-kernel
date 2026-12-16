import Linux_Kernel_Process
import Testing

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
