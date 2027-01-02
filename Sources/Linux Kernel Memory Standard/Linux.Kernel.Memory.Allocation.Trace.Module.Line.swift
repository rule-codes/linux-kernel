internal import DWARF
internal import Linux_Kernel
internal import Path
internal import TIS_ELF

#if os(Linux)
    extension Linux.Kernel.Memory.Allocation.Trace.Module {

        struct Line {

            let start: UInt64

            let end: UInt64

            let file: Path

            let number: UInt
        }
    }

    extension Linux.Kernel.Memory.Allocation.Trace.Module.Line {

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
            return all(in: programs)
        }

        static func all(in programs: [DWARF.Line.Program]) -> [Self] {
            var lines: [Self] = []
            for program in programs {
                let paths = program.files.map { file -> Path? in
                    let name =
                        if !file.name.hasPrefix("/"),
                            let directory = program.directories.dropFirst(Int(clamping: file.directory)).first,
                            !directory.isEmpty
                        {
                            "\(directory)/\(file.name)"
                        } else {
                            file.name
                        }
                    do throws(Path.Error) {
                        return try Path(validating: name)
                    } catch {
                        return nil
                    }
                }
                for (row, next) in zip(program.rows, program.rows.dropFirst()) where !row.isSequenceEnd {
                    guard next.address > row.address, let found = paths.dropFirst(Int(clamping: row.file)).first, let path = found
                    else { continue }
                    lines.append(Self(start: row.address, end: next.address, file: path, number: UInt(row.line)))
                }
            }
            return lines.sorted { $0.start < $1.start }
        }
    }
#endif
