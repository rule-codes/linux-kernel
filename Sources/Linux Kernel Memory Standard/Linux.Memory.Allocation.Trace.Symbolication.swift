internal import Cardinal
public import Linux_Kernel
internal import TIS_ELF

#if os(Linux)
    internal import ISO_9945_C_Library
    import Linux_Kernel_Memory_Shims
#endif

extension Linux.Memory.Allocation.Trace {

    public static func frames(_ addresses: some Swift.Sequence<UInt>) -> [UInt: Frame] {
        unrecorded { names(addresses) }
    }

    private static func names(_ addresses: some Swift.Sequence<UInt>) -> [UInt: Frame] {
        var frames: [UInt: Frame] = [:]
        #if os(Linux)
            var modules: [String: Module] = [:]
            for address in addresses where frames[address] == nil {
                var module: UnsafePointer<CChar>?
                var file: UnsafePointer<CChar>?
                var symbol: UnsafePointer<CChar>?
                var base: UInt = 0
                var symbolAddress: UInt = 0
                let found = unsafe allocation_trace_locate(address, &module, &file, &base, &symbol, &symbolAddress)
                guard found != 0, let module = unsafe module, let file = unsafe file else { continue }
                let name = unsafe String(cString: module)
                if let symbol = unsafe symbol {
                    frames[address] = Frame(
                        module: name,
                        symbol: unsafe String(cString: symbol),
                        offset: Cardinal(address - symbolAddress)
                    )
                    continue
                }
                let path = unsafe String(cString: file)
                let table = modules[path] ?? Module(reading: path)
                modules[path] = table
                if let function = table.function(at: address - 1, loadedAt: base) {
                    frames[address] = Frame(module: name, symbol: function.name, offset: Cardinal(address - function.start))
                } else {
                    frames[address] = Frame(module: name, symbol: nil, offset: Cardinal(address - base))
                }
            }
        #endif
        return frames
    }
}

#if os(Linux)
    extension Linux.Memory.Allocation.Trace {

        struct Module {

            let functions: [TIS.ELF.Symbol]

            let relative: Bool

            init(reading path: String) {
                let file: TIS.ELF.File
                do throws(TIS.ELF.Error) {
                    file = try TIS.ELF.File(Self.bytes(of: path))
                } catch {
                    self.functions = []
                    self.relative = true
                    return
                }
                self.functions = file.symbols
                    .filter { $0.isFunction && $0.isDefined && $0.size > 0 }
                    .sorted { $0.value < $1.value }
                self.relative = file.type != 2
            }
        }
    }

    extension Linux.Memory.Allocation.Trace.Module {

        func function(at address: UInt, loadedAt base: UInt) -> (name: String, start: UInt)? {
            let bias = relative ? base : 0
            let value = UInt64(address - bias)
            var low = 0
            var high = functions.count
            while low < high {
                let middle = low + (high - low) / 2
                if functions[middle].value <= value { low = middle + 1 } else { high = middle }
            }
            guard low > 0 else { return nil }
            let symbol = functions[low - 1]
            guard value - symbol.value < symbol.size else { return nil }
            return (symbol.name, UInt(symbol.value) + bias)
        }

        private static func bytes(of path: String) -> [UInt8] {
            guard let stream = unsafe fopen(path, "rb") else { return [] }
            defer { _ = unsafe fclose(stream) }
            var bytes: [UInt8] = []
            var block = [UInt8](repeating: 0, count: 1 << 16)
            while true {
                let read = block.withUnsafeMutableBytes { unsafe fread($0.baseAddress, 1, $0.count, stream) }
                guard read > 0 else { return bytes }
                bytes += block[..<read]
            }
        }
    }
#endif
