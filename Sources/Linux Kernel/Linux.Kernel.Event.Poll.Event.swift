#if os(Linux)

    public import ISO_9945
    internal import ISO_9945_C_Library

    #if canImport(Linux_Kernel_Shims)
        internal import Linux_Kernel_Shims
    #endif

    extension Linux.Kernel.Event.Poll {

        @frozen public struct Event: Hashable, Sendable {

            public var events: Events

            public var data: Linux.Kernel.Event.Poll.Data

            public init(events: Events = [], data: Linux.Kernel.Event.Poll.Data = .zero) {
                self.events = events
                self.data = data
            }
        }
    }

    extension Linux.Kernel.Event.Poll.Event {

        internal init(_ cEvent: epoll_event) {
            unsafe self.init(
                events: Linux.Kernel.Event.Poll.Events(rawValue: cEvent.events),
                data: Linux.Kernel.Event.Poll.Data(_unchecked: cEvent.data.u64)
            )
        }

        internal var cValue: epoll_event {
            var event = unsafe epoll_event()
            unsafe event.events = .init(events)
            unsafe event.data.u64 = data.underlying
            return unsafe event
        }
    }

#endif
