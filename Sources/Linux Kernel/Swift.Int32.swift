public import ISO_9945
public import Memory

extension Int32 {

    @usableFromInline
    internal init(_ access: ISO.`9945`.Kernel.File.Open.Access) {
        self = access.rawValue
    }

    @usableFromInline
    internal init(_ advice: Memory.Map.Advice) {
        self = advice.rawValue
    }
}

#if os(Linux)

    extension Int32 {

        @usableFromInline
        internal init(_ flags: Linux.Kernel.Event.Descriptor.Flags) {
            self = flags.rawValue
        }
    }

#endif
