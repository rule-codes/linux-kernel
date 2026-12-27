# linux-kernel

Use this package when you need what only Linux offers beyond POSIX: eventfd, epoll, io_uring, signalfd, timerfd and pidfd, reflink clones and copy_file_range, renameat2, statx, openat2, extended attributes, getrandom, thread affinity, and reading CPU and memory topology from sysfs.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/linux-kernel", branch: "main")`
- `.product(name: "Linux Kernel", package: "linux-kernel")`
- `.product(name: "Linux Kernel Control Group", package: "linux-kernel")`
- `.product(name: "Linux Kernel Loader", package: "linux-kernel")`, which needs `traits: ["Loader"]` on the `.package` line
- `.product(name: "Linux Kernel Memory Standard", package: "linux-kernel")`
- `.product(name: "Linux Kernel Process", package: "linux-kernel")`
- `.product(name: "Linux Kernel Thread", package: "linux-kernel")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Linux Kernel` (library)
- `Linux Kernel Control Group` (library)
- `Linux Kernel Loader` (library)
- `Linux Kernel Memory Standard` (library)
- `Linux Kernel Process` (library)
- `Linux Kernel Thread` (library)

## Traits

- `Loader`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Linux_Kernel

- `Linux.Kernel` (enum)
- `Linux.Kernel.Copy` (enum)
- `Linux.Kernel.Copy.Clone` (enum)
- `Linux.Kernel.Copy.Range` (enum)
- `Linux.Kernel.Descriptor` (enum)
- `Linux.Kernel.Descriptor.Duplicate` (enum)
- `Linux.Kernel.Descriptor.Duplicate.Options` (struct)
- `Linux.Kernel.Event` (enum)
- `Linux.Kernel.Event.Counter` (struct)
- `Linux.Kernel.Event.Descriptor` (struct)
- `Linux.Kernel.Event.Descriptor.Error` (enum)
- `Linux.Kernel.Event.Descriptor.Flags` (struct)
- `Linux.Kernel.Event.Interest` (struct)
- `Linux.Kernel.Event.Poll` (struct)
- `Linux.Kernel.Event.Poll.Create` (enum)
- `Linux.Kernel.Event.Poll.Create.Options` (struct)
- `Linux.Kernel.Event.Poll.Data` (typealias)
- `Linux.Kernel.Event.Poll.Error` (enum)
- `Linux.Kernel.Event.Poll.Event` (struct)
- `Linux.Kernel.Event.Poll.Events` (struct)
- `Linux.Kernel.Event.Poll.Operation` (struct)
- `Linux.Kernel.File` (enum)
- `Linux.Kernel.File.Attributes` (enum)
- `Linux.Kernel.File.Attributes.Extended` (enum)
- `Linux.Kernel.File.Attributes.Extended.Error` (struct)
- `Linux.Kernel.File.Attributes.Extended.Resolution` (enum)
- `Linux.Kernel.File.Clone` (enum)
- `Linux.Kernel.File.Clone.Capability` (enum)
- `Linux.Kernel.File.Clone.CopyRange` (enum)
- `Linux.Kernel.File.Clone.Error` (enum)
- `Linux.Kernel.File.Clone.Error.Operation` (enum)
- `Linux.Kernel.File.Clone.Error.Syscall` (enum)
- `Linux.Kernel.File.Clone.Ficlone` (enum)
- `Linux.Kernel.File.Clone.Metadata` (enum)
- `Linux.Kernel.File.Open` (enum)
- `Linux.Kernel.File.Open.How` (struct)
- `Linux.Kernel.File.Open.Resolve` (struct)
- `Linux.Kernel.File.Rename` (enum)
- `Linux.Kernel.File.Rename.Options` (struct)
- `Linux.Kernel.File.Statx` (struct)
- `Linux.Kernel.File.Statx.Attributes` (struct)
- `Linux.Kernel.File.Statx.Error` (struct)
- `Linux.Kernel.File.Statx.Mask` (struct)
- `Linux.Kernel.File.Statx.Timestamp` (struct)
- `Linux.Kernel.File.Sync` (struct)
- `Linux.Kernel.File.Sync.Range` (struct)
- `Linux.Kernel.File.Sync.Range.Options` (struct)
- `Linux.Kernel.File.System` (enum)
- `Linux.Kernel.Futex` (struct)
- `Linux.Kernel.Futex.Options` (struct)
- `Linux.Kernel.Futex.Wait` (struct)
- `Linux.Kernel.Futex.Wait.Entry` (struct)
- `Linux.Kernel.IO` (enum)
- `Linux.Kernel.IO.Priority` (struct)
- `Linux.Kernel.IO.Uring` (struct)
- `Linux.Kernel.IO.Uring.Accept` (enum)
- `Linux.Kernel.IO.Uring.Accept.Options` (struct)
- `Linux.Kernel.IO.Uring.Buffer` (enum)
- `Linux.Kernel.IO.Uring.Buffer.Group` (struct)
- `Linux.Kernel.IO.Uring.Buffer.Index` (struct)
- `Linux.Kernel.IO.Uring.Buffer.Ring` (struct)
- `Linux.Kernel.IO.Uring.Buffer.Ring.Count` (struct)
- `Linux.Kernel.IO.Uring.Buffer.Ring.Entry` (struct)
- `Linux.Kernel.IO.Uring.Buffer.Ring.Options` (struct)
- `Linux.Kernel.IO.Uring.Buffer.Ring.Registration` (struct)
- `Linux.Kernel.IO.Uring.Cancel` (struct)
- `Linux.Kernel.IO.Uring.Clock` (enum)
- `Linux.Kernel.IO.Uring.Completion` (enum)
- `Linux.Kernel.IO.Uring.Completion.Count` (typealias)
- `Linux.Kernel.IO.Uring.Completion.Queue` (enum)
- `Linux.Kernel.IO.Uring.Completion.Queue.Entry` (struct)
- `Linux.Kernel.IO.Uring.Completion.Queue.Entry.Buffer` (struct)
- `Linux.Kernel.IO.Uring.Completion.Queue.Entry.Bytes` (struct)
- `Linux.Kernel.IO.Uring.Completion.Queue.Entry.Options` (struct)
- `Linux.Kernel.IO.Uring.Completion.Queue.Mask` (struct)
- `Linux.Kernel.IO.Uring.Completion.Queue.Offsets` (struct)
- `Linux.Kernel.IO.Uring.Delivery` (enum)
- `Linux.Kernel.IO.Uring.Enter` (enum)
- `Linux.Kernel.IO.Uring.Enter.Options` (struct)
- `Linux.Kernel.IO.Uring.Epoll` (struct)
- `Linux.Kernel.IO.Uring.Error` (enum)
- `Linux.Kernel.IO.Uring.File` (struct)
- `Linux.Kernel.IO.Uring.File.Allocate` (enum)
- `Linux.Kernel.IO.Uring.File.Count` (typealias)
- `Linux.Kernel.IO.Uring.File.Xattr` (enum)
- `Linux.Kernel.IO.Uring.File.Xattr.Disposition` (enum)
- `Linux.Kernel.IO.Uring.Fixed` (struct)
- `Linux.Kernel.IO.Uring.Fixed.Install` (struct)
- `Linux.Kernel.IO.Uring.Fixed.Install.Options` (struct)
- `Linux.Kernel.IO.Uring.Futex` (struct)
- `Linux.Kernel.IO.Uring.Length` (typealias)
- `Linux.Kernel.IO.Uring.Memory` (struct)
- `Linux.Kernel.IO.Uring.Message` (struct)
- `Linux.Kernel.IO.Uring.Message.Kind` (enum)
- `Linux.Kernel.IO.Uring.Message.Options` (struct)
- `Linux.Kernel.IO.Uring.Mmap` (enum)
- `Linux.Kernel.IO.Uring.Mmap.Offset` (enum)
- `Linux.Kernel.IO.Uring.Offset` (typealias)
- `Linux.Kernel.IO.Uring.Opcode` (struct)
- `Linux.Kernel.IO.Uring.Opcode.Ring` (struct)
- `Linux.Kernel.IO.Uring.Operation` (enum)
- `Linux.Kernel.IO.Uring.Operation.Data` (typealias)
- `Linux.Kernel.IO.Uring.Params` (struct)
- `Linux.Kernel.IO.Uring.Params.Features` (struct)
- `Linux.Kernel.IO.Uring.Params.Submission` (struct)
- `Linux.Kernel.IO.Uring.Params.Submission.Thread` (struct)
- `Linux.Kernel.IO.Uring.Personality` (enum)
- `Linux.Kernel.IO.Uring.Personality.ID` (typealias)
- `Linux.Kernel.IO.Uring.Pipe` (struct)
- `Linux.Kernel.IO.Uring.Poll` (struct)
- `Linux.Kernel.IO.Uring.Poll.Options` (struct)
- `Linux.Kernel.IO.Uring.Poll.Trigger` (enum)
- `Linux.Kernel.IO.Uring.Read` (struct)
- `Linux.Kernel.IO.Uring.Read.Vectored` (struct)
- `Linux.Kernel.IO.Uring.Register` (enum)
- `Linux.Kernel.IO.Uring.Register.Buffers` (struct)
- `Linux.Kernel.IO.Uring.Register.Buffers.Provided` (struct)
- `Linux.Kernel.IO.Uring.Register.Cancel` (struct)
- `Linux.Kernel.IO.Uring.Register.Clock` (struct)
- `Linux.Kernel.IO.Uring.Register.Eventfd` (struct)
- `Linux.Kernel.IO.Uring.Register.Files` (struct)
- `Linux.Kernel.IO.Uring.Register.Files.Alloc` (struct)
- `Linux.Kernel.IO.Uring.Register.NAPI` (struct)
- `Linux.Kernel.IO.Uring.Register.Opcode` (struct)
- `Linux.Kernel.IO.Uring.Register.Personality` (struct)
- `Linux.Kernel.IO.Uring.Register.Probe` (struct)
- `Linux.Kernel.IO.Uring.Register.Resource` (struct)
- `Linux.Kernel.IO.Uring.Register.Restriction` (struct)
- `Linux.Kernel.IO.Uring.Register.Rings` (struct)
- `Linux.Kernel.IO.Uring.Register.Rings.Descriptor` (struct)
- `Linux.Kernel.IO.Uring.Register.Worker` (struct)
- `Linux.Kernel.IO.Uring.Register.Worker.Affinity` (struct)
- `Linux.Kernel.IO.Uring.Register.Worker.Kind` (enum)
- `Linux.Kernel.IO.Uring.Restriction` (enum)
- `Linux.Kernel.IO.Uring.Restriction.Kind` (enum)
- `Linux.Kernel.IO.Uring.Send` (struct)
- `Linux.Kernel.IO.Uring.Send.Zero` (struct)
- `Linux.Kernel.IO.Uring.Setup` (enum)
- `Linux.Kernel.IO.Uring.Setup.Options` (struct)
- `Linux.Kernel.IO.Uring.Slot` (struct)
- `Linux.Kernel.IO.Uring.Socket` (struct)
- `Linux.Kernel.IO.Uring.Socket.Message` (struct)
- `Linux.Kernel.IO.Uring.Socket.Transfer` (struct)
- `Linux.Kernel.IO.Uring.Socket.Transfer.Options` (struct)
- `Linux.Kernel.IO.Uring.Space` (enum)
- `Linux.Kernel.IO.Uring.Submission` (enum)
- `Linux.Kernel.IO.Uring.Submission.Count` (typealias)
- `Linux.Kernel.IO.Uring.Submission.Queue` (enum)
- `Linux.Kernel.IO.Uring.Submission.Queue.Entry` (struct)
- `Linux.Kernel.IO.Uring.Submission.Queue.Entry.Options` (struct)
- `Linux.Kernel.IO.Uring.Submission.Queue.Mask` (struct)
- `Linux.Kernel.IO.Uring.Submission.Queue.Offsets` (struct)
- `Linux.Kernel.IO.Uring.Sync` (struct)
- `Linux.Kernel.IO.Uring.Sync.File` (struct)
- `Linux.Kernel.IO.Uring.Sync.Scope` (enum)
- `Linux.Kernel.IO.Uring.Target` (enum)
- `Linux.Kernel.IO.Uring.Timeout` (struct)
- `Linux.Kernel.IO.Uring.Timeout.Options` (struct)
- `Linux.Kernel.IO.Uring.Wait` (struct)
- `Linux.Kernel.IO.Uring.Wait.Options` (struct)
- `Linux.Kernel.IO.Uring.Wakeup` (enum)
- `Linux.Kernel.IO.Uring.Wakeup.Error` (enum)
- `Linux.Kernel.IO.Uring.Wakeup.Result` (struct)
- `Linux.Kernel.IO.Uring.Write` (struct)
- `Linux.Kernel.IO.Uring.Write.Vectored` (struct)
- `Linux.Kernel.IO.Uring.Xattr` (struct)
- `Linux.Kernel.Inotify` (enum)
- `Linux.Kernel.Inotify.Cookie` (struct)
- `Linux.Kernel.Inotify.Error` (enum)
- `Linux.Kernel.Inotify.Event` (struct)
- `Linux.Kernel.Inotify.Mask` (struct)
- `Linux.Kernel.Inotify.Options` (struct)
- `Linux.Kernel.Inotify.Watch` (struct)
- `Linux.Kernel.Pipe` (enum)
- `Linux.Kernel.Pipe.Options` (struct)
- `Linux.Kernel.Pipe.Splice` (struct)
- `Linux.Kernel.Pipe.Splice.Options` (struct)
- `Linux.Kernel.Process` (enum)
- `Linux.Kernel.Process.Descriptor` (struct)
- `Linux.Kernel.Process.Descriptor.Error` (enum)
- `Linux.Kernel.Random` (enum)
- `Linux.Kernel.Random.Error` (enum)
- `Linux.Kernel.Signal` (enum)
- `Linux.Kernel.Signal.Descriptor` (struct)
- `Linux.Kernel.Signal.Descriptor.Error` (enum)
- `Linux.Kernel.Socket` (enum)
- `Linux.Kernel.Socket.Batch` (struct)
- `Linux.Kernel.Socket.Batch.Error` (enum)
- `Linux.Kernel.Socket.Protocol` (struct)
- `Linux.Kernel.Socket.Send` (enum)
- `Linux.Kernel.Socket.Shutdown` (enum)
- `Linux.Kernel.Socket.Shutdown.Mode` (struct)
- `Linux.Kernel.Socket.Virtual` (enum)
- `Linux.Kernel.Socket.Virtual.Address` (struct)
- `Linux.Kernel.Socket.Virtual.Context` (struct)
- `Linux.Kernel.Socket.Virtual.Port` (struct)
- `Linux.Kernel.Thread` (enum)
- `Linux.Kernel.Thread.Affinity` (enum)
- `Linux.Kernel.Thread.Affinity.Error` (enum)
- `Linux.Kernel.Thread.ID` (struct)
- `Linux.Kernel.Thread.Name` (struct)
- `Linux.Kernel.Thread.Name.Error` (enum)
- `Linux.Kernel.Time` (enum)
- `Linux.Kernel.Time.Specification` (struct)
- `Linux.Kernel.Timer` (enum)
- `Linux.Kernel.Timer.Clock` (enum)
- `Linux.Kernel.Timer.Descriptor` (struct)
- `Linux.Kernel.Timer.Descriptor.Error` (enum)

