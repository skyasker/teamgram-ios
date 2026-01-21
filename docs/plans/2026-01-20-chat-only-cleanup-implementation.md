# Chat-Only Cleanup Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove all non-core features (calls, bots, mini apps, payments, gifts, stars, games, polls, stories, secret chats, premium, people nearby, watch) so the app is chat-only and never parses or displays removed data.

**Architecture:** Delete feature targets and sources from the Bazel graph first, then remove model/parsing/UI code paths. Treat removed feature updates as unsupported and drop them before they reach the UI. Keep core chat, emoji, stickers, reactions, themes, folders, and location messages.

**Tech Stack:** Swift/Objective-C, Bazel, iOS app targets.

## Notes
- There are no tests in this repo. Use `bazel build //Telegram:Telegram` as the primary verification step.
- When a removal touches shared models, update all references immediately or delete the usage.
- Keep logging redacted; do not log payloads from removed features.

### Task 1: Remove poll UI and ComposePollUI targets

**Files:**
- Delete: `submodules/ComposePollUI/BUILD`
- Delete: `submodules/ComposePollUI/Sources/*.swift`
- Delete: `submodules/TelegramUI/Components/Chat/ChatMessagePollBubbleContentNode/BUILD`
- Delete: `submodules/TelegramUI/Components/Chat/ChatMessagePollBubbleContentNode/Sources/*.swift`
- Delete: `submodules/TelegramUI/Components/Chat/PollBubbleTimerNode/BUILD`
- Delete: `submodules/TelegramUI/Components/Chat/PollBubbleTimerNode/Sources/*.swift`
- Modify: `submodules/TelegramUI/BUILD`
- Modify: `submodules/ChatListUI/BUILD`
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageBubbleItemNode/BUILD`
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageAttachedContentNode/BUILD`
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageJoinedChannelBubbleContentNode/BUILD`

**Step 1: Remove ComposePollUI dependency from TelegramUI**

Edit `submodules/TelegramUI/BUILD` and delete the ComposePollUI dep:

```python
        "//submodules/ComposePollUI:ComposePollUI",
```

**Step 2: Remove ComposePollUI dependency from ChatListUI**

Edit `submodules/ChatListUI/BUILD` and delete:

```python
        "//submodules/ComposePollUI",
```

**Step 3: Remove poll bubble deps from chat item components**

Edit `submodules/TelegramUI/Components/Chat/ChatMessageBubbleItemNode/BUILD` and delete:

```python
        "//submodules/TelegramUI/Components/Chat/ChatMessagePollBubbleContentNode",
```

Edit `submodules/TelegramUI/Components/Chat/ChatMessageAttachedContentNode/BUILD` and delete:

```python
        "//submodules/TelegramUI/Components/Chat/ChatMessagePollBubbleContentNode",
```

Edit `submodules/TelegramUI/Components/Chat/ChatMessageJoinedChannelBubbleContentNode/BUILD` and delete:

```python
        "//submodules/TelegramUI/Components/Chat/ChatMessagePollBubbleContentNode",
```

**Step 4: Delete poll UI modules**

Remove the files listed above for ComposePollUI and poll bubble nodes.

**Step 5: Build**

Run: `bazel build //Telegram:Telegram`
Expected: build may fail with missing poll symbols; proceed to next tasks and resolve.

### Task 2: Remove game and dice UI modules

**Files:**
- Delete: `submodules/GameUI/BUILD`
- Delete: `submodules/GameUI/Sources/*.swift`
- Delete: `submodules/TelegramUI/Components/Chat/ChatMessageGameBubbleContentNode/BUILD`
- Delete: `submodules/TelegramUI/Components/Chat/ChatMessageGameBubbleContentNode/Sources/*.swift`
- Delete: `submodules/TelegramUI/Components/Chat/ManagedDiceAnimationNode/BUILD`
- Delete: `submodules/TelegramUI/Components/Chat/ManagedDiceAnimationNode/Sources/*.swift`
- Delete: `Telegram/Telegram-iOS/Resources/Dice_Rolling.tgs`
- Modify: `submodules/TelegramUI/BUILD`
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageBubbleItemNode/BUILD`
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageAnimatedStickerItemNode/BUILD`

