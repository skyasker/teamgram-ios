# Forum & Topic Removal Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove forum/forum-topic business support from the app by deleting topic operations, topic UI entry points, and topic list/background fetching pathways.

**Architecture:** Remove feature from top to bottom in phases: UI entry points first, then engine/business APIs, then storage/update sync plumbing, then API schema and localization cleanup. Keep compileability after each phase by replacing removed call sites with normal chat flows.

**Tech Stack:** Swift, Objective-C, Bazel, TelegramApi TL-generated Swift files, TelegramCore/Postbox/TelegramUI modules.

### Task 1: Baseline and Scope Lock

**Files:**
- Modify: `docs/plans/2026-02-25-forum-topic-removal.md`

**Step 1: Snapshot current forum/topic footprint**

Run: `rg -l --hidden --glob '!.git' 'forumTopic|ForumTopic|getForumTopics|toggleForum|isForum|top_msg_id|topMsgId' submodules Telegram | wc -l`
Expected: non-zero baseline count.

**Step 2: Freeze deletion scope for phase-1**

Target phase-1 files:
- `submodules/TelegramCore/Sources/ForumChannels.swift`
- `submodules/TelegramCore/Sources/TelegramEngine/Peers/TelegramEnginePeers.swift`
- `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoScreen.swift`
- `submodules/TelegramUI/Sources/SharedAccountContext.swift`

**Step 3: Commit checkpoint**

Run:
```bash
git add docs/plans/2026-02-25-forum-topic-removal.md
git commit -m "docs: add forum/topic removal implementation plan"
```

### Task 2: Remove Core Forum Engine API Surface

**Files:**
- Delete: `submodules/TelegramCore/Sources/ForumChannels.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Peers/TelegramEnginePeers.swift`

**Step 1: Delete dedicated forum business file**

Remove the file and all direct references.

**Step 2: Remove peer-level forum API wrappers**

Delete methods:
- `setChannelForumMode`
- `createForumChannelTopic`
- `editForumChannelTopic`
- `deleteForumChannelTopic`
- `reorderPinnedForumChannelTopics`
- `forumChannelTopicNotificationExceptions`
- `toggleForumChannelTopicPinned`
- any helper structs/enums only used by these methods.

**Step 3: Replace call sites with no-op-safe behavior or remove menu entries**

Ensure no compile references remain to removed methods.

### Task 3: Remove PeerInfo/Navigation Forum Entry Points

**Files:**
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoScreen.swift`
- Modify: `submodules/TelegramUI/Sources/SharedAccountContext.swift`
- Modify: `submodules/TelegramUI/Sources/Chat/ChatControllerNavigationButtonAction.swift`

**Step 1: Remove forum toggle UI and topic exception actions**

Delete forum-specific rows/actions and disposable handling for topic exceptions.

**Step 2: Remove `.forumTopic(thread:)` mode routing**

Drop this navigation mode and associated branching.

**Step 3: Keep normal peer info flow only**

Ensure all entry points use standard peer-info controller mode.

### Task 4: Remove Topic List / Hole Management

**Files:**
- Modify: `submodules/TelegramCore/Sources/State/ManagedChatListHoles.swift`
- Modify: `submodules/Postbox/Sources/Postbox.swift`
- Modify: `submodules/Postbox/Sources/ViewTracker.swift`
- Modify: `submodules/Postbox/Sources/ChatListView.swift`
- Modify: `submodules/Postbox/Sources/ChatListViewState.swift`

**Step 1: Remove forum topic holes views and managed state**

Delete `forumTopicListHolesView` tracking and managed logic.

**Step 2: Remove `ChatListForumTopicData` and `topForumTopics`**

Drop fields and constructors; adapt all call sites to chat-only list items.

### Task 5: Remove Update/Sync Forum Topic Branches

**Files:**
- Modify: `submodules/TelegramCore/Sources/State/AccountStateManagementUtils.swift`
- Modify: `submodules/TelegramCore/Sources/Account/AccountIntermediateState.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Peers/ChannelAdminEventLogs.swift`

**Step 1: Remove `ResetForumTopic` operation**

Delete operation enum case and all producers/consumers.

**Step 2: Remove `getForumTopicsByID` reconciliation branches**

Delete forum-topic fetch/rewrite logic in state updates.

**Step 3: Remove admin log `.forums` and topic update events**

Prune event filters and parser branches.

### Task 6: Remove API Schema and Strings

**Files:**
- Modify: `submodules/TelegramApi/Sources/Api0.swift`
- Modify: `submodules/TelegramApi/Sources/Api7.swift`
- Modify: `submodules/TelegramApi/Sources/Api22.swift`
- Modify: `submodules/TelegramApi/Sources/Api32.swift`
- Modify: `Telegram/Telegram-iOS/en.lproj/Localizable.strings`

**Step 1: Remove forum topic constructors and parser mappings**

Delete `forumTopic`, `forumTopicDeleted`, `messages.forumTopics` constructors and IDs.

**Step 2: Remove forum flags and request types**

Drop forum-only fields from request peer types.

**Step 3: Remove forum/topic localized keys**

Delete topic-specific strings that are no longer reachable.

### Task 7: Verification and Residual Cleanup

**Files:**
- Modify: any file with remaining forum references from `rg`

**Step 1: Keyword verification**

Run:
```bash
rg -n --hidden --glob '!.git' 'forumTopic|ForumTopic|getForumTopics|toggleForum|top_msg_id|topMsgId' submodules Telegram
```
Expected: no business-support references remain (only unavoidable protocol compatibility if intentionally retained).

**Step 2: Build verification**

Run: `./build-input/bazel-8.4.2-darwin-arm64 build //Telegram:Telegram`
Expected: build succeeds.

**Step 3: Final commit**

Run:
```bash
git add -A
git commit -m "refactor: remove forum and forum-topic support"
```
