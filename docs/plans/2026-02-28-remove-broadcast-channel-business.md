# Remove Broadcast Channel Business Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove broadcast-channel-specific product behavior while preserving supergroup behavior and core data compatibility.

**Architecture:** Keep core `TelegramChannel.info` compatibility at storage/network boundaries, but hard-disable broadcast business paths at creation, join-link, chat input, and peer info UI. Supergroup paths remain the only supported channel product flow.

**Tech Stack:** Swift, TelegramCore, TelegramUI, PeerInfoUI, JoinLinkPreviewUI, Bazel/Xcode.

### Task 1: Disable broadcast creation entrypoint

**Files:**
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Peers/ChannelCreation.swift`
- Modify: `submodules/TelegramUI/Sources/CreateChannelController.swift`

**Step 1: Remove broadcast flag create path in core**
- Convert `_internal_createChannel` to call supergroup creation.
- Keep API surface stable but force `channels.createChannel` flags to supergroup.

**Step 2: Route UI create flow to supergroup API**
- Change `createChannelController` completion path from `engine.peers.createChannel` to `engine.peers.createSupergroup`.

### Task 2: Disable broadcast join-link business

**Files:**
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Peers/JoinLink.swift`
- Modify: `submodules/JoinLinkPreviewUI/Sources/JoinLinkPreviewController.swift`
- Modify: `submodules/JoinLinkPreviewUI/Sources/JoinLinkPreviewPeerContentNode.swift`

**Step 1: Reject broadcast invites from engine layer**
- In `_internal_joinLinkInformation`, return `.invalidHash` for broadcast invite flags and broadcast peers.

**Step 2: Remove broadcast-only preview copy/branching**
- Force join-link preview rendering to group-only labels and group-only `TelegramChannelInfo` preview modeling.

### Task 3: Remove broadcast-only input panel behavior

**Files:**
- Modify: `submodules/TelegramUI/Sources/ChatInterfaceStateInputPanels.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatChannelSubscriberInputPanelNode/Sources/ChatChannelSubscriberInputPanelNode.swift`

**Step 1: Restrict broadcast chats to restricted panel**
- Replace broadcast input-branch with `ChatRestrictedInputPanelNode`.

**Step 2: Remove broadcast action branches from subscriber panel**
- Remove broadcast-specific loading delay, error strings, gift tooltip behavior, and join action path.

### Task 4: Remove broadcast-specific peer-info and subscription affordances

**Files:**
- Modify: `submodules/PeerInfoUI/Sources/ChannelMembersSearchController.swift`
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoMembers.swift`
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoScreen.swift`
- Modify: `submodules/TelegramCore/Sources/Utils/PeerUtils.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatAvatarNavigationNode/Sources/ChatAvatarNavigationNode.swift`

**Step 1: Normalize member labels to group semantics**
- Remove subscribers-title branch.

**Step 2: Remove broadcast stats/reactions-editing entrypoints**
- In `PeerInfoScreen`, no-op `openStats` for non-group channels.
- Return early in reactions setup for broadcast channels.
- Drop broadcast branch in editing items.

**Step 3: Remove subscription visual marker path**
- Force `Peer.isSubscription` false and always clear avatar star badge.

### Task 5: Verification and rollout safety

**Files:**
- Modify: `docs/plans/2026-02-28-remove-broadcast-channel-business.md`

**Step 1: Build verification**
- Run: `./build-input/bazel-8.4.2-darwin-arm64 build //submodules/TelegramUI:TelegramUI`
- Run: `xcodebuild -project Telegram/Telegram.xcodeproj -scheme Telegram -configuration Debug -destination 'generic/platform=iOS' build`
- Capture root-cause if environment prevents full compile.

**Step 2: Regression checklist**
- Verify supergroup creation works.
- Verify supergroup join-link preview and join request copy.
- Verify supergroup member/admin management pages still accessible.
- Verify supergroup stats entry still opens group stats.
