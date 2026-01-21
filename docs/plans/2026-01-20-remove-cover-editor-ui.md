# Remove Cover Editor UI Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove all cover selection UI, including `.coverEditor` mode and cover-related screens, from the media editor.

**Architecture:** Delete the `.coverEditor` mode and cover-related state/flows in `MediaEditorScreen.swift`, remove the cover selection screen, and clean up any remaining references. Resolve any compile errors by removing call sites rather than stubbing.

**Tech Stack:** Swift, Bazel build system.

### Task 1: Remove cover editor mode and flow from media editor

**Files:**
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/MediaEditorScreen.swift`

**Step 1: Write the failing test**
Not applicable (no tests in repo).

**Step 2: Run test to verify it fails**
Not applicable.

**Step 3: Write minimal implementation**
- Remove the `.coverEditor` enum case(s) and any switch branches that handle it.
- Delete `openCoverSelection(...)` and any cover-specific state (e.g., `coverScreen`, cover timers, cover timestamps) that is only used for cover selection UI.
- Remove any `.cover` tool state references tied to cover selection UI.

**Step 4: Run tests to verify they pass**
Not applicable.

**Step 5: Commit**
Skip (user did not request commit).

### Task 2: Remove cover selection screen

**Files:**
- Delete: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/MediaCoverScreen.swift`

**Step 1: Write the failing test**
Not applicable.

**Step 2: Run test to verify it fails**
Not applicable.

**Step 3: Write minimal implementation**
- Delete the file if it is no longer referenced after Task 1.

**Step 4: Run tests to verify they pass**
Not applicable.

**Step 5: Commit**
Skip (user did not request commit).

### Task 3: Fix compile errors from removed cover UI

**Files:**
- Modify: Any file that still references `.coverEditor`, `MediaCoverScreen`, or cover selection APIs.

**Step 1: Write the failing test**
Not applicable.

**Step 2: Run test to verify it fails**
Not applicable.

**Step 3: Write minimal implementation**
- Remove remaining references by deleting story-only call sites or refactoring to remaining modes.

**Step 4: Run tests to verify they pass**
Not applicable.

**Step 5: Commit**
Skip (user did not request commit).

### Task 4: Verify build

**Files:**
- None

**Step 1: Write the failing test**
Not applicable.

**Step 2: Run test to verify it fails**
Not applicable.

**Step 3: Write minimal implementation**
- Run build:
  `python3 build-system/Make/Make.py \
    --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
    --bazelUserRoot="/Users/xsun/x/apple/teamgram-ios/tmp/bazel-user-root" \
    build \
    --configurationPath=build-system/template_minimal_development_configuration.json \
    --xcodeManagedCodesigning \
    --buildNumber=100001 \
    --configuration=debug_sim_arm64`

**Step 4: Run tests to verify they pass**
Build should succeed.

**Step 5: Commit**
Skip (user did not request commit).
