public import ISO_9945
public import Memory

extension Int32 {

    /// The access mode bits `open(2)` takes for an access mode.
    @usableFromInline
    internal init(_ access: ISO.`9945`.Kernel.File.Open.Access) {
        self = access.rawValue
    }

    /// The advice `madvise(2)` takes for a memory map advice.
    @usableFromInline
    internal init(_ advice: Memory.Map.Advice) {
        self = advice.rawValue
    }
}

#if os(Linux)

    extension Int32 {

        /// The flags `eventfd(2)` takes for a set of event descriptor flags.
        @usableFromInline
        internal init(_ flags: Linux.Kernel.Event.Descriptor.Flags) {
            self = flags.rawValue
        }
    }

#endif
