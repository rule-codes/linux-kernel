#if os(Linux)

    public import ISO_9945
    public import ISO_9945_Kernel_File

    extension ISO.`9945`.Kernel.File.Flush {

        @inlinable
        public static func data(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Self.Error) {
            var failure: Self.Error?
            repeat {
                do throws(Self.Error) {
                    try Self.fdatasync(descriptor)
                    failure = nil
                } catch {
                    failure = error
                }
            } while failure?.code.isInterrupted == true
            if let failure { throw failure }
        }
    }

#endif
