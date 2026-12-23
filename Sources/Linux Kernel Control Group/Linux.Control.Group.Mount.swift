extension Linux.Control.Group {

    package struct Mount: Sendable, Hashable {
        package var isUnified: Bool

        package var controllers: [Swift::String]

        package var root: Swift::String

        package var point: Swift::String

        package init(isUnified: Bool, controllers: [Swift::String], root: Swift::String, point: Swift::String) {
            self.isUnified = isUnified
            self.controllers = controllers
            self.root = root
            self.point = point
        }
    }
}

extension Linux.Control.Group.Mount {

    package init?(_ mount: Linux.Mount) {
        guard mount.kind == "cgroup" || mount.kind == "cgroup2" else { return nil }
        self.init(
            isUnified: mount.kind == "cgroup2",
            controllers: mount.superblock,
            root: mount.root.string,
            point: mount.point.string
        )
    }

    package init?(_ line: some StringProtocol) {
        guard let mount = Linux.Mount(line) else { return nil }
        self.init(mount)
    }

    package static func all(parsing text: some StringProtocol) -> [Self] {
        text.split(separator: "\n").compactMap { Self($0) }
    }
}
