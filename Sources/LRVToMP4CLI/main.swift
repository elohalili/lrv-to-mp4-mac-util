import Foundation
import LRVToMP4Core

struct CLI {
    static func main() -> Int32 {
        let arguments = Array(CommandLine.arguments.dropFirst())

        if arguments.isEmpty || arguments.contains("--help") || arguments.contains("-h") {
            printUsage()
            return arguments.isEmpty ? 1 : 0
        }

        let folderArguments = arguments.filter { !$0.hasPrefix("-") }
        guard !folderArguments.isEmpty else {
            fputs("No folder path was provided.\n", stderr)
            printUsage()
            return 1
        }

        let renamer = LRVRenamer()
        var overallFailure = false

        for (index, path) in folderArguments.enumerated() {
            let folderURL = URL(fileURLWithPath: path)

            do {
                let summary = try renamer.renameFiles(in: folderURL)
                print(summaryText(for: summary))

                if index < folderArguments.count - 1 {
                    print("")
                }

                if summary.failedCount > 0 {
                    overallFailure = true
                }
            } catch {
                overallFailure = true
                fputs("Failed to process \(path): \(error.localizedDescription)\n", stderr)
            }
        }

        return overallFailure ? 2 : 0
    }

    private static func printUsage() {
        print("Usage: lrv-to-mp4-cli <folder> [additional-folder...]")
    }

    private static func summaryText(for summary: RenameSummary) -> String {
        var lines: [String] = []
        lines.append("Folder: \(summary.folderURL.path)")
        lines.append("Found: \(summary.totalLRVFiles) .LRV file(s)")
        lines.append("Renamed: \(summary.renamedCount)")
        lines.append("Skipped: \(summary.skippedCount)")
        lines.append("Failed: \(summary.failedCount)")

        if !summary.operations.isEmpty {
            lines.append("Details:")
            for operation in summary.operations {
                let label = switch operation.status {
                case .renamed: "RENAMED"
                case .skipped: "SKIPPED"
                case .failed: "FAILED"
                }
                lines.append("- [\(label)] \(operation.sourceURL.lastPathComponent) -> \(operation.targetURL.lastPathComponent)")
            }
        }

        return lines.joined(separator: "\n")
    }
}

exit(CLI.main())