**Step 1: Remove GameUI and dice deps from TelegramUI**

Edit `submodules/TelegramUI/BUILD` and delete:

```python
        "//submodules/GameUI:GameUI",
        "//submodules/TelegramUI/Components/Chat/ManagedDiceAnimationNode",
        "//submodules/TelegramUI/Components/Chat/ChatMessageGameBubbleContentNode",
```

**Step 2: Remove game/dice deps from chat components**

Edit `submodules/TelegramUI/Components/Chat/ChatMessageBubbleItemNode/BUILD` and delete:

```python
        "//submodules/TelegramUI/Components/Chat/ChatMessageGameBubbleContentNode",
```

Edit `submodules/TelegramUI/Components/Chat/ChatMessageAnimatedStickerItemNode/BUILD` and delete:

```python
        "//submodules/TelegramUI/Components/Chat/ManagedDiceAnimationNode",
```

**Step 3: Delete game/dice UI modules and resource**

Remove the files listed above.

**Step 4: Build**

Run: `bazel build //Telegram:Telegram`
Expected: build may fail with missing game/dice symbols; continue to core removals.

### Task 3: Remove premium UI and premium assets

**Files:**
- Delete: `submodules/PremiumUI/BUILD`
- Delete: `submodules/PremiumUI/Sources/*.swift`
- Delete: `submodules/PremiumUI/SourcesStub/PremiumUIStub.swift`
- Delete: `Telegram/Telegram-iOS/Premium.alticon/*`
- Delete: `Telegram/Telegram-iOS/PremiumBlack.alticon/*`
- Delete: `Telegram/Telegram-iOS/PremiumTurbo.alticon/*`
- Delete: `submodules/TelegramUI/Resources/Animations/Premium*.tgs`
- Modify: `Telegram/BUILD`
- Modify: `submodules/TelegramUI/BUILD`
- Modify: `submodules/PeerInfoUI/BUILD`
- Modify: `submodules/StickerPackPreviewUI/BUILD`
- Modify: `submodules/FeaturedStickersScreen/BUILD`
- Modify: `submodules/StatisticsUI/BUILD`
- Modify: `submodules/TelegramUI/Components/Chat/ChatEmptyNode/BUILD`
- Modify: `submodules/ReactionSelectionNode/BUILD`
- Modify: `submodules/TelegramUI/Components/Settings/*/BUILD` (peer name color, wallpaper screens, etc.)

**Step 1: Remove premium app icons/resources from Telegram build**

Edit `Telegram/BUILD` and delete the premium icon entries and PremiumUI resources:

```python
    "Premium",
    "PremiumBlack",
    "PremiumTurbo",

    "//submodules/PremiumUI:PremiumUIResources",
```

**Step 2: Remove PremiumUI dependency edges**

Edit each BUILD file listed above and delete any `//submodules/PremiumUI...` deps.

Example removal in `submodules/TelegramUI/BUILD`:

```python
        "//submodules/PremiumUI:PremiumUI",
```

Example removal in `submodules/ReactionSelectionNode/BUILD`:

```python
        "//submodules/TelegramUI/Components/Premium/PremiumStarComponent",
```

**Step 3: Delete PremiumUI and premium-only assets**

Remove the PremiumUI sources and premium icon/animation assets listed above.

**Step 4: Build**

Run: `bazel build //Telegram:Telegram`
Expected: build may fail in premium-gated code; continue to core gating removals.

### Task 4: Remove web app / mini app (WebUI) stubs and entry points

**Files:**
- Delete: `submodules/WebUI/BUILD`
- Delete: `submodules/WebUI/Sources/*.swift`
- Delete: `submodules/WebUI/SourcesStub/WebUIStub.swift`
- Delete: `submodules/TelegramUI/Sources/Chat/ChatControllerOpenWebApp.swift`
- Modify: `submodules/TelegramUI/BUILD`
- Modify: `submodules/AccountContext/Sources/RemovedFeaturePlaceholders.swift`

**Step 1: Remove WebUI dep**

Edit `submodules/TelegramUI/BUILD` and remove any `//submodules/WebUI` deps if present.

