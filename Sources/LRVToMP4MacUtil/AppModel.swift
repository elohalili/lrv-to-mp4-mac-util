import AppKit
import Combine
import Foundation
import LRVToMP4Core
import UniformTypeIdentifiers

@MainActor
final class AppModel: ObservableObject {
    @Published var selectedFolderURL: URL?
    @Published var lastSummary: RenameSummary?
    @Published var statusMessage = "Choose a folder that contains GoPro .LRV files."
    @Published var isTargeted = false
    @Published var isRunning = false

    private let renamer = LRVRenamer()

    func chooseFolder() {
        let panel = NSOpenPanel()
        panel.title = "Choose a Folder"
        panel.message = "Select the folder that contains your GoPro .LRV files."
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "Select Folder"

        if panel.runModal() == .OK {
            setFolder(panel.url)
        }
    }

    func setFolder(_ folderURL: URL?) {
        selectedFolderURL = folderURL
        if let folderURL {
            statusMessage = "Ready to process \(folderURL.lastPathComponent)."
        } else {
            statusMessage = "Choose a folder that contains GoPro .LRV files."
        }
    }

    func handleDrop(_ providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first(where: { $0.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) }) else {
            return false
        }

        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { [weak self] item, _ in
            guard let self else { return }

            let folderURL: URL?
            switch item {
            case let data as Data:
                folderURL = URL(dataRepresentation: data, relativeTo: nil)
            case let url as URL:
                folderURL = url
            default:
                folderURL = nil
            }

            guard let folderURL else { return }

            Task { @MainActor in
                self.setFolder(folderURL)
            }
        }

        return true
    }

    func runRename() {
        guard let selectedFolderURL else {
            statusMessage = "Choose a folder before running the rename."
            return
        }

        isRunning = true
        lastSummary = nil

        do {
            let summary = try renamer.renameFiles(in: selectedFolderURL)
            lastSummary = summary

            if summary.totalLRVFiles == 0 {
                statusMessage = "No .LRV files were found in \(selectedFolderURL.lastPathComponent)."
            } else if summary.failedCount == 0 {
                statusMessage = "Finished: \(summary.renamedCount) renamed, \(summary.skippedCount) skipped."
            } else {
                statusMessage = "Finished with issues: \(summary.renamedCount) renamed, \(summary.skippedCount) skipped, \(summary.failedCount) failed."
            }
        } catch {
            statusMessage = error.localizedDescription
        }

        isRunning = false
    }
}
