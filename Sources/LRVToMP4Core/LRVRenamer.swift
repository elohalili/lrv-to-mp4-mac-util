import Foundation

public enum RenameStatus: String, Identifiable, Sendable {
    case renamed
    case skipped
    case failed

    public var id: String { rawValue }
}

public struct RenameOperation: Identifiable, Sendable {
    public let id = UUID()
    public let sourceURL: URL
    public let targetURL: URL
    public let status: RenameStatus
    public let message: String

    public init(sourceURL: URL, targetURL: URL, status: RenameStatus, message: String) {
        self.sourceURL = sourceURL
        self.targetURL = targetURL
        self.status = status
        self.message = message
    }
}

public struct RenameSummary: Sendable {
    public let folderURL: URL
    public let totalLRVFiles: Int
    public let operations: [RenameOperation]

    public init(folderURL: URL, totalLRVFiles: Int, operations: [RenameOperation]) {
        self.folderURL = folderURL
        self.totalLRVFiles = totalLRVFiles
        self.operations = operations
    }

    public var renamedCount: Int {
        operations.filter { $0.status == .renamed }.count
    }

    public var skippedCount: Int {
        operations.filter { $0.status == .skipped }.count
    }

    public var failedCount: Int {
        operations.filter { $0.status == .failed }.count
    }
}

public enum LRVRenamerError: LocalizedError {
    case folderNotReachable
    case notADirectory

    public var errorDescription: String? {
        switch self {
        case .folderNotReachable:
            "The selected folder could not be reached."
        case .notADirectory:
            "The selected item is not a folder."
        }
    }
}

public struct LRVRenamer {
    private let fileManager: FileManager

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    public func renameFiles(in folderURL: URL) throws -> RenameSummary {
        guard fileManager.fileExists(atPath: folderURL.path) else {
            throw LRVRenamerError.folderNotReachable
        }

        var isDirectory: ObjCBool = false
        guard fileManager.fileExists(atPath: folderURL.path, isDirectory: &isDirectory), isDirectory.boolValue else {
            throw LRVRenamerError.notADirectory
        }

        let urls = try fileManager.contentsOfDirectory(
            at: folderURL,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        )

        let lrvFiles = urls
            .filter { url in
                guard url.pathExtension.caseInsensitiveCompare("lrv") == .orderedSame else {
                    return false
                }

                let values = try? url.resourceValues(forKeys: [.isRegularFileKey])
                return values?.isRegularFile ?? false
            }
            .sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }

        var operations: [RenameOperation] = []
        operations.reserveCapacity(lrvFiles.count)

        for sourceURL in lrvFiles {
            let targetURL = sourceURL.deletingPathExtension().appendingPathExtension("mp4")

            if fileManager.fileExists(atPath: targetURL.path) {
                operations.append(
                    RenameOperation(
                        sourceURL: sourceURL,
                        targetURL: targetURL,
                        status: .skipped,
                        message: "Skipped because \(targetURL.lastPathComponent) already exists."
                    )
                )
                continue
            }

            do {
                try fileManager.moveItem(at: sourceURL, to: targetURL)
                operations.append(
                    RenameOperation(
                        sourceURL: sourceURL,
                        targetURL: targetURL,
                        status: .renamed,
                        message: "Renamed to \(targetURL.lastPathComponent)."
                    )
                )
            } catch {
                operations.append(
                    RenameOperation(
                        sourceURL: sourceURL,
                        targetURL: targetURL,
                        status: .failed,
                        message: error.localizedDescription
                    )
                )
            }
        }

        return RenameSummary(
            folderURL: folderURL,
            totalLRVFiles: lrvFiles.count,
            operations: operations
        )
    }
}
