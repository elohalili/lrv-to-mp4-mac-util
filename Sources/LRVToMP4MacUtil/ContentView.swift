import SwiftUI
import UniformTypeIdentifiers
import LRVToMP4Core

struct ContentView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            header
            folderPickerCard
            actionRow
            statusCard

            if let summary = model.lastSummary {
                summaryCard(summary)
            }
        }
        .padding(24)
        .frame(minWidth: 720, minHeight: 560)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("LRV to MP4")
                .font(.system(size: 30, weight: .bold))
            Text("Rename GoPro .LRV files into .mp4 proxies without using Terminal.")
                .foregroundStyle(.secondary)
        }
    }

    private var folderPickerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Folder")
                .font(.headline)

            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(model.isTargeted ? Color.accentColor.opacity(0.12) : Color.secondary.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(model.isTargeted ? Color.accentColor : Color.secondary.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [8]))
                    )

                VStack(spacing: 10) {
                    Text(model.selectedFolderURL?.path(percentEncoded: false) ?? "Drop a folder here or choose one manually")
                        .multilineTextAlignment(.center)
                        .textSelection(.enabled)
                    Button("Choose Folder") {
                        model.chooseFolder()
                    }
                }
                .padding(28)
            }
            .frame(maxWidth: .infinity, minHeight: 170)
            .onDrop(of: [UTType.fileURL.identifier], isTargeted: $model.isTargeted, perform: model.handleDrop)
        }
    }

    private var actionRow: some View {
        HStack(spacing: 12) {
            Button(model.isRunning ? "Processing..." : "Rename LRV Files") {
                model.runRename()
            }
            .buttonStyle(.borderedProminent)
            .disabled(model.selectedFolderURL == nil || model.isRunning)

            if model.selectedFolderURL != nil {
                Button("Clear Selection") {
                    model.setFolder(nil)
                }
                .buttonStyle(.bordered)
                .disabled(model.isRunning)
            }
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Status")
                .font(.headline)
            Text(model.statusMessage)
                .foregroundStyle(.secondary)
        }
    }

    private func summaryCard(_ summary: RenameSummary) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Results")
                .font(.headline)

            HStack(spacing: 16) {
                metric(title: "Found", value: "\(summary.totalLRVFiles)")
                metric(title: "Renamed", value: "\(summary.renamedCount)")
                metric(title: "Skipped", value: "\(summary.skippedCount)")
                metric(title: "Failed", value: "\(summary.failedCount)")
            }

            if summary.operations.isEmpty {
                Text("No matching .LRV files were found in this folder.")
                    .foregroundStyle(.secondary)
            } else {
                List(summary.operations) { operation in
                    HStack(alignment: .top, spacing: 12) {
                        Circle()
                            .fill(color(for: operation.status))
                            .frame(width: 10, height: 10)
                            .padding(.top, 6)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(operation.sourceURL.lastPathComponent)
                                .font(.body.weight(.semibold))
                            Text(operation.message)
                                .foregroundStyle(.secondary)
                            Text("Target: \(operation.targetURL.lastPathComponent)")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .frame(minHeight: 220)
            }
        }
    }

    private func metric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.system(size: 26, weight: .semibold))
            Text(title)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func color(for status: RenameStatus) -> Color {
        switch status {
        case .renamed:
            .green
        case .skipped:
            .orange
        case .failed:
            .red
        }
    }
}
