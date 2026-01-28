# ChatListFilter Removal (ChatListUI) Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove ChatListFilter UI and all ChatListUI filter-specific code paths so the chat list behaves as if filters never existed.

**Architecture:** Collapse the chat list UI to a single list with no filter tabs, no filter state, and no filter-based empty states. Remove filter preset/edit UI files and any filter-specific data flow from ChatListController, ChatListControllerNode, and ChatListNode/ChatListNodeLocation. Update call sites that depend on the removed APIs.

**Tech Stack:** Swift, Bazel, AsyncDisplayKit, TelegramCore

### Task 1: Remove ChatListUI filter-specific files and build deps

**Files:**
- Delete: `submodules/ChatListUI/Sources/ChatListFilterPresetCategoryItem.swift`
- Delete: `submodules/ChatListUI/Sources/ChatListFilterPresetController.swift`
- Delete: `submodules/ChatListUI/Sources/ChatListFilterPresetListController.swift`
- Delete: `submodules/ChatListUI/Sources/ChatListFilterPresetListItem.swift`
- Delete: `submodules/ChatListUI/Sources/ChatListFilterPresetListSuggestedItem.swift`
- Delete: `submodules/ChatListUI/Sources/ChatListFilterTabContainerNode.swift`
- Delete: `submodules/ChatListUI/Sources/ChatListFilterTagSectionHeaderItem.swift`
- Delete: `submodules/ChatListUI/Sources/TabBarChatListFilterController.swift`
- Delete: `submodules/ChatListUI/Sources/ItemListFilterTitleInputItem.swift`
- Modify: `submodules/ChatListUI/BUILD`

**Step 1: Delete filter UI files**
- Remove the listed files from the repo.

**Step 2: Remove ChatListFilter UI dependency**
- In `submodules/ChatListUI/BUILD`, drop the dependency on the filter header item module:
```bzl
# Remove this line from deps
"//submodules/ChatListFilterSettingsHeaderItem:ChatListFilterSettingsHeaderItem",
```

**Step 3: Verify no stray references**
Run: `rg -n "ChatListFilterPreset|ChatListFilterTabContainerNode|ChatListFilterTagSectionHeaderItem|TabBarChatListFilterController|ItemListFilterTitleInputItem" submodules/ChatListUI`
Expected: no matches.

### Task 2: Remove filter tabs and filter state from ChatListController

**Files:**
- Modify: `submodules/ChatListUI/Sources/ChatListController.swift`

**Step 1: Remove tab container fields**
Delete these stored properties and related state:
```swift
private let tabContainerNode: ChatListFilterTabContainerNode
private var tabContainerData: ([ChatListFilterTabEntry], Bool, Int32?)?
private let filterDisposable = MetaDisposable()
private let featuredFiltersDisposable = MetaDisposable()
private let isReorderingTabsValue = ValuePromise<Bool>(false)
```

**Step 2: Remove tab container setup and layout**
- Delete `ChatListFilterTabContainerNode` initialization and `tabsNode` usage.
- Remove layout code that positions/updates the tab container.

**Step 3: Remove filter actions and signals**
Delete methods and closures that depend on filters/tabs, e.g.:
```swift
private func selectTab(id: ChatListFilterTabEntryId) { ... }
private func shareFolder(filterId: Int32, data: ChatListFilterData, title: ChatFolderTitle) { ... }
```
Remove `tabSelected`, `tabRequestedDeletion`, `presentPremiumTip`, reorder callbacks, and all `updatedChatListFilters` / `currentChatListFilters` flows tied to tabs.

**Step 4: Ensure chat list uses a single context**
- Keep `primaryContext` only and remove any secondary filter context switching.
- After this step, `ChatListController` should only drive the main chat list, with no filter selection state.

### Task 3: Simplify ChatListControllerNode + ChatListContainerItemNode to single-list behavior

**Files:**
- Modify: `submodules/ChatListUI/Sources/ChatListControllerNode.swift`
- Modify: `submodules/ChatListUI/Sources/ChatListContainerItemNode.swift`
- Modify: `submodules/ChatListUI/Sources/ChatListEmptyNode.swift`

**Step 1: Remove filter enum and multi-item storage**
In `ChatListControllerNode.swift`, remove `ChatListContainerNodeFilter` and replace multi-node storage with a single node:
```swift
// Replace itemNodes + selectedId with a single item node
private var currentItemNodeValue: ChatListContainerItemNode?
```

