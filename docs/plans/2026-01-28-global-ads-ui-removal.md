# Global Ads UI Removal Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove all ad-related UI entry points and on-screen advertising indicators across the app while leaving underlying API/engine structures intact.

**Architecture:** Delete AdsInfo/AdsReport navigation and `openAdsInfo` wiring throughout UI layers; remove ad labels and ad-specific context menus in chat message UI components. Keep ad protocol/engine intact.

**Tech Stack:** Swift, Bazel

### Task 1: Remove `openAdsInfo` from ChatControllerInteraction and call sites

**Files:**
- Modify: `submodules/TelegramUI/Components/ChatControllerInteraction/Sources/ChatControllerInteraction.swift`
- Modify: `submodules/TelegramUI/Sources/ChatController.swift`
- Modify: `submodules/TelegramUI/Sources/SharedAccountContext.swift`
- Modify: `submodules/TelegramUI/Sources/OverlayAudioPlayerControllerNode.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatRecentActionsController/Sources/ChatRecentActionsControllerNode.swift`
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoScreen.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatSendAudioMessageContextPreview/Sources/ChatSendAudioMessageContextPreview.swift`

**Step 1: Write the failing test**

```bash
rg -n "openAdsInfo" submodules/TelegramUI
```

**Step 2: Run test to verify it fails**

Run: `rg -n "openAdsInfo" submodules/TelegramUI`
Expected: MATCHES for openAdsInfo definitions and call sites.

**Step 3: Write minimal implementation**

- Remove `openAdsInfo` property/initializer arg from `ChatControllerInteraction`.
- Remove all `openAdsInfo` closures passed at call sites.
- Remove any direct `openAdsInfo()` usage in UI nodes.

**Step 4: Run test to verify it passes**

Run: `rg -n "openAdsInfo" submodules/TelegramUI`
Expected: NO MATCHES.

**Step 5: Commit**

```bash
git add submodules/TelegramUI/Components/ChatControllerInteraction/Sources/ChatControllerInteraction.swift \
  submodules/TelegramUI/Sources/ChatController.swift \
  submodules/TelegramUI/Sources/SharedAccountContext.swift \
  submodules/TelegramUI/Sources/OverlayAudioPlayerControllerNode.swift \
  submodules/TelegramUI/Components/Chat/ChatRecentActionsController/Sources/ChatRecentActionsControllerNode.swift \
  submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoScreen.swift \
  submodules/TelegramUI/Components/Chat/ChatSendAudioMessageContextPreview/Sources/ChatSendAudioMessageContextPreview.swift

git commit -m "remove openAdsInfo wiring"
```

### Task 2: Remove AdsInfo/AdsReport UI usage

**Files:**
- Modify: `submodules/TelegramUI/Sources/ChatController.swift`
- Modify: `submodules/TelegramUI/Sources/Chat/ChatControllerOpenPeer.swift`
- Modify: `submodules/TelegramUI/Sources/Chat/ChatControllerOpenViewOnceMediaMessage.swift`
- Modify: `submodules/TelegramUI/Sources/Chat/ChatControllerNavigationButtonAction.swift`
- Modify: `submodules/TelegramUI/Sources/Chat/ChatControllerThemeManagement.swift`
- Modify: `submodules/TelegramUI/Sources/Chat/ChatControllerLoadDisplayNode.swift`
- Modify: `submodules/TelegramUI/Sources/Chat/ChatControllerMediaRecording.swift`
- Modify: `submodules/TelegramUI/Sources/Chat/ChatControllerReport.swift`
- Modify: `submodules/TelegramUI/Sources/ChatController.swift`

**Step 1: Write the failing test**

```bash
rg -n "AdsInfoScreen|AdsReportScreen" submodules/TelegramUI
```

**Step 2: Run test to verify it fails**

Run: `rg -n "AdsInfoScreen|AdsReportScreen" submodules/TelegramUI`
Expected: MATCHES in ChatController and related UI files.

**Step 3: Write minimal implementation**

- Remove `import AdsInfoScreen` / `AdsReportScreen` usage.
- Remove navigation that presents Ads info/report screens.
- Drop Ads UI component dependencies in BUILD files if they become unused.

**Step 4: Run test to verify it passes**

Run: `rg -n "AdsInfoScreen|AdsReportScreen" submodules/TelegramUI`
Expected: NO MATCHES.

**Step 5: Commit**

```bash
git add submodules/TelegramUI

git commit -m "remove ads info/report UI usage"
```

### Task 3: Remove sponsored/ad UI labels and context menus in chat UI

**Files:**
- Modify: `submodules/TelegramUI/Sources/ChatInterfaceStateContextMenus.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageWebpageBubbleContentNode/Sources/ChatMessageWebpageBubbleContentNode.swift`
- Modify: other chat UI files surfaced by search

**Step 1: Write the failing test**

```bash
rg -n "SponsoredMessageMenu|Message_AdSponsoredLabel|ReportAd" submodules/TelegramUI
```

**Step 2: Run test to verify it fails**

Run: `rg -n "SponsoredMessageMenu|Message_AdSponsoredLabel|ReportAd" submodules/TelegramUI`
Expected: MATCHES in chat menu and label rendering.

**Step 3: Write minimal implementation**

- Remove sponsored menu actions from chat context menus.
- Remove ad label rendering in chat message nodes.

**Step 4: Run test to verify it passes**

Run: `rg -n "SponsoredMessageMenu|Message_AdSponsoredLabel|ReportAd" submodules/TelegramUI`
Expected: NO MATCHES.

**Step 5: Commit**

```bash
git add submodules/TelegramUI

git commit -m "remove sponsored labels and menus"
```

### Task 4: Global verification + build

**Files:**
- Verify: `submodules`

**Step 1: Write the failing test**

```bash
rg -n -g "*.swift" "openAdsInfo|AdsInfoScreen|AdsReportScreen|SponsoredMessageMenu|Message_AdSponsoredLabel|ReportAd" submodules
```

**Step 2: Run test to verify it fails**

Run: `rg -n -g "*.swift" "openAdsInfo|AdsInfoScreen|AdsReportScreen|SponsoredMessageMenu|Message_AdSponsoredLabel|ReportAd" submodules`
Expected: NO MATCHES (pass).

**Step 3: Write minimal implementation**

- Fix any remaining references surfaced by the global scan.

**Step 4: Run test to verify it passes**

Run: `rg -n -g "*.swift" "openAdsInfo|AdsInfoScreen|AdsReportScreen|SponsoredMessageMenu|Message_AdSponsoredLabel|ReportAd" submodules`
Expected: NO MATCHES.

**Step 5: Commit**

```bash
git add submodules

git commit -m "remove global ads UI and entry points"
```

**Build Check**

Run: `python3 build-system/Make/Make.py --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" build --configurationPath=build-system/template_minimal_development_configuration.json --xcodeManagedCodesigning --buildNumber=100001 --configuration=debug_arm64`
Expected: BUILD SUCCESS.
