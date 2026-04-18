# LRV to MP4 Mac Utility

### Note
This project has been created with Codex.

This is the only human part 🫣

## Overview

This project is a native macOS utility that makes GoPro `.LRV` files easier to use as proxy media in video editing workflows.

GoPro cameras often generate low-resolution companion files with the `.LRV` extension while filming. In practice, these files are already playable video files and can usually be used as proxies by simply renaming them to `.mp4`.

Today, the manual workflow is:

```sh
for f in *.LRV; do mv "$f" "${f%.LRV}.MP4"; done
```

The goal of this project is to provide a simpler, more accessible macOS experience for the same task, without requiring the user to open Terminal.

## Current Implementation

The project now includes two working macOS entry points built on the same rename engine:

- A lightweight SwiftUI macOS app
- A Finder Quick Action for right-click access on folders

Current features:

- Choosing a folder with a native macOS folder picker
- Dragging and dropping a folder onto the app window
- Right-clicking a folder in Finder and running `LRV to MP4`
- Renaming `.LRV` files to `.mp4`
- Skipping files when the target `.mp4` already exists
- Showing a completion summary with renamed, skipped, and failed counts

## What The Utility Does

The utility batch-processes GoPro `.LRV` files and makes them usable as `.mp4` files for editing software.

Core behavior:

- Detect `.LRV` files in a selected folder.
- Rename each file from `filename.LRV` to `filename.mp4` or `filename.MP4`.
- Preserve the original file contents.
- Avoid re-encoding or transcoding video.
- Make the feature easy to trigger from macOS.

This is intentionally a rename-based workflow, not a media conversion pipeline.

## Why This Is Useful

- GoPro low-resolution files are already created during recording.
- They are much smaller and faster to edit with than full-resolution footage.
- Many editing tools recognize `.mp4` more naturally than `.LRV`.
- Renaming these files makes proxy workflows faster and less repetitive.

## Intended macOS Access Patterns

This project should support one or both of these access patterns:

1. Finder right-click action on a folder.
2. A lightweight standalone utility that accepts a folder by drag and drop or file picker.

Implemented:

- A small SwiftUI utility app
- A Finder Quick Action installed into macOS Services

## Expected User Flow

1. The user records footage on a GoPro.
2. The footage folder contains `.LRV` files.
3. The user triggers the utility from Finder or opens the utility app.
4. The utility renames all eligible `.LRV` files in the chosen folder.
5. The user imports the resulting `.mp4` files into editing software as proxies.

## Scope

In scope:

- Batch rename `.LRV` files.
- Folder-based processing.
- Clear success and error feedback.
- Safe handling when `.mp4` files already exist.
- Simple, minimal UX designed for speed.

Out of scope for the first version:

- Video transcoding.
- Proxy relinking inside editing software.
- Cloud sync features.
- Metadata editing.
- Advanced media validation beyond basic file handling.

## Recommended Product Behavior

- Process only files ending in `.LRV` by default.
- Support uppercase and lowercase extensions if needed.
- Skip files that already have a matching `.mp4` target unless the user explicitly chooses overwrite behavior.
- Show a summary after completion:
  - Number of files renamed
  - Number skipped
  - Any errors
- Fail gracefully if the selected folder has no `.LRV` files.

## Safety Considerations

Because this utility changes filenames in place, it should be careful about:

- Overwriting existing `.mp4` files
- Running on the wrong folder by mistake
- Handling spaces and special characters in filenames
- Case-sensitive vs case-insensitive file systems

If possible, the utility should support a dry-run or preview mode during development.

## Suggested Technical Direction

The simplest useful implementation is one of the following:

### Option A: Finder Quick Action

- Built with Automator, Shortcuts, AppleScript, shell script, or a small native wrapper
- Runs on selected folders in Finder
- Best for right-click access

### Option B: Native macOS App

- Built in Swift and SwiftUI
- Lets the user choose or drop a folder
- Better if we want clearer progress, logs, and future extensibility

If both are built, the underlying rename logic should be shared as much as possible.

## Acceptance Criteria

The first usable version should satisfy all of the following:

- A macOS user can run the utility without typing Terminal commands.
- The utility can process a chosen folder containing GoPro `.LRV` files.
- Each `.LRV` file is converted into a usable `.mp4` filename by renaming only.
- Existing non-`.LRV` files are left untouched.
- The user receives a clear completion result.

## Future Enhancements

- Recursive folder processing
- Optional overwrite toggle
- Preview list before rename
- Undo support
- Logging/export of operation results
- Menu bar access
- Droplet app behavior for dragging folders directly onto the app icon

## Project Structure

- `Package.swift`: Swift package definition
- `Sources/LRVToMP4Core`: shared rename engine
- `Sources/LRVToMP4MacUtil`: SwiftUI macOS app
- `Sources/LRVToMP4CLI`: CLI helper used by Finder integration
- `Scripts/install-finder-quick-action.sh`: installs the Finder Quick Action
- `Scripts/finder-quick-action-runner.sh`: Finder-facing runner script
- `FinderQuickActionTemplate`: Quick Action bundle template
- `Tests/LRVToMP4MacUtilTests`: rename engine tests
- `AGENTS.md`: implementation guidance for coding agents

## Build And Run

Build the app:

```sh
swift build
```

Run the app:

```sh
swift run LRVToMP4MacUtil
```

Run the CLI directly on a folder:

```sh
swift run lrv-to-mp4-cli /path/to/folder
```

Run tests:

```sh
swift test
```

If you prefer, the package can also be opened in Xcode for a more standard macOS app workflow.

## Finder Quick Action Installation

Install the Finder right-click action:

```sh
zsh Scripts/install-finder-quick-action.sh
```

This installs:

- The Quick Action bundle to `~/Library/Services/LRV to MP4.workflow`
- The CLI helper to `~/Library/Application Support/LRVToMP4MacUtil/bin/lrv-to-mp4-cli`

## Finder Quick Action Usage

1. Open Finder.
2. Right-click a folder containing GoPro `.LRV` files.
3. Open `Quick Actions` or `Services`.
4. Choose `LRV to MP4`.

If the action does not appear immediately, relaunch Finder or log out and back in.

## Status

The repository now contains a working native macOS app, a shared rename engine, a CLI helper, and an installable Finder Quick Action built on the same core logic.