**Step 2: Remove filter callbacks**
Update `ChatListContainerItemNode` init to drop filter params and callbacks:
```swift
init(
    context: AccountContext,
    controller: ChatListControllerImpl?,
    location: ChatListControllerLocation,
    chatListMode: ChatListNodeMode,
    previewing: Bool,
    isInlineMode: Bool,
    controlsHistoryPreload: Bool,
    presentationData: PresentationData,
    animationCache: AnimationCache,
    animationRenderer: MultiAnimationRenderer,
    becameEmpty: @escaping () -> Void,
    emptyAction: @escaping () -> Void,
    secondaryEmptyAction: @escaping () -> Void,
    openArchiveSettings: @escaping () -> Void,
    autoSetReady: Bool,
    isMainTab: Bool?
)
```
Update call sites accordingly.

**Step 3: Remove filter-specific empty state**
In `ChatListEmptyNode.swift`, remove the `.filter(showEdit:)` subject, its strings, and its animation:
```swift
enum Subject {
    case chats(hasArchive: Bool)
    case archive
    case forum(hasGeneral: Bool)
}
```
Ensure empty-node creation in `ChatListContainerItemNode` never references a filter.

### Task 4: Remove filter plumbing from ChatListNodeLocation + ChatListNode

**Files:**
- Modify: `submodules/ChatListUI/Sources/Node/ChatListNodeLocation.swift`
- Modify: `submodules/ChatListUI/Sources/Node/ChatListNode.swift`

**Step 1: Drop filter parameter from ChatListNodeLocation**
```swift
enum ChatListNodeLocation: Equatable {
    case initial(count: Int)
    case navigation(index: EngineChatList.Item.Index)
    case scroll(index: EngineChatList.Item.Index, sourceIndex: EngineChatList.Item.Index, scrollPosition: ListViewScrollPosition, animated: Bool)
}
```
Remove `chatListFilterPredicate` and all usage of `filterPredicate` in `chatListViewForLocation`.

**Step 2: Remove filter properties from ChatListNode**
- Remove `chatListFilter` storage and signals.
- Remove `updateFilter(_:)` and any filter sync logic.
- Remove filter-driven tag/status calculations by passing `nil` for `chatListFilters`.

**Step 3: Update ChatListNode init signature**
```swift
public init(
    context: AccountContext,
    location: ChatListControllerLocation,
    previewing: Bool,
    fillPreloadItems: Bool,
    mode: ChatListNodeMode,
    isPeerEnabled: ((EnginePeer) -> Bool)? = nil,
    theme: PresentationTheme,
    fontSize: PresentationFontSize,
    strings: PresentationStrings,
    dateTimeFormat: PresentationDateTimeFormat,
    nameSortOrder: PresentationPersonNameOrder,
    nameDisplayOrder: PresentationPersonNameOrder,
    animationCache: AnimationCache,
    animationRenderer: MultiAnimationRenderer,
    disableAnimations: Bool,
    isInlineMode: Bool,
    autoSetReady: Bool,
    isMainTab: Bool?
)
```
Update all call sites that pass `chatListFilter` (e.g., `ContactMultiselectionControllerNode`, `PeerSelectionControllerNode`).

### Task 5: Update external call sites and cleanup references

**Files (likely):**
- Modify: `submodules/TelegramUI/Sources/ContactMultiselectionControllerNode.swift`
- Modify: `submodules/TelegramUI/Components/PeerSelectionController/Sources/PeerSelectionController.swift`
- Modify: `submodules/TelegramUI/Components/PeerSelectionController/Sources/PeerSelectionControllerNode.swift`
- Modify: `submodules/SettingsUI/...` (chat list filters in selection flows)

**Step 1: Remove ChatListFilterTabContainerNode usage**
In `PeerSelectionController.swift`, delete the filter tabs UI block and references to `ChatListFilterTabContainerNode`.

**Step 2: Update ChatListNode creation**
- Remove `chatListFilter:` arguments at call sites.
- If `ChatListNodeMode.peers` still includes `chatListFilters`, pass `nil` and remove any UI that expects filter tabs.

### Task 6: Verification

**Step 1: Build ChatListUI**
Run: `bazel build //submodules/ChatListUI:ChatListUI`
Expected: build succeeds.

**Step 2: Build key dependents**
Run: `bazel build //submodules/TelegramUI:TelegramUI`
Expected: build succeeds.

**Step 3: Final grep sweep**
Run: `rg -n "ChatListFilter" submodules/ChatListUI submodules/TelegramUI`
Expected: no ChatListUI references; remaining hits (if any) only in non-ChatListUI domains you explicitly decided to keep.
