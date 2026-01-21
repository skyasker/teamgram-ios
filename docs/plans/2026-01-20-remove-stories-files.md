# Remove Story-Only Files Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Delete remaining story-only files/assets and remove their build/usage references while keeping core chat features intact.

**Architecture:** Remove story-only UI screens and helpers, then prune any remaining references and BUILD targets. Iterate with Bazel build to catch missing references. Avoid touching localization keys.

**Tech Stack:** Swift, Bazel, Telegram iOS modules.

### Task 1: Remove story-only MediaEditor link screens

**Files:**
- Delete: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/CreateLinkScreen.swift`
- Delete: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/CreateLinkOptions.swift`
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/BUILD`

**Step 1: Write the failing test**

Skip (no test harness in repo).

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Remove the two files from the BUILD target `MediaEditorScreen`.
- Ensure no remaining imports or references in `MediaEditorScreen.swift` (already removed in prior cleanup).

**Step 4: Run test to verify it passes**

Skip.

**Step 5: Commit**

Skip.

### Task 2: Remove story draft path helpers if unused

**Files:**
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/MediaEditorScreen.swift`

**Step 1: Write the failing test**

Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Remove `draftPath` and `fullDraftPath` helpers if no remaining call sites exist.

**Step 4: Run test to verify it passes**

Skip.

**Step 5: Commit**

Skip.

### Task 3: Remove story-only MediaEditor helper files if unused

**Files:**
- Delete: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/MediaEditorRecording.swift` (if story-only usage)
- Delete: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/MediaCoverScreen.swift` (if story-only usage)
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/BUILD`

**Step 1: Write the failing test**

Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Remove story-only files after verifying no non-story call sites remain.
- Update BUILD to remove deleted sources.

**Step 4: Run test to verify it passes**

Skip.

**Step 5: Commit**

Skip.

### Task 4: Build verification

**Files:**
- None

**Step 1: Run build**

Run:
`python3 build-system/Make/Make.py --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" --bazelUserRoot="/Users/xsun/x/apple/teamgram-ios/tmp/bazel-user-root" build --configurationPath=build-system/template_minimal_development_configuration.json --xcodeManagedCodesigning --buildNumber=100001 --configuration=debug_sim_arm64`

**Step 2: Address failures**

Iterate removals if any story references remain.