**Step 2: Remove WebUI stubs and entry points**

Delete WebUI files and `ChatControllerOpenWebApp.swift`.

**Step 3: Remove attach menu bot/web app placeholders**

Edit `submodules/AccountContext/Sources/RemovedFeaturePlaceholders.swift` and delete:

```swift
public struct BotApp: Equatable { ... }
public struct AttachMenuBot: Equatable { ... }
public struct AttachMenuBots: Codable, Equatable { ... }
```

Also delete any leftover WebApp-related types in that file.

**Step 4: Build**

Run: `bazel build //Telegram:Telegram`
Expected: build may fail where WebApp types were referenced; fix in later tasks.

### Task 5: Remove bots and bot UI assets

**Files:**
- Delete: `submodules/PeerInfoUI/Sources/ChannelAdminAddBotFooterItem.swift`
- Delete: `submodules/TelegramUI/Sources/ChatControllerDisplayBusinessBotMessageTooltip.swift`
- Delete: `submodules/LegacyComponents/PublicHeaders/LegacyComponents/TGBot*.h`
- Delete: `submodules/LegacyComponents/Sources/TGBot*.m`
- Delete: `submodules/TelegramUI/Resources/Animations/input_anim_keyToBot.json`
- Delete: `submodules/TelegramUI/Resources/Animations/BotEmoji.tgs`

**Step 1: Remove bot UI sources and legacy bot headers**

Delete the files listed above.

**Step 2: Build**

Run: `bazel build //Telegram:Telegram`
Expected: build may fail at call sites; remove references in following tasks.

### Task 6: Remove people nearby

