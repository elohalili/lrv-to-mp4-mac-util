# AGENTS.md

## Purpose

This file defines how coding agents should implement and evolve this project.

The repository is for a macOS utility that helps users turn GoPro `.LRV` files into usable `.mp4` proxy files by renaming them, not transcoding them.

## Product Goal

Build the fastest possible macOS workflow for batch-renaming `.LRV` files inside a selected folder so they can be imported into editing software as proxy media.

Primary user value:

- No Terminal required
- Very low friction
- Safe batch processing
- Clear feedback

## Core Rule

Do not implement video conversion, re-encoding, or transcoding unless explicitly requested later.

This project is based on filename transformation only.

## Primary Functional Requirements

- Accept a folder as input.
- Find files with the `.LRV` extension.
- Rename each matched file to the same basename with an `.mp4` extension.
- Preserve file contents exactly.
- Leave unrelated files untouched.
- Report results to the user.

## Preferred Implementation Order

1. Build a folder-based utility with the lowest possible UX friction.
2. Prioritize Finder integration if practical.
3. Add a lightweight standalone GUI if it improves usability or distribution.

Recommended first delivery:

- A native macOS utility or Quick Action that works on a selected folder.

Current repository state:

- A native SwiftUI macOS app exists.
- A shared rename engine exists and is covered by basic tests.
- A Finder Quick Action exists and is installed through a repo script.
- A CLI helper exists for Finder integration and scripted use.

## Supported UX Patterns

Agents may implement one or more of these:

- Finder Quick Action on a folder
- Drag-and-drop app
- Small app with folder picker
- Optional menu bar launcher

The first version should focus on one polished path instead of multiple half-finished ones.

## Safety Requirements

Agents must protect the user from destructive or confusing behavior.

Required safeguards:

- Do not overwrite an existing target `.mp4` file silently.
- Handle filenames with spaces and special characters.
- Handle folders with zero `.LRV` files cleanly.
- Show which files were renamed, skipped, or failed.
- Keep operations scoped to the user-selected folder unless recursive processing is explicitly implemented.

## Technical Expectations

- Prefer Swift plus SwiftUI or AppKit for a native macOS implementation.
- If a Quick Action or script-based approach is used first, keep the rename logic easy to port into a native app later.
- Keep the rename logic separate from UI wiring where possible.
- Write code that is small, explicit, and easy to maintain.

## Output And Feedback

The app or action should provide:

- Total `.LRV` files found
- Total renamed
- Total skipped
- Error details when failures occur

If the platform allows it, present a concise success message after completion.

## File Handling Rules

- Treat `.LRV` matching case-insensitively if feasible.
- Default target extension should be `.mp4`.
- Preserve the original basename exactly.
- Do not alter timestamps or metadata unless required by the platform workflow.
- Avoid copying file contents unless renaming in place is not possible.

## Non-Goals

Agents should avoid adding these unless the user requests them:

- Full video conversion
- Proxy generation from source footage
- Editing software integration
- Network features
- Account systems
- Background sync

## Suggested Milestones

1. Create the project scaffold.
2. Implement folder scanning and rename logic.
3. Add safe conflict handling for existing `.mp4` files.
4. Add a minimal macOS UI or Finder action.
5. Add basic manual verification steps.
6. Document packaging and usage.

## Definition Of Done

A task is complete when:

- The utility can be launched in macOS without Terminal use.
- A user can choose or right-click a folder.
- `.LRV` files in that folder are renamed to `.mp4`.
- The utility does not silently overwrite existing targets.
- The result is communicated clearly to the user.
- Documentation stays aligned with implementation.

## Documentation Expectations

When agents add code, they should also update:

- `README.md` for user-facing usage
- Any setup notes required to run or build the utility
- This file if the product scope or constraints change

## Current Implementation Notes

- The shared rename logic lives in `Sources/LRVToMP4Core/LRVRenamer.swift`.
- The app UI lives in SwiftUI and supports folder selection and drag-and-drop.
- Conflict handling currently defaults to skip existing `.mp4` targets.
- Finder integration uses `Sources/LRVToMP4CLI` plus `Scripts/install-finder-quick-action.sh`.
- Agents should continue reusing the shared rename engine rather than duplicating rename logic.

## Collaboration Notes

- Prefer small, reviewable changes.
- Do not introduce unnecessary dependencies.
- Preserve simplicity; this tool should feel lightweight and focused.
- If choosing between cleverness and reliability, choose reliability.