### Linux_Kernel_Control_Group

- `Linux.Control` (enum)
- `Linux.Control.Group` (enum)
- `Linux.Control.Group.CPU` (enum)
- `Linux.Control.Group.CPU.Quota` (struct)
- `Linux.Control.Group.CPU.Set` (struct)

### Linux_Kernel_Loader

- `Linux.Loader` (enum)
- `Linux.Loader.Section` (enum)

### Linux_Kernel_Memory_Standard

- `Linux.Memory` (enum)
- `Linux.Memory.Allocation` (enum)
- `Linux.Memory.Allocation.Count` (struct)
- `Linux.Memory.Allocation.Statistics` (struct)
- `Linux.Memory.Allocation.Trace` (struct)
- `Linux.Memory.Allocation.Trace.Call` (struct)
- `Linux.Memory.Allocation.Trace.Frame` (struct)

### Linux_Kernel_Process

- `Linux.Mount` (struct)
- `Linux.Mount.Table` (struct)
- `Linux.Pressure` (struct)
- `Linux.Pressure.Resource` (enum)
- `Linux.Process` (enum)
- `Linux.Process.Descriptors` (struct)
- `Linux.Process.Error` (enum)
- `Linux.Process.Map` (struct)
- `Linux.Process.Mapping` (struct)
- `Linux.Process.Mapping.Backing` (enum)
- `Linux.Process.Mapping.Backing.Region` (enum)
- `Linux.Process.Mapping.Device` (struct)
- `Linux.Process.Mapping.Permissions` (struct)
- `Linux.Process.Status` (struct)
- `Linux.Process.Transfer` (struct)
- `Linux.Process.Transfer.Bytes` (struct)

### Linux_Kernel_Thread

- `Linux.Thread` (enum)
- `Linux.Thread.Stack` (enum)
- `Linux.Thread.Stack.Layout` (struct)
- `Linux.Thread.Stack.Use` (struct)
