# TelegramCore ChatFolder/ChatListFilter Full Removal Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove TelegramCore-side ChatFolder/ChatListFilter business code so client behavior no longer includes folder/filter sync, APIs, or link/update flows.

**Architecture:** First remove external engine entry points and scheduled tasks, then remove internal sync/state plumbing and folder-link business models. Keep unrelated Postbox generic primitives unless they are no longer referenced. Verify with full-text sweeps over TelegramCore and dependent modules.

**Tech Stack:** Swift, Bazel BUILD targets, TelegramCore/Postbox.

### Task 1: Remove TelegramEngine public entry points

**Files:**
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Peers/TelegramEnginePeers.swift`

**Step 1: Remove chat filter APIs from TelegramEngine.Peers**
- Delete `requestUpdateChatListFilter`, `requestUpdateChatListFilterOrder`, `generateNewChatListFilterId`, `updateChatListFiltersInteractively`, `updateChatListFiltersDisplayTags`, `updatedChatListFilters`, `updatedChatListFiltersInfo`, `currentChatListFilters`.

**Step 2: Remove chat folder link/update APIs from TelegramEngine.Peers**
- Delete `exportChatFolder`, `getExportedChatFolderLinks`, `editChatFolderLink`, `deleteChatFolderLink`, `checkChatFolderLink`, `joinChatFolderLink`, `pollChatFolderUpdates`, `subscribedChatFolderUpdates`, `joinAvailableChatsInFolder`, `hideChatFolderUpdates`, `leaveChatFolder`, `requestLeaveChatFolderSuggestions`.

**Step 3: Remove enum cases that model folder navigation if no longer used**
- Remove `NextUnreadChannelLocation.folder` and its usage.

### Task 2: Remove TelegramCore filter/folder sync pipeline

**Files:**
- Modify: `submodules/TelegramCore/Sources/State/AccountTaskManager.swift`
- Modify: `submodules/TelegramCore/Sources/Account/AccountIntermediateState.swift`
- Modify: `submodules/TelegramCore/Sources/State/AccountStateManagementUtils.swift`
- Modify: `submodules/TelegramCore/Sources/Account/AccountManager.swift`
- Modify: `submodules/TelegramCore/Sources/SyncCore/SyncCore_Namespaces.swift`
- Modify: `submodules/TelegramCore/Sources/State/ManagedChatListHoles.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Data/ChatListData.swift`

**Step 1: Remove managed task startup**
- Delete `managedChatListFilters(...)` startup in `AccountTaskManager`.

**Step 2: Remove operation variants and handling**
- Delete `SyncChatListFilters`, `UpdateChatListFilterOrder`, `UpdateChatListFilter` operations and all handling in account state management.

**Step 3: Remove operation serialization tags/registration**
- Delete `SynchronizeChatListFiltersOperation` registration and tag namespace constants.

**Step 4: Remove preferences/state readers**
- Remove reads of `PreferencesKeys.chatListFilters` in TelegramCore state/data helpers.

### Task 3: Remove TelegramCore implementation files or blocks

**Files:**
- Modify/Delete: `submodules/TelegramCore/Sources/TelegramEngine/Peers/ChatListFiltering.swift`
- Modify/Delete: `submodules/TelegramCore/Sources/TelegramEngine/Peers/Communities.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Peers/InvitationLinks.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Peers/ChannelAdminEventLogs.swift`

**Step 1: Remove ChatListFiltering implementation**
- Delete file or remove all filter-related declarations and helper operations.

**Step 2: Remove ChatFolder link/update models and methods**
- Delete folder-link export/check/join/update flows and update consumers.

**Step 3: Remove joinedViaFolderLink payload fields**
- Remove this field from inviter/admin-log model mapping where safe.

### Task 4: Verification

**Step 1: Text sweep in source code**
Run: `rg -n -S "ChatListFilter|ChatFolder|FolderLink|joinedViaFolderLink" submodules/TelegramCore submodules/TelegramUI submodules/ChatListUI submodules/AccountContext --glob '!**/Localizable.strings'`
Expected: no business-code hits outside intentionally retained generic/legacy modules.

**Step 2: Build/query sanity**
Run: `python3 build-system/Make/Make.py --cacheDir=/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache query --configurationPath=build-system/template_minimal_development_configuration.json --xcodeManagedCodesigning --queryArgs "//submodules/TelegramCore:all"`
Expected: query succeeds.

**Step 3: Compile sanity (environment permitting)**
Run: `python3 build-system/Make/Make.py --cacheDir=/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache build --configurationPath=build-system/template_minimal_development_configuration.json --xcodeManagedCodesigning --buildNumber=100001 --configuration=debug_arm64 --target //submodules/TelegramCore:TelegramCore`
Expected: build succeeds or reports unrelated pre-existing environment blocker.
