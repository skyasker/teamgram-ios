# ChatListFilter Client-Only Removal Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove all client-side ChatListFilter/Chat Folder UI and behavior so the app behaves as if filters never existed, while keeping core/engine data structures untouched.

**Architecture:** Strip filter tabs, filter presets, folder link sharing/preview, and folder update UI from ChatListUI/TelegramUI/InviteLinksUI/SettingsUI. Simplify chat list to a single list without filter predicates. Keep core/engine APIs intact but unused.

**Tech Stack:** Swift, Bazel, AsyncDisplayKit, TelegramCore

### Task 1: Delete ChatListUI filter UI files and update ChatListUI build deps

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

**Step 2: Remove filter dependencies from ChatListUI**
- In `submodules/ChatListUI/BUILD`, remove:
```bzl
"//submodules/ChatListFilterSettingsHeaderItem:ChatListFilterSettingsHeaderItem",
"//submodules/TelegramUI/Components/ChatFolderLinkPreviewScreen",
```

**Step 3: Clean ChatListUI doc list**
- Update `doc/ChatListUI.md` to remove the deleted filter-related file entries.

### Task 2: Remove ChatFolderLinkPreviewScreen module

**Files:**
- Delete: `submodules/TelegramUI/Components/ChatFolderLinkPreviewScreen/BUILD`
- Delete: `submodules/TelegramUI/Components/ChatFolderLinkPreviewScreen/Sources/ChatFolderLinkPreviewScreen.swift`
- Modify: `submodules/TelegramUI/BUILD`

**Step 1: Delete module files**
- Remove the ChatFolderLinkPreviewScreen module directory or its files.

**Step 2: Remove TelegramUI dependency**
- In `submodules/TelegramUI/BUILD`, remove:
```bzl
"//submodules/TelegramUI/Components/ChatFolderLinkPreviewScreen",
```

**Step 3: Remove imports/usage**
- Remove `import ChatFolderLinkPreviewScreen` and any uses in ChatListUI/TelegramUI files that referenced this screen.

### Task 3: Remove Chat Folder invite link UI from InviteLinksUI

**Files:**
- Delete: `submodules/InviteLinksUI/Sources/ItemListFolderInviteLinkItem.swift`
- Delete: `submodules/InviteLinksUI/Sources/ItemListFolderInviteLinkListItem.swift`
- Delete: `submodules/InviteLinksUI/Sources/FolderInviteLinkListController.swift`
- Modify: `submodules/InviteLinksUI/Sources/InviteLinkViewController.swift` (if it references folder link UI)

**Step 1: Delete folder invite list/item files**
- Remove the three folder-specific files.

**Step 2: Remove call sites**
- Remove any references to `FolderInviteLinkListController`, `ItemListFolderInviteLinkItem`, and `ItemListFolderInviteLinkListItem` in InviteLinksUI or other modules.

### Task 4: Simplify ChatListController and remove filter tabs

**Files:**
- Modify: `submodules/ChatListUI/Sources/ChatListController.swift`

**Step 1: Remove tab container state**
- Delete fields and signals related to filters/tabs:
```swift
private let tabContainerNode: ChatListFilterTabContainerNode
private var tabContainerData: ([ChatListFilterTabEntry], Bool, Int32?)?
private let filterDisposable = MetaDisposable()
private let featuredFiltersDisposable = MetaDisposable()
private let isReorderingTabsValue = ValuePromise<Bool>(false)
```

**Step 2: Remove tab initialization and layout**
- Delete initialization of `tabContainerNode`, `tabsNode`, layout updates, and reordering logic.

**Step 3: Remove filter actions and signals**
- Remove `selectTab`, `shareFolder`, `tabSelected`, `tabRequestedDeletion`, and all `currentChatListFilters` / `updatedChatListFilters` flows.

### Task 5: Collapse ChatListControllerNode/Container to single list

**Files:**
- Modify: `submodules/ChatListUI/Sources/ChatListControllerNode.swift`
- Modify: `submodules/ChatListUI/Sources/ChatListContainerItemNode.swift`
- Modify: `submodules/ChatListUI/Sources/ChatListEmptyNode.swift`

**Step 1: Remove filter enums and multi-node storage**
- Delete `ChatListContainerNodeFilter` and multi-node bookkeeping. Keep a single `ChatListContainerItemNode`.

**Step 2: Update ChatListContainerItemNode init**
- Remove `filter` and filter callbacks; keep a single list state:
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
- Update all call sites accordingly.

