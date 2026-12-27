import Path

extension Linux.Control.Group.CPU {

    @frozen public struct Quota: Hashable {
        public var runtime: Swift::Duration

        public var period: Swift::Duration

        public init(runtime: Swift::Duration, period: Swift::Duration) {
            self.runtime = runtime
            self.period = period
        }
    }
}

extension Linux.Control.Group.CPU.Quota {

    public init?(maximum text: some StringProtocol) throws(Linux.Process.Error) {
        var rest = text.drop(while: \.isWhitespace)
        let limit = rest.prefix { !$0.isWhitespace }
        rest = rest.dropFirst(limit.count).drop(while: \.isWhitespace)
        let length = rest.prefix { !$0.isWhitespace }
        guard rest.dropFirst(length.count).allSatisfy(\.isWhitespace),
            let period = Linux.Control.Group.microseconds(length), period > 0
        else {
            throw .malformed(line: 1)
        }
        if limit == "max" { return nil }
        guard let runtime = Linux.Control.Group.microseconds(limit), runtime > 0 else {
            throw .malformed(line: 1)
        }
        self.init(runtime: .microseconds(runtime), period: .microseconds(period))
    }

    public init?(
        quota: some StringProtocol,
        period: some StringProtocol
    ) throws(Linux.Process.Error) {
        guard let runtime = Linux.Control.Group.microseconds(quota), runtime != 0,
            let period = Linux.Control.Group.microseconds(period), period > 0
        else {
            throw .malformed(line: 1)
        }
        if runtime < 0 { return nil }
        self.init(runtime: .microseconds(runtime), period: .microseconds(period))
    }
}

#if os(Linux)

    extension Linux.Control.Group.CPU.Quota {

        public init?(of process: ISO.`9945`.Kernel.Process.ID) throws(Linux.Process.Error) {
            try self.init(in: try Linux.Control.Group.Hierarchy(of: process, controller: "cpu"))
        }

        internal init?(in hierarchy: Linux.Control.Group.Hierarchy?) throws(Linux.Process.Error) {
            guard let hierarchy else { return nil }
            var tightest: Self?
            for directory in hierarchy.directories {
                guard let quota = try Self(in: directory, isUnified: hierarchy.isUnified) else { continue }
                if let held = tightest, held.runtime / held.period <= quota.runtime / quota.period { continue }
                tightest = quota
            }
            guard let tightest else { return nil }
            self = tightest
        }

        private init?(in directory: Path, isUnified: Bool) throws(Linux.Process.Error) {
            if isUnified {
                guard let maximum = try Linux.Control.Group.text(at: directory, suffix: "/cpu.max") else { return nil }
                try self.init(maximum: maximum)
            } else {
                guard let quota = try Linux.Control.Group.text(at: directory, suffix: "/cpu.cfs_quota_us"),
                    let period = try Linux.Control.Group.text(at: directory, suffix: "/cpu.cfs_period_us")
                else { return nil }
                try self.init(quota: quota, period: period)
            }
        }
    }

    extension Linux.Control.Group {

        package static func text(
            at directory: Path,
            suffix: Swift::String
        ) throws(Linux.Process.Error) -> Swift::String? {
            let path: Path
            do throws(Path.Error) {
                path = try Path(validating: directory.string + suffix)
            } catch {
                return nil
            }
            return try text(at: path)
        }

        package static func text(at path: Path) throws(Linux.Process.Error) -> Swift::String? {
            do throws(Linux.Process.Error) {
                return try Linux.Process.text(at: path)
            } catch  where error == .missing {
                return nil
            }
        }
    }

#endif
