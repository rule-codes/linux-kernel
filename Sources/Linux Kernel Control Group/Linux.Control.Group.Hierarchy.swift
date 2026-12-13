extension Linux.Control.Group {

    package struct Hierarchy: Sendable, Hashable {
        package var isUnified: Bool

        package var directories: [Swift::String]

        package init(isUnified: Bool, directories: [Swift::String]) {
            self.isUnified = isUnified
            self.directories = directories
        }
    }
}

extension Linux.Control.Group.Hierarchy {

    package init?(
        controller: Swift::String,
        memberships: [Linux.Control.Group.Membership],
        mounts: [Linux.Control.Group.Mount]
    ) {
        if let membership = memberships.first(where: { $0.controllers.contains(controller) }),
            let mount = mounts.first(where: { !$0.isUnified && $0.controllers.contains(controller) })
        {
            self.init(membership: membership, mount: mount)
        } else if let membership = memberships.first(where: \.isUnified),
            let mount = mounts.first(where: \.isUnified)
        {
            self.init(membership: membership, mount: mount)
        } else {
            return nil
        }
    }

    private init(membership: Linux.Control.Group.Membership, mount: Linux.Control.Group.Mount) {
        let relative: Substring =
            if mount.root == "/" {
                membership.path[...]
            } else if membership.path.hasPrefix(mount.root + "/") {
                membership.path.dropFirst(mount.root.count)
            } else {
                ""
            }
        var names = relative.split(separator: "/")
        if names.contains("..") { names = [] }
        let point = mount.point == "/" ? "" : mount.point
        var directories: [Swift::String] = []
        directories.reserveCapacity(names.count + 1)
        for depth in (0...names.count).reversed() {
            directories.append(point + names[..<depth].map { "/" + $0 }.joined())
        }
        self.init(isUnified: mount.isUnified, directories: directories)
    }
}

#if os(Linux)

    extension Linux.Control.Group.Hierarchy {

        package init?(
            of process: ISO.`9945`.Kernel.Process.ID,
            controller: Swift::String
        ) throws(Linux.Process.Error) {
            let memberships = try Linux.Control.Group.Membership.all(
                parsing: try Linux.Process.text(at: "/proc/\(process.rawValue)/cgroup")
            )
            let mounts = Linux.Control.Group.Mount.all(
                parsing: try Linux.Process.text(at: "/proc/self/mountinfo")
            )
            self.init(controller: controller, memberships: memberships, mounts: mounts)
        }
    }

#endif
