#if os(Linux)

    public import ISO_9945
    extension Linux.Kernel.IO.Uring {

        @frozen public enum Personality {}
    }

    extension Linux.Kernel.IO.Uring.Personality {

        public typealias ID = Tagged<Linux.Kernel.IO.Uring.Personality, UInt16>
    }

    extension Tagged where Tag == Linux.Kernel.IO.Uring.Personality, Underlying == UInt16 {

        public static var none: Self { Self(_unchecked: 0) }
    }

#endif