**Files:**
- Delete: `submodules/PeersNearbyUI/BUILD`
- Delete: `submodules/PeersNearbyUI/Sources/*.swift`
- Delete: `submodules/PeersNearbyIconNode/BUILD`
- Delete: `submodules/PeersNearbyIconNode/Sources/*.swift`
- Delete: `submodules/AccountContext/Sources/PeersNearbyManager.swift`
- Delete: `submodules/TelegramUI/Sources/PeersNearbyManager.swift`
- Modify: `submodules/TelegramUI/BUILD`
- Modify: `submodules/TelegramPermissionsUI/BUILD`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/TelegramEngine.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/PeersNearby/*.swift`
- Modify: `submodules/TelegramCore/Sources/Account/AccountIntermediateState.swift`
- Modify: `submodules/TelegramCore/Sources/State/AccountStateManagementUtils.swift`
- Modify: `submodules/TelegramCore/Sources/State/AccountStateManager.swift`
- Modify: `submodules/TelegramCore/Sources/SyncCore/SyncCore_Namespaces.swift`

**Step 1: Remove PeersNearby deps from BUILD files**

Edit `submodules/TelegramUI/BUILD` and delete:

```python
        "//submodules/PeersNearbyIconNode:PeersNearbyIconNode",
        "//submodules/PeersNearbyUI:PeersNearbyUI",
```

Edit `submodules/TelegramPermissionsUI/BUILD` and delete:

```python
        "//submodules/PeersNearbyIconNode:PeersNearbyIconNode",
```

**Step 2: Delete PeersNearby modules and managers**

Remove the PeersNearby UI and manager files listed above.

**Step 3: Remove engine/state hooks**

In `TelegramEngine.swift`, delete the `peersNearby` property.

In `AccountIntermediateState.swift`, remove:
- `case UpdatePeersNearby([PeerNearby])`
- fields and helpers for `updatedPeersNearby`

In `AccountStateManagementUtils.swift` and `AccountStateManager.swift`, remove peers-nearby update handling.

In `SyncCore_Namespaces.swift`, delete the `peersNearby` preferences key.

**Step 4: Build**

Run: `bazel build //Telegram:Telegram`
Expected: build errors should now point to remaining peers-nearby references.

### Task 7: Remove secret chats end-to-end

**Files:**
- Delete: `submodules/TelegramCore/Sources/SecretChats/*.swift`
- Delete: `submodules/TelegramApi/Sources/SecretApiLayer*.swift`
- Delete: `submodules/EncryptionKeyVisualization/*`
- Delete: `submodules/PeerInfoUI/Sources/SecretChat*.swift`
- Delete: `submodules/LegacyComponents/Sources/TGSecretTimer*.*`
- Delete: `submodules/LegacyComponents/PublicHeaders/LegacyComponents/TGSecretTimer*.h`
- Modify: `submodules/TelegramCore/Sources/Account/Account.swift`
- Modify: `submodules/TelegramCore/Sources/Account/AccountIntermediateState.swift`
- Modify: `submodules/TelegramCore/Sources/State/AccountStateManagementUtils.swift`
- Modify: `submodules/TelegramCore/Sources/UpdatePeers.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Messages/*.swift` (secret-chat branches)

**Step 1: Delete secret chat modules and UI**

Remove the files listed above.

**Step 2: Remove secret chat state handling**

In `Account.swift`, remove managed secret chat operations:

```swift
managedSecretChatOutgoingOperations(...)
```

In `AccountIntermediateState.swift` and `AccountStateManagementUtils.swift`, delete secret-chat update cases (`UpdateSecretChat`, `AddSecretMessages`, `ReadSecretOutbox`) and any branches guarded by `Namespaces.Peer.SecretChat`.

In `UpdatePeers.swift`, remove the `Namespaces.Peer.SecretChat` case.

**Step 3: Build**

Run: `bazel build //Telegram:Telegram`
Expected: build errors should identify any remaining secret-chat references.

### Task 8: Remove games/polls/dice from core models and parsing

**Files:**
- Delete: `submodules/TelegramCore/Sources/SyncCore/SyncCore_TelegramMediaGame.swift`
- Delete: `submodules/TelegramCore/Sources/SyncCore/SyncCore_TelegramMediaPoll.swift`
- Delete: `submodules/TelegramCore/Sources/SyncCore/SyncCore_TelegramMediaDice.swift`
- Delete: `submodules/TelegramCore/Sources/ApiUtils/TelegramMediaGame.swift`
- Delete: `submodules/TelegramCore/Sources/ApiUtils/TelegramMediaPoll.swift`
- Modify: `submodules/TelegramCore/Sources/ApiUtils/StoreMessage_Telegram.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Messages/Media.swift`
- Modify: `submodules/TelegramCore/Sources/Account/AccountManager.swift`
- Modify: `submodules/TelegramCore/Sources/PendingMessages/PendingMessageUploadedContent.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Messages/Polls.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Messages/ForwardGame.swift`

**Step 1: Delete game/poll/dice model files**

Remove the SyncCore and ApiUtils files listed above.

**Step 2: Remove cases from EngineMedia**

Edit `TelegramEngine/Messages/Media.swift` and delete the `dice`, `game`, and `poll` cases and their switch branches.

**Step 3: Stop parsing game/poll/dice**

Edit `StoreMessage_Telegram.swift` and remove these cases:

```swift
case let .messageMediaGame(game):
case let .messageMediaPoll(poll, results):
case let .messageMediaDice(value, emoticon):
```

**Step 4: Remove registration and upload handling**

Edit `AccountManager.swift` to remove `declareEncodable` calls for the deleted media types.

Edit `PendingMessageUploadedContent.swift` to remove poll/dice upload handling branches.

**Step 5: Delete engine features**

Delete `Polls.swift` and `ForwardGame.swift` if no other references remain.

**Step 6: Build**

Run: `bazel build //Telegram:Telegram`
Expected: build errors should now be limited to remaining core removals.

### Task 9: Remove payments, gifts, stars, giveaways, paid content

**Files:**
- Delete: `submodules/TelegramCore/Sources/SyncCore/SyncCore_TelegramMediaInvoice.swift`
- Delete: `submodules/TelegramCore/Sources/SyncCore/SyncCore_TelegramMediaGiveaway*.swift`
- Delete: `submodules/TelegramCore/Sources/SyncCore/SyncCore_TelegramMediaPaidContent.swift`
- Modify: `submodules/TelegramCore/Sources/ApiUtils/StoreMessage_Telegram.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Messages/Media.swift`
- Modify: `submodules/TelegramCore/Sources/ApiUtils/TelegramMediaAction.swift`
- Modify: `submodules/TelegramCore/Sources/TelegramEngine/Messages/MediaArea.swift`
- Modify: `submodules/TelegramCore/Sources/SyncCore/SyncCore_TelegramMediaFile.swift`
- Delete: `submodules/TelegramUI/Components/Chat/ChatMessageGiveawayBubbleContentNode/Sources/ChatMessageGiveawayBubbleContentNode.swift`
- Delete: `submodules/TelegramUI/Components/PeerInfo/PeerInfoVisualMediaPaneNode/Sources/Gift*.swift`
- Delete: `submodules/TelegramUI/Resources/Animations/Gift*.tgs`
- Delete: `submodules/TelegramUI/Resources/Animations/Stars*.tgs`
- Delete: `submodules/TelegramUI/Images.xcassets/Bot Payments/*`

**Step 1: Delete payment/giveaway/paid content models**

Remove the SyncCore files listed above.

**Step 2: Remove media cases**

Edit `TelegramEngine/Messages/Media.swift` and delete `invoice`, `giveaway`, `giveawayResults`, and `paidContent` cases and branches.

**Step 3: Stop parsing payment/gift/star media**

Edit `StoreMessage_Telegram.swift` and remove `messageMediaInvoice`, `messageMediaGiveaway`, and gift/star media area parsing.

**Step 4: Remove gift/star actions and areas**

Edit `TelegramMediaAction.swift` and `MediaArea.swift` to delete gift/star-related enum cases.

**Step 5: Remove premium gifts sticker pack reference**

Edit `SyncCore_TelegramMediaFile.swift` to remove `premiumGifts` references.

**Step 6: Delete UI assets and components**

Remove gift/star UI components and assets listed above.

**Step 7: Build**

Run: `bazel build //Telegram:Telegram`
Expected: build errors should now focus on remaining bot/call/premium gating references.

### Task 10: Remove calls, voice chats, and residual call UI

**Files:**
- Delete: `submodules/PeerInfoUI/Sources/ItemListCallListItem.swift`
- Delete: `submodules/TelegramUI/Resources/Animations/TabCalls.json`
- Modify: `submodules/TelegramUI/Sources/FeatureStubs.swift`
- Modify: `submodules/TelegramCore/Sources/Account/AccountIntermediateState.swift`
- Modify: `submodules/TelegramCore/Sources/State/AccountStateManagementUtils.swift`

**Step 1: Delete residual call UI**

Remove the call list item and TabCalls animation.

**Step 2: Remove call stubs**

Edit `FeatureStubs.swift` and delete:

```swift
public struct CallListSettings { ... }
public final class PresentationCall { ... }
public struct PresentationCurrentCall { ... }
```

**Step 3: Remove call update handling**

In `AccountIntermediateState.swift` and `AccountStateManagementUtils.swift`, remove `UpdateCall`, `AddCallSignalingData`, and group call update branches.

**Step 4: Build**

Run: `bazel build //Telegram:Telegram`
Expected: build errors should now be limited to any leftover call references.

### Task 11: Remove Apple Watch targets/resources

**Files:**
- Delete: `Telegram/Watch/*`
- Modify: `submodules/TelegramUI/BUILD`
- Modify: `Telegram/BUILD`

**Step 1: Remove watch deps from TelegramUI**

Edit `submodules/TelegramUI/BUILD` and delete:

```python
        "//submodules/WatchCommon/Host:WatchCommon",
        "//submodules/WatchBridgeAudio:WatchBridgeAudio",
        "//submodules/WatchBridge:WatchBridge",
```

**Step 2: Remove watch targets/resources**

Delete the `Telegram/Watch` directory contents and any watch resources referenced in `Telegram/BUILD`.

**Step 3: Build**

Run: `bazel build //Telegram:Telegram`
Expected: build should succeed or expose remaining minor references.

### Task 12: Final cleanup and verification

**Files:**
- Modify: any remaining references from build errors

**Step 1: Resolve remaining compile errors**

Iterate on remaining compile errors by removing references to deleted features.

**Step 2: Final build**

Run: `bazel build //Telegram:Telegram`
Expected: build succeeds.

