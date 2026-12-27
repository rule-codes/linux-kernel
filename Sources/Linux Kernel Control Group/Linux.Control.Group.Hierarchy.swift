public import Path

extension Linux.Control.Group {

    package struct Hierarchy: Sendable, Hashable {
        package var isUnified: Bool

        package var directories: [Path]

        package init(isUnified: Bool, directories: [Path]) {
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
                membership.path.string.dropFirst(0)
            } else if membership.path.string.hasPrefix(mount.root + "/") {
                membership.path.string.dropFirst(mount.root.count)
            } else {
                ""
            }
        var names = relative.split(separator: "/")
        if names.contains("..") { names = [] }
        let point = mount.point == "/" ? "" : mount.point
        var directories: [Path] = []
        directories.reserveCapacity(names.count + 1)
        var rest = names[...]
        repeat {
            let directory = point + rest.map { "/" + $0 }.joined()
            do throws(Path.Error) {
                directories.append(try Path(validating: directory.isEmpty ? "/" : directory))
            } catch {
                continue
            }
        } while rest.popLast() != nil
        self.init(isUnified: mount.isUnified, directories: directories)
    }
}

#if os(Linux)

    extension Linux.Control.Group.Hierarchy {

        package init?(
            of process: ISO.`9945`.Kernel.Process.ID,
            controller: Swift::String
        ) throws(Linux.Process.Error) {
            let cgroup = Linux.Process.path("/proc/", Swift::String(Int32(process)), "/cgroup")
            let memberships = try unsafe Linux.Process.read(at: cgroup.view) { bytes throws(Linux.Process.Error) in
                try Linux.Control.Group.Membership.all(parsing: unsafe Swift::String(decoding: bytes, as: UTF8.self))
            }
            let mountinfo = Linux.Process.path("/proc/", "self", "/mountinfo")
            let mounts = try unsafe Linux.Process.read(at: mountinfo.view) { bytes in
                unsafe Linux.Control.Group.Mount.all(utf8: bytes)
            }
            self.init(controller: controller, memberships: memberships, mounts: mounts)
        }
    }

#endif
