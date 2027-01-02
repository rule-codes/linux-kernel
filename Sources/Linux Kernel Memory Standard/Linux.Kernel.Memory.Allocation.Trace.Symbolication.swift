internal import Cardinal
public import Linux_Kernel
internal import Path
internal import String
internal import TIS_ELF

#if os(Linux)
    internal import ISO_9945_C_Library
    import Linux_Kernel_Memory_Shims
#endif

extension Linux.Kernel.Memory.Allocation.Trace {

    public static func frames(_ addresses: some Swift.Sequence<UInt>) -> [UInt: Frame] {
        unrecorded { names(addresses) }
    }

    private static func names(_ addresses: some Swift.Sequence<UInt>) -> [UInt: Frame] {
        var frames: [UInt: Frame] = [:]
        #if os(Linux)
            var modules: [Path: Module] = [:]
            for address in addresses where frames[address] == nil {
                var module: UnsafePointer<CChar>?
                var file: UnsafePointer<CChar>?
                var symbol: UnsafePointer<CChar>?
                var base: UInt = 0
                var symbolAddress: UInt = 0
                let found = unsafe allocation_trace_locate(address, &module, &file, &base, &symbol, &symbolAddress)
                guard found != 0, let module = unsafe module, let file = unsafe file else { continue }
                let path = unsafe Path(copying: Path.Borrowed(UnsafeRawPointer(file).assumingMemoryBound(to: Path.Char.self)))
                let table = modules[path] ?? Module(reading: path)
                modules[path] = table
                let call = address &- 1
                let line = table.line(at: call, loadedAt: base)
                let function: (name: Swift::String, start: UInt)? =
                    if let symbol = unsafe symbol {
                        (unsafe Swift::String(cString: symbol), symbolAddress)
                    } else {
                        table.function(at: call, loadedAt: base)
                    }
                frames[address] = Frame(
                    module: unsafe Swift::String(cString: module),
                    symbol: function?.name,
                    offset: Cardinal(address &- (function?.start ?? base)),
                    file: line?.file,
                    line: line.map { Cardinal($0.number) }
                )
            }
        #endif
        return frames
    }
}

#if os(Linux)
    extension Linux.Kernel.Memory.Allocation.Trace {

        struct Module {

            let functions: [TIS.ELF.Symbol]

            let relative: Bool

            let lines: [Line]

            init(reading path: Path) {
                let file: TIS.ELF.File
                do throws(TIS.ELF.Error) {
                    file = try TIS.ELF.File(Self.bytes(of: path))
                } catch {
                    self.functions = []
                    self.relative = true
                    self.lines = []
                    return
                }
                self.functions = file.symbols
                    .filter { $0.isFunction && $0.isDefined && $0.size > 0 }
                    .sorted { $0.value < $1.value }
                self.relative = file.type != 2
                self.lines = Line.all(in: file)
            }
        }
    }

    extension Linux.Kernel.Memory.Allocation.Trace.Module {

        func function(at address: UInt, loadedAt base: UInt) -> (name: Swift::String, start: UInt)? {
            let bias = relative ? base : 0
            let value = UInt64(address &- bias)
            guard let symbol = functions.last(startingBy: value, \.value), value &- symbol.value < symbol.size else { return nil }
            return (symbol.name, UInt(symbol.value) &+ bias)
        }

        func line(at address: UInt, loadedAt base: UInt) -> (file: Path, number: UInt)? {
            let value = UInt64(address &- (relative ? base : 0))
            guard let line = lines.last(startingBy: value, \.start), value < line.end, line.number > 0 else { return nil }
            return (line.file, line.number)
        }

        private static func bytes(of path: Path) -> [UInt8] {
            guard let stream = unsafe fopen(path.string, "rb") else { return [] }
            defer { _ = unsafe fclose(stream) }
            var bytes: [UInt8] = []
            var block = [UInt8](repeating: 0, count: 65_536)
            while true {
                let read = block.withUnsafeMutableBytes { unsafe fread($0.baseAddress, 1, $0.count, stream) }
                guard read > 0 else { return bytes }
                bytes += block.prefix(read)
            }
        }
    }
#endif
