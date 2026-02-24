# Chat Archive API Cleanup Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove chat-archive business APIs and dead call chains across chat list and chat interaction layers.

**Architecture:** Clean top-down from API surfaces to call sites. First delete archive-specific API fields from interaction structs/classes, then remove all initializer arguments at call sites, then remove orphan UI/actions that only existed for archive behavior. Keep non-chat "archived" semantics (e.g. `NSKeyedArchiver`, archived sticker packs) untouched.

**Tech Stack:** Swift, AsyncDisplayKit, SwiftSignalKit, Telegram iOS modular submodules.

### Task 1: Remove `toggleArchivedFolderHiddenByDefault` from ChatList interaction API

**Files:**
- Modify: `submodules/ChatListUI/Sources/Node/ChatListNode.swift`
- Modify: `submodules/TelegramUI/Sources/CommandChatInputContextPanelNode.swift`
- Modify: `submodules/TelegramUI/Sources/ChatSearchResultsContollerNode.swift`
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/ListItems/PeerInfoScreenPersonalChannelItem.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatInlineSearchResultsListComponent/Sources/ChatInlineSearchResultsListComponent.swift`
- Modify: `submodules/TelegramUI/Components/Settings/ThemeAccentColorScreen/Sources/ThemeAccentColorControllerNode.swift`
- Modify: `submodules/SettingsUI/Sources/Themes/ThemePreviewControllerNode.swift`
- Modify: `submodules/SettingsUI/Sources/Text Size/TextSizeSelectionController.swift`
- Modify: `submodules/TelegramUI/Components/Settings/AutomaticBusinessMessageSetupScreen/Sources/QuickReplySetupScreen.swift`
- Modify: `submodules/TelegramUI/Components/Settings/AutomaticBusinessMessageSetupScreen/Sources/AutomaticBusinessMessageListItemComponent.swift`

**Step 1:** Remove API field/property/initializer parameter and forwarding closure in `ChatListNodeInteraction` and `ChatListNode`.

**Step 2:** Remove every `toggleArchivedFolderHiddenByDefault:` argument in all `ChatListNodeInteraction(...)` call sites.

**Step 3:** Run symbol scan to ensure zero references remain.

### Task 2: Remove `unarchiveChat` / `unarchivePeer` from panel interaction API

**Files:**
- Modify: `submodules/ChatPresentationInterfaceState/Sources/ChatPanelInterfaceInteraction.swift`
- Modify: `submodules/TelegramUI/Sources/Chat/ChatControllerLoadDisplayNode.swift`
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoScreen.swift`
- Modify: `submodules/TelegramUI/Components/PeerSelectionController/Sources/PeerSelectionControllerNode.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatRecentActionsController/Sources/ChatRecentActionsController.swift`
- Modify: `submodules/AttachmentUI/Sources/AttachmentPanel.swift`

**Step 1:** Delete `unarchiveChat` / `unarchivePeer` members and initializer parameters from `ChatPanelInterfaceInteraction`.

**Step 2:** Delete corresponding initializer arguments at every call site.

**Step 3:** Run symbol scan to ensure zero references remain.

### Task 3: Remove archive settings API surface from shared context (chat archive domain)

**Files:**
- Modify: `submodules/AccountContext/Sources/AccountContext.swift`
- Modify: `submodules/TelegramUI/Sources/SharedAccountContext.swift`
- Modify: `submodules/TelegramUI/Components/Settings/ArchiveInfoScreen/Sources/ArchiveInfoScreen.swift`

**Step 1:** Delete `makeArchiveSettingsController` interface method and implementation.

**Step 2:** Remove/replace `ArchiveInfoScreen` action that calls removed method.

**Step 3:** Run symbol scan to ensure no chat-archive settings API references remain.

### Task 4: Verification

**Files:**
- N/A (commands only)

**Step 1:** Run targeted scans:
- `rg -n "toggleArchivedFolderHiddenByDefault|unarchiveChat|unarchivePeer|makeArchiveSettingsController" submodules`

**Step 2:** Run whitespace check:
- `git diff --check -- <changed-files>`

**Step 3:** Document environment limits (e.g. missing Bazel) and summarize residual risks.
