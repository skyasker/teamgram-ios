# Remove Apps Search Pane Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove the Apps search pane/filter and all related actions from chat search UI.

**Architecture:** Delete the `.apps` enum case from search filters and pane keys, and remove all apps-specific UI branches in ChatList search components. Keep only core chat/topic/channel/downloads/public-posts search flows.

**Tech Stack:** Swift, Bazel, Telegram iOS modular submodules.

### Task 1: Remove `.apps` from search filter and pane key enums

**Files:**
- Modify: `submodules/AccountContext/Sources/AccountContext.swift`
- Modify: `submodules/ChatListUI/Sources/ChatListSearchPaneContainerNode.swift`

**Step 1: Write the failing test**

There are no tests for this repo. Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Delete the `.apps` case from `ChatListSearchFilter` and any switch branches returning `.apps`.
- Delete the `.apps` case from `ChatListSearchPaneKey` and any mapping branches.
- Remove `.apps` from `defaultAvailableSearchPanes`.

**Step 4: Run test to verify it passes**

Run: `rg -n "\\.apps\\b|ChatListSearchFilter\\.apps|ChatListSearchPaneKey\\.apps" submodules/AccountContext submodules/ChatListUI`
Expected: no matches in these files.

**Step 5: Commit**

Skip (user did not request a commit).

### Task 2: Remove Apps filter UI and pane routing

**Files:**
- Modify: `submodules/ChatListUI/Sources/ChatListSearchContainerNode.swift`
- Modify: `submodules/ChatListUI/Sources/ChatListSearchFiltersContainerNode.swift`

**Step 1: Write the failing test**

No tests. Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Remove `.apps` mapping in filter-to-pane routing.
- Remove `.apps` label and selection handling from filters UI.
- Ensure switches stay exhaustive without `.apps`.

**Step 4: Run test to verify it passes**

Run: `rg -n "\\.apps\\b|ChatListSearchFilter\\.apps|ChatListSearchPaneKey\\.apps" submodules/ChatListUI`
Expected: no matches.

**Step 5: Commit**

Skip.

### Task 3: Remove Apps-specific list UI branches and openApp action

**Files:**
- Modify: `submodules/ChatListUI/Sources/ChatListSearchListPaneNode.swift`

**Step 1: Write the failing test**

No tests. Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Remove Apps empty state and section logic.
- Delete any `.apps` branches in list rendering and entry generation.
- Remove `OpenPeerAction.openApp` if no longer referenced.
- Ensure any app-specific `peerSelected` or action button logic is removed.

**Step 4: Run test to verify it passes**

Run: `rg -n "\\.apps\\b|openApp" submodules/ChatListUI/Sources/ChatListSearchListPaneNode.swift`
Expected: no matches.

**Step 5: Commit**

Skip.

### Task 4: Sanity check for remaining Apps references

**Files:**
- None

**Step 1: Write the failing test**

No tests. Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

Run repo-wide search for Apps-specific identifiers and confirm only unrelated usages remain:
- `rg -n "\\.apps\\b|openApp|appStart" submodules/AccountContext submodules/ChatListUI`

**Step 4: Run test to verify it passes**

Optional build (user can run later):
- `python3 build-system/Make/Make.py --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" --bazelUserRoot="/Users/xsun/x/apple/teamgram-ios/tmp/bazel-user-root" build --configurationPath=build-system/template_minimal_development_configuration.json --xcodeManagedCodesigning --buildNumber=100001 --configuration=debug_sim_arm64`
Expected: build succeeds.

**Step 5: Commit**

Skip.
