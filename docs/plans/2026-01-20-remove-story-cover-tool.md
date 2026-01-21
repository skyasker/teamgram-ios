# Remove Story-Only Cover Tool Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove story-only cover selection tool from Media Editor while preserving avatar editor cover selection.

**Architecture:** Strip cover tool entry points and state from `MediaEditorScreen` where used for story flows; keep avatar editor cover frame selection intact. Remove `MediaCoverScreen` only if no non-avatar references remain.

**Tech Stack:** Swift, Bazel, Telegram iOS modules.

### Task 1: Remove cover tool entry from MediaEditorScreen

**Files:**
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/MediaEditorScreen.swift`

**Step 1: Write the failing test**

Skip (no test harness in repo).

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Remove the `.cover` tool path from the drawing/tool switch where it opens cover selection.
- Remove `coverScreen` state and `openCoverSelection` method if they become unused.
- Keep avatar editor cover frame selection behavior intact.

**Step 4: Run test to verify it passes**

Skip.

**Step 5: Commit**

Skip.

### Task 2: Remove MediaCoverScreen if unused

**Files:**
- Delete: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/MediaCoverScreen.swift` (only if no remaining references)
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/BUILD`

**Step 1: Write the failing test**

Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Delete `MediaCoverScreen.swift` when no non-story use remains.
- Let `glob(["Sources/**/*.swift"])` handle removal; no BUILD edits needed unless non-glob references exist.

**Step 4: Run test to verify it passes**

Skip.

**Step 5: Commit**

Skip.

### Task 3: Build verification

**Files:**
- None

**Step 1: Run build**

Run:
`python3 build-system/Make/Make.py --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" --bazelUserRoot="/Users/xsun/x/apple/teamgram-ios/tmp/bazel-user-root" build --configurationPath=build-system/template_minimal_development_configuration.json --xcodeManagedCodesigning --buildNumber=100001 --configuration=debug_sim_arm64`

**Step 2: Address failures**

Iterate removals if any cover/tool references remain.
