# Remove Stories End-to-End Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove Stories end-to-end (UI, engine, protocol, data models, notifications) to keep only core chat features.

**Architecture:** Delete story-only modules and remove story branches from shared components. Update Bazel targets and references to ensure no story types remain in UI, sync, or data flow.

**Tech Stack:** Swift, Bazel, Telegram iOS modular submodules.

### Task 1: Identify and list story-only modules and entry points

**Files:**
- Inspect: `submodules/**` (stories-related modules)
- Inspect: `Telegram/NotificationService/Sources/NotificationService.swift`
- Inspect: `Telegram/BUILD` and story-related BUILD files

**Step 1: Write the failing test**

No tests. Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

Use `rg` to enumerate story references and note modules/targets likely dedicated to Stories. Capture candidates for removal (UI, engine/data, protocol).

**Step 4: Run test to verify it passes**

Skip.

**Step 5: Commit**

Skip.

### Task 2: Remove Stories UI entry points and screens

**Files:**
- Modify/remove in UI modules where Stories are displayed (story rings, viewer, composer, story list)
- Update build files for any removed UI modules

**Step 1: Write the failing test**

No tests. Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Delete story-only UI modules.
- Remove navigation/entry points into story screens (chat list, profile, contacts, etc.).
- Ensure switches remain exhaustive with story cases removed.

**Step 4: Run test to verify it passes**

Run: `rg -n "Story|Stories|story" submodules/TelegramUI submodules/ChatListUI submodules/ContactListUI`
Expected: only non-story generic occurrences remain (e.g. unrelated English words), no story feature symbols.

**Step 5: Commit**

Skip.

### Task 3: Remove Stories engine/data/protocol wiring

**Files:**
- Modify/remove in TelegramCore/Postbox modules for story types and sync
- Update any engine APIs exposed for stories
- Update build files to drop story-only dependencies

**Step 1: Write the failing test**

No tests. Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Delete story-specific data models and sync logic.
- Remove protocol parsing and API methods for stories.
- Remove story namespaces or item lists only used by stories.

**Step 4: Run test to verify it passes**

Run: `rg -n "Story|Stories|story" submodules/TelegramCore submodules/AccountContext submodules/Postbox`
Expected: no story-specific symbols remain.

**Step 5: Commit**

Skip.

### Task 4: Remove Stories from notifications and intents

**Files:**
- Modify: `Telegram/NotificationService/Sources/NotificationService.swift`
- Modify any Siri intents/notification handling referring to story IDs

**Step 1: Write the failing test**

No tests. Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Remove story-specific avatar rendering and payload parsing.
- Ensure notification code paths do not reference story IDs.

**Step 4: Run test to verify it passes**

Run: `rg -n "story" Telegram/NotificationService/Sources/NotificationService.swift Telegram/SiriIntents`
Expected: no story-specific handling remains.

**Step 5: Commit**

Skip.

### Task 5: Build and sanity checks

**Files:**
- None

**Step 1: Write the failing test**

No tests. Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

Run Bazel build to ensure compilation:
- `python3 build-system/Make/Make.py --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" --bazelUserRoot="/Users/xsun/x/apple/teamgram-ios/tmp/bazel-user-root" build --configurationPath=build-system/template_minimal_development_configuration.json --xcodeManagedCodesigning --buildNumber=100001 --configuration=debug_sim_arm64`

**Step 4: Run test to verify it passes**

Expected: build succeeds.

**Step 5: Commit**

Skip.
