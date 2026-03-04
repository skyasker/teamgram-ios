# TelegramUI Remove Bot Business Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove bot business behavior from `submodules/TelegramUI` while keeping cross-module compile compatibility.

**Architecture:** Keep shared/public API signatures that other modules depend on (`ChatControllerInteraction.sendBotCommand`, `activateSwitchInline`, `AccountContext.openWebApp`), but remove TelegramUI-side bot action dispatch, BotCommand interaction mapping, and switch-inline behavior. Then clean dead local branches/parameters where safe.

**Tech Stack:** Swift, AsyncDisplayKit/ComponentFlow stack, ripgrep-based verification + repository build check.

### Task 1: Capture failing verification baseline

**Files:**
- Verify: `submodules/TelegramUI/**`

1. Run scan for bot dispatch paths (`sendBotCommand` invocations, `.switchInline` handling, BotCommand tap mapping).
2. Save counts as failing baseline.

### Task 2: Remove BotCommand interaction mapping

**Files:**
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageTextBubbleContentNode/Sources/ChatMessageTextBubbleContentNode.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageAttachedContentNode/Sources/ChatMessageAttachedContentNode.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageJoinedChannelBubbleContentNode/Sources/ChatMessageJoinedChannelBubbleContentNode.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageActionBubbleContentNode/Sources/ChatMessageActionBubbleContentNode.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageFactCheckBubbleContentNode/Sources/ChatMessageFactCheckBubbleContentNode.swift`
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/ListItems/PeerInfoScreenCommentItem.swift`
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/ListItems/PeerInfoScreenContactInfoItem.swift`
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/ListItems/PeerInfoScreenLabeledValueItem.swift`

1. Remove `TelegramTextAttributes.BotCommand` from touch-highlight candidate lists.
2. Remove tap branches extracting `botCommand` attributes.
3. Keep non-bot actions unchanged.

### Task 3: Remove bot command dispatch calls

**Files:**
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageBubbleItemNode/Sources/ChatMessageBubbleItemNode.swift`
- Modify: `submodules/TelegramUI/Sources/ChatController.swift`

1. Remove direct calls to `controllerInteraction.sendBotCommand(...)`.
2. Remove `openBotCommand` forwarding to command dispatch; keep closure shape if required by external API.
3. Keep existing no-op sink closures for compatibility.

### Task 4: Remove switch-inline behavior in TelegramUI

**Files:**
- Modify: `submodules/TelegramUI/Sources/ChatPinnedMessageTitlePanelNode.swift`
- Modify: `submodules/TelegramUI/Sources/ChatController.swift`

1. Keep `.switchInline` switch case for exhaustiveness.
2. Convert `.switchInline` handling to no-op.
3. Convert `activateSwitchInline` implementation to no-op.

### Task 5: Clean dead local code where safe

**Files:**
- Modify only files touched above where compiler/local analysis shows dead branches.

1. Remove dead local variables/branches created by Task 2-4 edits.
2. Do not remove shared public API symbols required outside TelegramUI.

### Task 6: Verify

**Files:**
- Verify: `submodules/TelegramUI/**`

1. Re-run bot dispatch scans and ensure target patterns are removed.
2. Run project build/check command available in repo (or best-effort compile command) and fix compile errors in touched scope.
3. Provide residual list (if any) with reason (compatibility boundary).
