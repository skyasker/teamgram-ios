I'm using the writing-plans skill to create the implementation plan.

# Remove forum chat list location Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove `ChatListControllerLocation.forum` from ChatListUI so the controller only drives `.chatList(groupId:)` and `.savedMessagesChats`, then adapt all downstream callers to the simplified API.

**Architecture:** Keep the chat list controller rooted in the global chat list (and the saved messages shortcut) by collapsing inline stacks, search filters, and reorder/pinned-handling logic that relied on the forum context. All UI components should now treat every peer as part of a single chat list, so no `.forum`-specific navigation, second controllers, or reveal actions remain.

**Tech Stack:** Swift + AsyncDisplayKit/Display, SignalKit, AccountContext/TelegramUI glue, built with Bazel.

---

### Task 1: Remove the `.forum` location and adjust upstream callers

**Files:**
- Modify: `submodules/AccountContext/Sources/ChatListController.swift:1-40`
- Modify: `submodules/AccountContext/Sources/AccountContext.swift:885-940`
- Modify: `submodules/TelegramUI/Sources/SharedAccountContext.swift:1324-1345`
- Modify: `submodules/TelegramUI/Sources/ChatControllerOpenPeer.swift:200-230`
- Modify: `submodules/TelegramUI/Sources/ChatController.swift:4840-4880`
- Modify: `submodules/TelegramUI/Components/PeerSelectionController/Sources/PeerSelectionController.swift:1-220` and `PeerSelectionControllerNode.swift:100-240` (plus any call-sites that pass `forumPeerId`)

**Step 1:** In `ChatListControllerLocation`, delete `case forum(peerId: EnginePeer.Id)` and any documentation referencing forum-only flows so that the public enum only exposes `.chatList(groupId: EngineChatList.Group)` and `.savedMessagesChats`. This removes the old initializer branches and simplifies `Equatable`/`switch` handling.

**Step 2:** In `AccountContext.makeChatListController` and the `PeerSelectionControllerParams`/implementation, drop the `forumPeerId` parameter and any logic that translated a forum into a special controller location. Always pass a chat-list location (for example `.chatList(groupId: .root)`) from peer-selection and other helper factories.

**Step 3:** Update every cross-module caller of `makeChatListController(... location: .forum(...))` (notably `ChatControllerOpenPeer.swift` and `ChatController.swift`) to fall back to a chat-list route: either push the root chat list controller and rely on navigation to the peer, or open the peer directly without resurfacing a dedicated forum list. Remove any intermediate “inline stack for forum threads” calls so the new flow is purely chat-based.

**Step 4:** Re-run the new compiler surface check by building TelegramUI so these API changes propagate cleanly: `bazel build //submodules/TelegramUI:TelegramUI` (expected: PASS).

**Step 5:** Commit this portion of the work (`git add docs/plans/2026-02-25-remove-forum-location.md && git commit ...`).

### Task 2: Strip `.forum` branches from `ChatListController` and its container node

**Files:**
- Modify: `submodules/ChatListUI/Sources/ChatListController.swift:1-1900`
- Modify: `submodules/ChatListUI/Sources/ChatListControllerNode.swift:1-360`
- Modify: `submodules/ChatListUI/Sources/ChatListContainerItemNode.swift:1-320`
- Modify: `submodules/ChatListUI/Sources/ChatListEmptyNode.swift:1-260`

**Step 1:** Remove the `forumChannelTracker` property and its initialization in the controller initializer; adjust the title/tabBar setup so only `.chatList` handles the “Chats” tab, and `.savedMessagesChats` keeps its empty title. Delete the `.forum` branch from the top-level switches (plain title, editing/compose buttons, tab bar badge, inline search filter) so they no longer reference a non-existent location.

**Step 2:** In `ChatListController` methods that build inline stacks (`setInlineChatList`, `makeInlineChatList`, inline navigation for thread subjects, and the empty-state callbacks), delete the `.forum` conditionals. The inline stack should now only support `.chatList` and `nil`, so remove the trigger that used `ForumChannelTopics` and the empty `secondaryEmptyAction` that pushed a thread-specific chat controller.

**Step 3:** Update `ChatListControllerNode` and `ChatListContainerItemNode` to stop treating `.forum` specially: drop the subject enumeration that handled a `forum` general thread header, remove the “open thread” secondary action, and ensure background colors/layout only differ between `.chatList` and `.savedMessagesChats`. The inline pan recognizer logic also no longer needs to gate on `.forum`.

**Step 4:** Adjust `ChatListEmptyNode` so it only renders the default chat empty states (remove `case .forum`). This includes any string selection or placeholder that previously mentioned “forum threads.”

### Task 3: Remove `.forum` handling from nodes, entries, and search panes

**Files:**
- Modify: `submodules/ChatListUI/Sources/Node/ChatListNode.swift:2200-3600`
- Modify: `submodules/ChatListUI/Sources/Node/ChatListNodeEntries.swift:1-820`
- Modify: `submodules/ChatListUI/Sources/Node/ChatListNodeLocation.swift:1-220`
- Modify: `submodules/ChatListUI/Sources/Node/ChatListItem.swift:300-2200`
- Modify: `submodules/ChatListUI/Sources/ChatListSearchContainerNode.swift:60-420`
- Modify: `submodules/ChatListUI/Sources/ChatListSearchListPaneNode.swift:360-460`
- Modify: `submodules/ChatListUI/Sources/ChatListSearchPaneContainerNode.swift:360-460`
- Modify: `submodules/ChatListUI/Sources/ChatListSearchPaneContainerNode.swift:120-220` (if there are additional `.forum` cases)

**Step 1:** In `ChatListNode`, remove every `case .forum` branch from `switch location` statements that update peer activities, reorder pinned items, enable inline navigation, or adjust `selectedPeerIds`. Clean up `mappedInsertEntries`, `mappedUpdateEntries`, and `mappedChatListNodeViewListTransition` so they no longer inspect `ChatListNodeLocation.forum` or expect thread-specific indexes; all transitions should operate on the global chat list view.

**Step 2:** In `ChatListNodeEntries` and `ChatListNodeLocation`, delete the helper cases that mapped forum thread indexes to `ChatListNodeEntryId`/`ChatListNodeLocation` (e.g., remove the `.forum` payload in `ChatListNodeLocation`) and ensure `chatListNodeEntriesForView` only constructs entries for `.chatList` or saved-messages rows.

**Step 3:** In `ChatListItem`, drop the reveal/action sections that keyed off `case .forum` (left/right reveal options, failure handling, threaded topic UI). All items now treat their location as `.chatList` or saved messages, so clean up any `if case .forum` statements and remove topic-specific UI toggles.

**Step 4:** Update search nodes (`ChatListSearchContainerNode`, `ChatListSearchListPaneNode`, `ChatListSearchPaneContainerNode`) so the background color, available filters, and inline pane selection only respond to `.chatList` vs `.savedMessagesChats`. Remove the `.forum` case from their `switch` statements and make search filters default to the chats filters we already use for the main tab.

**Step 5:** After these node/entry edits, rebuild ChatListUI to confirm no forum branches remain: `bazel build //submodules/ChatListUI:ChatListUI` (expected: PASS).

**Step 6:** Commit the ChatListUI changes (`git add submodules/ChatListUI/... && git commit -m "refactor: drop forum chat list branch"`).

---

Plan complete and saved to `docs/plans/2026-02-25-remove-forum-location.md`. To execute it, open a new session on the same feature branch and use superpowers:executing-plans for batch execution with checkpoints. Want me to proceed in a new session?
