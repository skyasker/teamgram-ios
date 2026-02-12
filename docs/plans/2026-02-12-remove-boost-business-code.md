# Remove Boost Business Code Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove remaining boost-related business features, entry points, and restrictions from the app codebase.

**Architecture:** Keep protocol/data compatibility where needed for decoding, but remove boost feature flows from UI, controller interactions, and engine entry points. Delete standalone boost-only UI components and resources. Ensure remaining modules compile without boost-specific imports/calls.

**Tech Stack:** Swift, Bazel build graph, Telegram modular submodules.

### Task 1: Remove UI entry points to boost flows

**Files:**
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoScreen.swift`
- Modify: `submodules/TelegramUI/Sources/ChatController.swift`
- Modify: `submodules/TelegramUI/Components/ChatControllerInteraction/Sources/ChatControllerInteraction.swift`

**Step 1: Remove boost menu/actions from peer info and chat callbacks**
**Step 2: Remove now-unused boost status wiring in screen state**
**Step 3: Ensure interactions use no-op/fallback paths instead of boost controllers**

### Task 2: Remove boost restriction paths in chat input/reactions

**Files:**
- Modify: `submodules/ChatPresentationInterfaceState/Sources/ChatPresentationInterfaceState.swift`
- Modify: `submodules/TelegramUI/Sources/ChatController.swift`
- Modify: `submodules/TelegramUI/Sources/Chat/ChatControllerLoadDisplayNode.swift`
- Modify: `submodules/TelegramUI/Sources/ChatControllerOpenAttachmentMenu.swift`
- Modify: `submodules/TelegramUI/Components/MessageInputPanelComponent/Sources/MessageInputPanelComponent.swift`
- Modify: `submodules/TelegramCore/Sources/State/MessageReactions.swift`
- Modify: `submodules/TelegramUI/Components/PeerAllowedReactionsScreen/Sources/PeerAllowedReactionsScreen.swift`

**Step 1: Remove boost-to-unrestrict gate checks**
**Step 2: Drop boostRequired reaction/input panel cases**
**Step 3: Keep unrestricted behavior paths only**

### Task 3: Remove boost-only modules/resources and references

**Files:**
- Delete: `submodules/TelegramCore/Sources/State/ChannelBoost.swift`
- Delete: `submodules/TelegramCore/Sources/SyncCore/SyncCore_BoostCountMessageAttribute.swift`
- Delete: `submodules/PeerInfoUI/Sources/ChatUnrestrictBoostersItem.swift`
- Delete: `submodules/StatisticsUI/Sources/BoostLevelHeaderItem.swift`
- Delete: `submodules/StatisticsUI/Sources/BoostHeaderItem.swift`
- Delete: `submodules/StatisticsUI/Sources/BoostsTabsItem.swift`
- Delete: `submodules/TelegramUI/Components/Settings/BoostLevelIconComponent/Sources/BoostLevelIconComponent.swift`
- Modify BUILD files to drop deleted sources and targets.

**Step 1: Remove imports/usages of deleted symbols**
**Step 2: Update build targets and dependencies**
**Step 3: Delete boost-only assets under `submodules/TelegramUI/Images.xcassets/Chat/**/Boost*` and `Resources/Animations/BoostReplace.tgs`**

### Task 4: Verify and report

**Files:**
- Modify as needed from compiler errors.

**Step 1: Run targeted `rg` scans to confirm no boost business symbol remains in first-party feature paths**
**Step 2: Run a build or at least compile-check target(s)**
**Step 3: Summarize deletions and residual non-business `boost` references (e.g., third-party libs)**
