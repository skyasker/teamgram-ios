# Remove Basic Group Business Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove `basic group` business paths (Telegram API `chat/*`) and keep group creation/management on `channel/*` only.

**Architecture:** Keep storage/schema compatibility for legacy peers, but hard-delete runtime business operations that depend on `messages.createChat`, `messages.addChatUser`, `messages.editChatAdmin`, `messages.migrateChat`. Route new group creation through supergroup (`channels.createChannel` with supergroup flag). UI creation flow and username validation paths must stop targeting `CloudGroup`.

**Tech Stack:** Swift, TelegramCore/TelegramUI, SwiftSignalKit, Postbox, Telegram API wrappers

### Task 1: Replace basic-group creation RPC with supergroup creation pipeline

**Files:**
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Peers/CreateGroup.swift`

**Step 1: Write a failing verification query**
Run: `rg -n "messages\.createChat" submodules/TelegramCore/Sources/TelegramEngine/Peers/CreateGroup.swift`
Expected: one or more hits (current basic-group RPC usage).

**Step 2: Implement channel-only creation**
- Remove `messages.createChat` invocation.
- Reuse `_internal_createSupergroup(...)` for group creation.
- Preserve invite result shape by reusing `_internal_addChannelMembers(...)` and mapping errors to `CreateGroupError`.
- Keep `CreateGroupResult` contract unchanged to avoid API churn.

**Step 3: Verify**
Run: `rg -n "messages\.createChat" submodules/TelegramCore/Sources/TelegramEngine/Peers/CreateGroup.swift`
Expected: no hits.

### Task 2: Delete basic-group member/admin/migration RPC business paths

**Files:**
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Peers/AddPeerMember.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Peers/PeerAdmins.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Peers/ConvertGroupToSupergroup.swift`

**Step 1: Write failing verification query**
Run:
- `rg -n "messages\.addChatUser" submodules/TelegramCore/Sources/TelegramEngine/Peers/AddPeerMember.swift`
- `rg -n "messages\.editChatAdmin" submodules/TelegramCore/Sources/TelegramEngine/Peers/PeerAdmins.swift`
- `rg -n "messages\.migrateChat" submodules/TelegramCore/Sources/TelegramEngine/Peers/ConvertGroupToSupergroup.swift`
Expected: each command has one or more hits.

**Step 2: Implement removals**
- `_internal_addGroupMember`: remove `TelegramGroup` RPC path, keep non-basic-group fallback behavior.
- `_internal_addGroupAdmin` / `_internal_removeGroupAdmin`: remove basic-group RPC path; make behavior explicitly unavailable.
- `_internal_convertGroupToSupergroup`: remove migrate RPC path; make behavior explicitly unavailable.

**Step 3: Verify**
Run same `rg` commands as Step 1.
Expected: no hits for all three RPC calls.

### Task 3: Remove basic-group creation entry from UI flow

**Files:**
- Modify: `submodules/TelegramUI/Sources/CreateGroupController.swift`

**Step 1: Write failing verification query**
Run:
- `rg -n "engine\.peers\.createGroup\(" submodules/TelegramUI/Sources/CreateGroupController.swift`
- `rg -n "Namespaces\.Peer\.CloudGroup" submodules/TelegramUI/Sources/CreateGroupController.swift`
Expected: one or more hits.

**Step 2: Implement channel-only UI flow**
- In `CreateGroupMode.generic`, use `createSupergroupSignal(...)` instead of `engine.peers.createGroup(...)`.
- In `.requestPeer(group)` branch, remove fallback to `createGroup(...)`; always use supergroup creation path.
- Replace username validation pseudo-domain peer namespace from `CloudGroup` to `CloudChannel`.

**Step 3: Verify**
Run same `rg` commands as Step 1.
Expected: no hits.

### Task 4: Keep create-channel UI preview and validation aligned to channel model

**Files:**
- Modify: `submodules/TelegramUI/Sources/CreateChannelController.swift`

**Step 1: Write failing verification query**
Run:
- `rg -n "PeerId\(namespace: Namespaces\.Peer\.CloudGroup" submodules/TelegramUI/Sources/CreateChannelController.swift`
Expected: one or more hits.

**Step 2: Implement alignment**
- Change username validation pseudo-domain from `CloudGroup` to `CloudChannel`.

**Step 3: Verify**
Run same `rg` command as Step 1.
Expected: no hits.

### Task 5: Compile and regression smoke checks

**Files:**
- Modify: none

**Step 1: Run static checks**
Run:
- `rg -n "messages\.(createChat|addChatUser|editChatAdmin|migrateChat)" submodules/TelegramCore/Sources/TelegramEngine/Peers`
Expected: no hits.

**Step 2: Run targeted build**
Run: `./build-input/bazel-8.4.2-darwin-arm64 build //submodules/TelegramCore:TelegramCore //submodules/TelegramUI:TelegramUI`
Expected: successful build.

**Step 3: Commit**
```bash
git add docs/plans/2026-02-28-remove-basic-group-business.md \
  submodules/TelegramCore/Sources/TelegramEngine/Peers/CreateGroup.swift \
  submodules/TelegramCore/Sources/TelegramEngine/Peers/AddPeerMember.swift \
  submodules/TelegramCore/Sources/TelegramEngine/Peers/PeerAdmins.swift \
  submodules/TelegramCore/Sources/TelegramEngine/Peers/ConvertGroupToSupergroup.swift \
  submodules/TelegramUI/Sources/CreateGroupController.swift \
  submodules/TelegramUI/Sources/CreateChannelController.swift

git commit -m "refactor: remove basic-group business paths and enforce channel-only group creation"
```
