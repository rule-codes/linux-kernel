#if os(Linux)

    internal import ISO_9945_Kernel_Environment

    extension Linux.Kernel.IO.Uring {

        public static var isSupported: Bool {
            _isSupported
        }

        private static let _isSupported: Bool = isSupported(unless: "IO_URING_DISABLED")

        internal static func isSupported(unless variable: String) -> Bool {
            let disabled = unsafe ISO.`9945`.Kernel.Environment.withValueBytes(variable) {
                span in
                span.count == 1 && span[0] == UInt8(ascii: "1")
            }
            if disabled == true { return false }

            var params = Params()
            do throws(Self.Error) {
                _ = try setup(entries: .one, params: &params)
                return true
            } catch {
                return false
            }
        }
    }

#endif