**Step 3: Remove filter empty state**
- In `ChatListEmptyNode`, remove `.filter` case and filter-specific strings/animations.

### Task 6: Remove filter predicates and filter state from ChatListNode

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
- Remove `chatListFilterPredicate` and filterPredicate usage in `chatListViewForLocation`.

**Step 2: Remove chatListFilter property**
- Delete `chatListFilter` storage, signals, and `updateFilter(_:)`.
- Remove any filter-driven tag/status calculations by passing `nil` for `chatListFilters`.

**Step 3: Update ChatListNode init signature and call sites**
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

### Task 7: Remove Chat Folder updates UI hooks

**Files:**
- Modify: `submodules/ChatListUI/Sources/Node/ChatListNode.swift`
- Modify: `submodules/ChatListUI/Sources/ChatListContainerItemNode.swift`
- Modify: `submodules/ChatListUI/Sources/ChatListSearchListPaneNode.swift`
- Modify: `submodules/ChatListUI/Sources/ChatListShimmerNode.swift`
- Modify: `submodules/TelegramUI/Sources/ChatSearchResultsContollerNode.swift`
- Modify: `submodules/TelegramUI/Sources/CommandChatInputContextPanelNode.swift`
- Modify: `submodules/TelegramUI/Components/Settings/AutomaticBusinessMessageSetupScreen/Sources/QuickReplySetupScreen.swift`
- Modify: `submodules/TelegramUI/Components/Settings/AutomaticBusinessMessageSetupScreen/Sources/AutomaticBusinessMessageListItemComponent.swift`
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/ListItems/PeerInfoScreenPersonalChannelItem.swift`
- Modify: `submodules/TelegramUI/Components/Settings/ThemeAccentColorScreen/Sources/ThemeAccentColorControllerNode.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatInlineSearchResultsListComponent/Sources/ChatInlineSearchResultsListComponent.swift`

**Step 1: Remove ChatFolderUpdates polling**
- Delete `pollChatFolderUpdates` and `subscribedChatFolderUpdates` usage in ChatListNode/ChatListContainerItemNode.

**Step 2: Remove interaction callbacks**
- Remove `openChatFolderUpdates` and `hideChatFolderUpdates` from `ChatListNodeInteraction` and update all call sites listed above.

### Task 8: Update TelegramUI/AccountContext call sites that used ChatListFilter

**Files (update as needed):**
- Modify: `submodules/TelegramUI/Components/PeerSelectionController/Sources/PeerSelectionController.swift`
- Modify: `submodules/TelegramUI/Components/PeerSelectionController/Sources/PeerSelectionControllerNode.swift`
- Modify: `submodules/TelegramUI/Sources/ContactMultiselectionControllerNode.swift`
- Modify: `submodules/AccountContext/Sources/ContactMultiselectionController.swift`
- Modify: `submodules/TelegramUI/Sources/ChatController.swift`
- Modify: `submodules/TelegramUI/Sources/Chat/ChatControllerLoadDisplayNode.swift`

**Step 1: Remove filter tab UI in peer selection**
- Delete `ChatListFilterTabContainerNode` usage and selection logic.

**Step 2: Update ChatListNode construction**
- Remove `chatListFilter:` parameters and any filter predicates.

**Step 3: Remove currentChatListFilter from ChatController**
- Delete `currentChatListFilter` property and its usage for next-unread navigation.

**Step 4: Simplify ContactMultiselection**
- Remove `chatListFilters` property from `ContactMultiselectionController` and corresponding UI logic in `ContactMultiselectionControllerNode`.

### Task 9: Verification

**Step 1: Compile core UI**
Run:
```bash
bazel build //submodules/ChatListUI:ChatListUI
```
Expected: build succeeds.

**Step 2: Compile TelegramUI**
Run:
```bash
bazel build //submodules/TelegramUI:TelegramUI
```
Expected: build succeeds.

**Step 3: Full build (user-specified)**
Run:
```bash
python3 build-system/Make/Make.py \
    --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
    build \
    --configurationPath=build-system/template_minimal_development_configuration.json \
    --xcodeManagedCodesigning \
    --buildNumber=100001 \
    --configuration=debug_arm64
```
Expected: build succeeds.

**Step 4: Final grep sweep**
Run:
```bash
rg -n "ChatListFilter|ChatFolderLink|FolderInviteLink|ChatFolderUpdates" submodules/ChatListUI submodules/TelegramUI submodules/InviteLinksUI
```
Expected: no UI-side references remain.
