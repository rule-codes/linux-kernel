#if os(Linux)

    public import ISO_9945
    import Error

    #if canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.Event.Poll {

        @safe
        // swift-linter:disable:next unchecked sendable without reason
        // REASON: `epoll_event` is a value copied whole; its `epoll_data_t` union carries a pointer that this type
        // stores as an opaque token for the caller and never dereferences.
        // swift-linter:disable:next unfrozen public type
        // REASON: its stored `epoll_event` comes from an internal import, which a frozen struct cannot name.
        public struct Event: @unchecked Sendable {

            internal var cValue: epoll_event

            public init(events: Events = [], data: Linux.Kernel.Event.Poll.Data = .zero) {
                unsafe self.cValue = unsafe epoll_event()
                unsafe self.cValue.events = events.rawValue
                unsafe self.cValue.data.u64 = data.underlying
            }
        }
    }

    extension Linux.Kernel.Event.Poll.Event {

        public var events: Linux.Kernel.Event.Poll.Events {
            get { unsafe Linux.Kernel.Event.Poll.Events(rawValue: cValue.events) }
            set { unsafe cValue.events = .init(newValue) }
        }

        public var data: Linux.Kernel.Event.Poll.Data {
            get { unsafe Linux.Kernel.Event.Poll.Data(_unchecked: cValue.data.u64) }
            set { unsafe cValue.data.u64 = newValue.underlying }
        }
    }

    extension Linux.Kernel.Event.Poll.Event {

        internal init(_ cEvent: epoll_event) {
            unsafe self.cValue = unsafe cEvent
        }
    }

    extension Linux.Kernel.Event.Poll.Event: Equatable {
        public static func == (lhs: Self, rhs: Self) -> Bool {
            unsafe lhs.cValue.events == rhs.cValue.events && lhs.cValue.data.u64 == rhs.cValue.data.u64
        }
    }

    extension Linux.Kernel.Event.Poll.Event: Hashable {
        public func hash(into hasher: inout Hasher) {
            unsafe hasher.combine(cValue.events)
            unsafe hasher.combine(cValue.data.u64)
        }
    }

#endif
