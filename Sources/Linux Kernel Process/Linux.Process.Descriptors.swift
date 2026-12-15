#if os(Linux)

    public import ISO_9945_Kernel_File
    internal import ISO_9945_Kernel_Directory

    extension Linux.Process {

        @frozen public struct Descriptors: Sendable, Hashable {
            public let count: Cardinal
        }
    }

    extension Linux.Process.Descriptors {

        public init(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            let stream: ISO.`9945`.Kernel.Directory.Stream
            do throws(Path.String.Error<ISO.`9945`.Kernel.Directory.Error>) {
                stream = try Path.scope("/proc/\(process.rawValue)/fd") {
                    (path: borrowing Path.Borrowed) throws(ISO.`9945`.Kernel.Directory.Error) in
                    try ISO.`9945`.Kernel.Directory.open(at: path)
                }
            } catch {
                throw .missing
            }
            defer { stream.close() }
            var count: UInt = 0
            while true {
                let entry: ISO.`9945`.Kernel.Directory.Entry?
                do throws(ISO.`9945`.Kernel.Directory.Error) {
                    entry = try stream.next()
                } catch {
                    throw .missing
                }
                guard let entry else { break }
                if !entry.isDotOrDotDot { count += 1 }
            }
            self.count = Cardinal(count)
        }
    }

#endif
