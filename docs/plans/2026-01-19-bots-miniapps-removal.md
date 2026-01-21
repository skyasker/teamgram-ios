# Bots + Mini Apps Removal Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove all bot UX and mini app/webview entry points while keeping core chat behavior intact.

**Architecture:** Delete bot-facing UI flows (input mode, inline results, bot auth prompts, bot settings) and mini app/webview launch hooks. Keep core message rendering and non-bot content paths unchanged.

**Tech Stack:** Swift, Bazel (Telegram iOS)

### Task 1: Remove bot input mode and bot accessory entry points

**Files:**
- Modify: `submodules/TelegramUI/Sources/ChatTextInputPanelNode.swift`
- Modify: `submodules/TelegramUI/Sources/ChatInterfaceInputContexts.swift`

**Step 1: Write the failing test**

No existing test harness. Skip.

**Step 2: Run test to verify it fails**

No test to run.

**Step 3: Write minimal implementation**

Remove `.bot` and `.botInput` handling so the input panel no longer exposes bot UI modes. Example edits:

```swift
// Remove .bot from input modes and switch cases
case .input, .silentPost, .commands, .scheduledMessages, .gift:
    ...

// Remove accessoryItems.append(.botInput(...))
```

**Step 4: Run test to verify it passes**

No test to run.

**Step 5: Commit**

```bash
git add submodules/TelegramUI/Sources/ChatTextInputPanelNode.swift \
  submodules/TelegramUI/Sources/ChatInterfaceInputContexts.swift

git commit -m "remove: bot input mode"
```

### Task 2: Remove inline bot results / webview opening in chat input panels

**Files:**
- Modify: `submodules/TelegramUI/Sources/VerticalListContextResultsChatInputContextPanelNode.swift`
- Modify: `submodules/TelegramUI/Sources/HorizontalListContextResultsChatInputContextPanelNode.swift` (if any bot/webview paths)

**Step 1: Write the failing test**

No existing test harness. Skip.

**Step 2: Run test to verify it fails**

No test to run.

**Step 3: Write minimal implementation**

Remove bot webview open calls and bot-specific context handling. Example:

```swift
// Remove or no-op openWebView for inline bot results
// interfaceInteraction.openWebView(...)
```

**Step 4: Run test to verify it passes**

No test to run.

**Step 5: Commit**

```bash
git add submodules/TelegramUI/Sources/VerticalListContextResultsChatInputContextPanelNode.swift \
  submodules/TelegramUI/Sources/HorizontalListContextResultsChatInputContextPanelNode.swift

git commit -m "remove: inline bot webview"
```

### Task 3: Remove attachment menu bot apps / mini apps

**Files:**
- Modify: `submodules/TelegramUI/Sources/ChatControllerOpenAttachmentMenu.swift`
- Delete: `submodules/TelegramUI/Sources/Chat/ChatControllerOpenWebApp.swift` (if unused after removal)
- Modify: `submodules/TelegramUI/Sources/Chat/ChatControllerLoadDisplayNode.swift` (if bot input types referenced)

**Step 1: Write the failing test**

No existing test harness. Skip.

**Step 2: Run test to verify it fails**

No test to run.

**Step 3: Write minimal implementation**

Remove `AttachmentButtonType.app`, `.bot` subject, attach menu bot loops, and webapp parameter creation. If `ChatControllerOpenWebApp.swift` becomes unused, delete it and remove any call sites.

**Step 4: Run test to verify it passes**

No test to run.

**Step 5: Commit**

```bash
git add submodules/TelegramUI/Sources/ChatControllerOpenAttachmentMenu.swift \
  submodules/TelegramUI/Sources/Chat/ChatControllerOpenWebApp.swift \
  submodules/TelegramUI/Sources/Chat/ChatControllerLoadDisplayNode.swift

git commit -m "remove: attach menu bot apps"
```

### Task 4: Remove bot auth prompts and bot management panels

**Files:**
- Delete: `submodules/TelegramUI/Sources/ChatMessageActionUrlAuthController.swift`
- Delete: `submodules/TelegramUI/Sources/ChatManagingBotTitlePanelNode.swift`
- Modify: `submodules/TelegramUI/Sources/ChatController.swift`

**Step 1: Write the failing test**

No existing test harness. Skip.

**Step 2: Run test to verify it fails**

No test to run.

**Step 3: Write minimal implementation**

Remove bot auth controller usage and bot management UI creation paths in `ChatController.swift`.

**Step 4: Run test to verify it passes**

No test to run.

**Step 5: Commit**

```bash
git add submodules/TelegramUI/Sources/ChatController.swift \
  submodules/TelegramUI/Sources/ChatMessageActionUrlAuthController.swift \
  submodules/TelegramUI/Sources/ChatManagingBotTitlePanelNode.swift

git commit -m "remove: bot auth and management UI"
```

### Task 5: Remove settings / notifications bot UI and strings

**Files:**
- Modify: `submodules/SettingsUI/Sources/Notifications/NotificationsAndSoundsController.swift`
- Modify: `Telegram/Telegram-iOS/en.lproj/Localizable.strings`

**Step 1: Write the failing test**

No existing test harness. Skip.

**Step 2: Run test to verify it fails**

No test to run.

**Step 3: Write minimal implementation**

Remove bot-specific notification categories and bot/mini app strings.

**Step 4: Run test to verify it passes**

No test to run.

**Step 5: Commit**

```bash
git add submodules/SettingsUI/Sources/Notifications/NotificationsAndSoundsController.swift \
  Telegram/Telegram-iOS/en.lproj/Localizable.strings

git commit -m "remove: bot settings strings"
```

### Task 6: Verify build

**Files:**
- None

**Step 1: Run build**

Run:

```bash
python3 build-system/Make/Make.py \
  --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
  --bazelUserRoot="/Users/xsun/x/apple/teamgram-ios/tmp/bazel-user-root" \
  build \
  --configurationPath=build-system/template_minimal_development_configuration.json \
  --xcodeManagedCodesigning \
  --buildNumber=100001 \
  --configuration=debug_sim_arm64
```

Expected: Build succeeds.
