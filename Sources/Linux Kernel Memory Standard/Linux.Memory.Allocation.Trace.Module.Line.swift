internal import DWARF
internal import Linux_Kernel
internal import TIS_ELF

#if os(Linux)
    extension Linux.Memory.Allocation.Trace.Module {

        struct Line {

            let start: UInt64

            let end: UInt64

            let file: String

            let number: UInt
        }
    }

    extension Linux.Memory.Allocation.Trace.Module.Line {

        static func all(in file: TIS.ELF.File) -> [Self] {
            func contents(_ name: String) -> [UInt8] {
                file.section(name).map { Array(file.contents(of: $0)) } ?? []
            }
            let programs: [DWARF.Line.Program]
            do throws(DWARF.Error) {
                programs = try DWARF.Line.Program.all(
                    in: contents(".debug_line"),
                    lineStrings: contents(".debug_line_str"),
                    strings: contents(".debug_str")
                )
            } catch {
                return []
            }
            var lines: [Self] = []
            for program in programs {
                let paths = program.files.map { file in
                    let directory = Int(clamping: file.directory)
                    guard !file.name.hasPrefix("/"), program.directories.indices.contains(directory),
                        !program.directories[directory].isEmpty
                    else { return file.name }
                    return "\(program.directories[directory])/\(file.name)"
                }
                for (row, next) in zip(program.rows, program.rows.dropFirst()) where !row.isSequenceEnd {
                    let file = Int(clamping: row.file)
                    guard next.address > row.address, paths.indices.contains(file) else { continue }
                    lines.append(Self(start: row.address, end: next.address, file: paths[file], number: UInt(row.line)))
                }
            }
            return lines.sorted { $0.start < $1.start }
        }
    }
#endif
