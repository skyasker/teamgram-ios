# Remove Bots Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove bot support end-to-end while keeping bot accounts/messages visible as normal users.

**Architecture:** Delete bot-only protocol/model/engine/UI pieces; for shared modules, remove bot-specific branches and entry points. Preserve generic message rendering and peer handling.

**Tech Stack:** Swift, Bazel build system, TelegramCore/TelegramUI.

### Task 1: Inventory bot-only modules and entry points

**Files:**
- Modify: `docs/plans/2026-01-20-remove-bots.md`

**Step 1: Write the failing test**
Not applicable.

**Step 2: Run test to verify it fails**
Not applicable.

**Step 3: Write minimal implementation**
- Use `rg -n "\\b[Bb]ot\\b|bot(s)?" Telegram submodules -g"*.swift"` to list bot references.
- Identify bot-only modules (UI, engine, protocol) vs shared modules with bot branches.
- Append the identified module list and planned deletions to this plan.

**Inventory (initial, to refine during implementation):**
- UI entry points / screens:
  - `submodules/TelegramUI/Sources/CommandChatInputContextPanelNode.swift`
  - `submodules/TelegramUI/Sources/ChatControllerDisplayBusinessBotMessageTooltip.swift`
  - `submodules/TelegramUI/Components/Settings/BotSettingsScreen/Sources/BotSettingsScreen.swift`
  - `submodules/TelegramUI/Components/Settings/BotSettingsScreen/Sources/BotListSettingsScreen.swift`
  - `submodules/TelegramUI/Components/Settings/ChatbotSetupScreen/Sources/ChatbotSetupScreen.swift`
  - `submodules/PeerInfoUI/Sources/ChannelAdminAddBotFooterItem.swift`
  - `submodules/TelegramUI/Components/EntityKeyboard/Sources/EntityKeyboardBottomPanelComponent.swift`
  - `submodules/TelegramUI/Sources/VerticalListContextResultsChatInputPanelButtonItem.swift`
- Legacy bot markup/models:
  - `submodules/LegacyComponents/Sources/TGBotInfo.m`
  - `submodules/LegacyComponents/Sources/TGBotReplyMarkup*.m`
  - `submodules/LegacyComponents/Sources/TGBotContextResultAttachment.m`
  - `submodules/LegacyComponents/Sources/TGBotComandInfo.m`
  - `submodules/LegacyComponents/Sources/TGMessageEntityBotCommand.m`
  - `submodules/LegacyComponents/PublicHeaders/LegacyComponents/TGBot*.h`
  - `submodules/LegacyComponents/PublicHeaders/LegacyComponents/TGMessageEntityBotCommand.h`
- Engine/Core (likely bot-only logic):
  - `submodules/TelegramCore/Sources/TelegramEngine/Messages/RequestChatContextResults.swift`
  - `submodules/TelegramCore/Sources/TelegramEngine/Messages/PreparedInlineMessages.swift`
  - `submodules/TelegramCore/Sources/TelegramEngine/Messages/OutgoingMessageWithChatContextResult.swift`
  - `submodules/TelegramCore/Sources/TelegramEngine/Messages/TelegramEngineMessages.swift`
  - `submodules/TelegramCore/Sources/State/UpdateMessageService.swift`
  - `submodules/TelegramCore/Sources/State/PendingMessageManager.swift`
  - `submodules/TelegramCore/Sources/State/AccountViewTracker.swift`
  - `submodules/TelegramCore/FlatSerialization/Models/TelegramUser.fbs`
  - `submodules/AccountContext/Sources/AccountContext.swift`
  - `submodules/AccountContext/Sources/RemovedFeaturePlaceholders.swift`
- Protocol layer:
  - `submodules/TelegramApi/Sources/Api*.swift`
  - `submodules/TelegramApi/Sources/SecretApiLayer*.swift`
- Assets to delete after UI removal:
  - `submodules/TelegramUI/Resources/Animations/input_anim_botToKey.json`
  - `submodules/TelegramUI/Resources/Animations/input_anim_keyToBot.json`
  - `submodules/TelegramUI/Resources/Animations/BotEmoji.tgs`
  - `submodules/TelegramUI/Images.xcassets/**/Bot*.imageset`

**Step 4: Run tests to verify they pass**
Not applicable.

**Step 5: Commit**
Skip (user did not request commit).

### Task 2: Remove bot entry points in UI

**Files:**
- Modify: `submodules/TelegramUI/**` (exact files recorded during Task 1)

**Step 1: Write the failing test**
Not applicable.

**Step 2: Run test to verify it fails**
Not applicable.

**Step 3: Write minimal implementation**
- Remove bot command suggestions, inline bot results UI, bot menus, bot profile actions.
- Remove bot keyboard/callback UI, replacing with no-op or normal message rendering if shared.

**Step 4: Run tests to verify they pass**
Not applicable.

**Step 5: Commit**
Skip (user did not request commit).

### Task 3: Remove bot logic from engine/services

**Files:**
- Modify: `submodules/TelegramCore/**`, `submodules/AccountContext/**`, `submodules/TelegramEngine/**`

**Step 1: Write the failing test**
Not applicable.

**Step 2: Run test to verify it fails**
Not applicable.

**Step 3: Write minimal implementation**
- Remove bot discovery/search, bot command caches, inline query pipelines, bot start/stop logic.
- Remove bot-only update handlers and services.

**Step 4: Run tests to verify they pass**
Not applicable.

**Step 5: Commit**
Skip (user did not request commit).

### Task 4: Remove bot protocol/model types

**Files:**
- Modify: `submodules/TelegramCore/**`, `submodules/Postbox/**`, `submodules/Api/**`

**Step 1: Write the failing test**
Not applicable.

**Step 2: Run test to verify it fails**
Not applicable.

**Step 3: Write minimal implementation**
- Remove bot flags/permissions, bot command types, inline query/result types, callback query types.
- Ensure generic message and peer types remain intact.

**Step 4: Run tests to verify they pass**
Not applicable.

**Step 5: Commit**
Skip (user did not request commit).

### Task 5: Build and smoke-check

**Files:**
- None

**Step 1: Write the failing test**
Not applicable.

**Step 2: Run test to verify it fails**
Not applicable.

**Step 3: Write minimal implementation**
- Run build:
  `python3 build-system/Make/Make.py \
    --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
    --bazelUserRoot="/Users/xsun/x/apple/teamgram-ios/tmp/bazel-user-root" \
    build \
    --configurationPath=build-system/template_minimal_development_configuration.json \
    --xcodeManagedCodesigning \
    --buildNumber=100001 \
    --configuration=debug_sim_arm64`

**Step 4: Run tests to verify they pass**
Build should succeed. Manually confirm bot accounts/messages render as normal users and no bot-specific UI remains.

**Step 5: Commit**
Skip (user did not request commit).
