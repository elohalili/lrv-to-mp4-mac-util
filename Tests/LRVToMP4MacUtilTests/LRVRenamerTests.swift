import Foundation
import Testing
@testable import LRVToMP4Core

struct LRVRenamerTests {
    @Test
    func renamesLRVFilesToMP4() throws {
        let folderURL = try makeTemporaryFolder()
        defer { try? FileManager.default.removeItem(at: folderURL) }

        let source = folderURL.appendingPathComponent("GH010001.LRV")
        FileManager.default.createFile(atPath: source.path, contents: Data("proxy".utf8))

        let summary = try LRVRenamer().renameFiles(in: folderURL)

        #expect(summary.totalLRVFiles == 1)
        #expect(summary.renamedCount == 1)
        #expect(summary.skippedCount == 0)
        #expect(FileManager.default.fileExists(atPath: folderURL.appendingPathComponent("GH010001.mp4").path))
        #expect(!FileManager.default.fileExists(atPath: source.path))
    }

    @Test
    func skipsWhenTargetMP4AlreadyExists() throws {
        let folderURL = try makeTemporaryFolder()
        defer { try? FileManager.default.removeItem(at: folderURL) }

        let source = folderURL.appendingPathComponent("GX010002.LRV")
        let target = folderURL.appendingPathComponent("GX010002.mp4")

        FileManager.default.createFile(atPath: source.path, contents: Data("proxy".utf8))
        FileManager.default.createFile(atPath: target.path, contents: Data("existing".utf8))

        let summary = try LRVRenamer().renameFiles(in: folderURL)

        #expect(summary.totalLRVFiles == 1)
        #expect(summary.renamedCount == 0)
        #expect(summary.skippedCount == 1)
        #expect(FileManager.default.fileExists(atPath: source.path))
        #expect(FileManager.default.fileExists(atPath: target.path))
    }

    @Test
    func ignoresNonLRVFiles() throws {
        let folderURL = try makeTemporaryFolder()
        defer { try? FileManager.default.removeItem(at: folderURL) }

        let source = folderURL.appendingPathComponent("notes.txt")
        FileManager.default.createFile(atPath: source.path, contents: Data("hello".utf8))

        let summary = try LRVRenamer().renameFiles(in: folderURL)

        #expect(summary.totalLRVFiles == 0)
        #expect(summary.operations.isEmpty)
        #expect(FileManager.default.fileExists(atPath: source.path))
    }

    private func makeTemporaryFolder() throws -> URL {
        let folderURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)
        return folderURL
    }
}
