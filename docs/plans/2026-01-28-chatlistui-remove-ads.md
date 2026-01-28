# ChatListUI Ads Removal Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove all ad-related UI and entry points from `submodules/ChatListUI`, including AdsInfo menus, ad labeling in search, and proxy ad notices.

**Architecture:** Delete ad-specific APIs and pass-throughs across ChatList UI layers, simplify search entries to remove ad flags and actions, and drop AdsInfo dependencies. Verify removal with targeted ripgrep checks and a final build.

**Tech Stack:** Swift, Bazel

### Task 1: Remove AdsInfoScreen dependency and ad info UI in ChatListController

**Files:**
- Modify: `submodules/ChatListUI/Sources/ChatListController.swift`
- Modify: `submodules/ChatListUI/BUILD`

**Step 1: Write the failing test**

```bash
rg -n "AdsInfoScreen|openAdInfo\(" submodules/ChatListUI/Sources/ChatListController.swift
```

**Step 2: Run test to verify it fails**

Run: `rg -n "AdsInfoScreen|openAdInfo\(" submodules/ChatListUI/Sources/ChatListController.swift`
Expected: MATCHES showing AdsInfo import and openAdInfo definition.

**Step 3: Write minimal implementation**

- Remove `import AdsInfoScreen`.
- Delete `openAdInfo(_:)` and `AdsInfoContextReferenceContentSource`.
- Drop `//submodules/TelegramUI/Components/Ads/AdsInfoScreen` from `submodules/ChatListUI/BUILD`.

**Step 4: Run test to verify it passes**

Run: `rg -n "AdsInfoScreen|openAdInfo\(" submodules/ChatListUI/Sources/ChatListController.swift`
Expected: NO MATCHES.

**Step 5: Commit**

```bash
git add submodules/ChatListUI/Sources/ChatListController.swift submodules/ChatListUI/BUILD
git commit -m "remove ads info entry from ChatListController"
```

### Task 2: Remove openAdInfo wiring in ChatListControllerNode and ChatListSearchContainerNode

**Files:**
- Modify: `submodules/ChatListUI/Sources/ChatListControllerNode.swift`
- Modify: `submodules/ChatListUI/Sources/ChatListSearchContainerNode.swift`

**Step 1: Write the failing test**

```bash
rg -n "openAdInfo" submodules/ChatListUI/Sources/ChatListControllerNode.swift submodules/ChatListUI/Sources/ChatListSearchContainerNode.swift
```

**Step 2: Run test to verify it fails**

Run: `rg -n "openAdInfo" submodules/ChatListUI/Sources/ChatListControllerNode.swift submodules/ChatListUI/Sources/ChatListSearchContainerNode.swift`
Expected: MATCHES showing openAdInfo property and callbacks.

**Step 3: Write minimal implementation**

- Remove `openAdInfo` property and constructor parameter from `ChatListSearchInteraction` and `ChatListSearchContainerNode`.
- Remove the `contentNode.openAdInfo = ...` binding in `ChatListControllerNode`.

**Step 4: Run test to verify it passes**

Run: `rg -n "openAdInfo" submodules/ChatListUI/Sources/ChatListControllerNode.swift submodules/ChatListUI/Sources/ChatListSearchContainerNode.swift`
Expected: NO MATCHES.

**Step 5: Commit**

```bash
git add submodules/ChatListUI/Sources/ChatListControllerNode.swift submodules/ChatListUI/Sources/ChatListSearchContainerNode.swift
git commit -m "remove openAdInfo wiring in search container"
```

### Task 3: Remove openAdInfo wiring in ChatListNode and ChatListShimmerNode

**Files:**
- Modify: `submodules/ChatListUI/Sources/Node/ChatListNode.swift`
- Modify: `submodules/ChatListUI/Sources/ChatListShimmerNode.swift`

**Step 1: Write the failing test**

```bash
rg -n "openAdInfo" submodules/ChatListUI/Sources/Node/ChatListNode.swift submodules/ChatListUI/Sources/ChatListShimmerNode.swift
```

**Step 2: Run test to verify it fails**

Run: `rg -n "openAdInfo" submodules/ChatListUI/Sources/Node/ChatListNode.swift submodules/ChatListUI/Sources/ChatListShimmerNode.swift`
Expected: MATCHES showing openAdInfo property and initializer arguments.

**Step 3: Write minimal implementation**

- Remove `openAdInfo` property/parameter from `ChatListNodeInteraction` and all initializers/callers.
- Remove the ad info callback wiring in `ChatListNode` and `ChatListShimmerNode`.

**Step 4: Run test to verify it passes**

Run: `rg -n "openAdInfo" submodules/ChatListUI/Sources/Node/ChatListNode.swift submodules/ChatListUI/Sources/ChatListShimmerNode.swift`
Expected: NO MATCHES.

**Step 5: Commit**

```bash
git add submodules/ChatListUI/Sources/Node/ChatListNode.swift submodules/ChatListUI/Sources/ChatListShimmerNode.swift
git commit -m "remove openAdInfo from chat list nodes"
```

### Task 4: Remove ad labeling and ad button action in search results

**Files:**
- Modify: `submodules/ChatListUI/Sources/ChatListSearchListPaneNode.swift`

**Step 1: Write the failing test**

```bash
rg -n "isAd|adButtonAction" submodules/ChatListUI/Sources/ChatListSearchListPaneNode.swift
```

**Step 2: Run test to verify it fails**

Run: `rg -n "isAd|adButtonAction" submodules/ChatListUI/Sources/ChatListSearchListPaneNode.swift`
Expected: MATCHES in entry enum, rendering, and DEBUG ad injection.

**Step 3: Write minimal implementation**

- Remove `isAd` field from `.globalPeer` entry and its equality/comparison logic.
- Delete DEBUG ad injection (`var isAd = ...`) and any ad-only rendering/handlers.
- Remove `adButtonAction` usage from `ContactsPeerItem` creation.

**Step 4: Run test to verify it passes**

Run: `rg -n "isAd|adButtonAction" submodules/ChatListUI/Sources/ChatListSearchListPaneNode.swift`
Expected: NO MATCHES.

**Step 5: Commit**

```bash
git add submodules/ChatListUI/Sources/ChatListSearchListPaneNode.swift
git commit -m "remove ad labeling from search results"
```

### Task 5: Remove proxy ads notice logic in ChatListController

**Files:**
- Modify: `submodules/ChatListUI/Sources/ChatListController.swift`

**Step 1: Write the failing test**

```bash
rg -n "ProxyAds|AdNoticeAlert|Proxy Ads" submodules/ChatListUI/Sources/ChatListController.swift
```

**Step 2: Run test to verify it fails**

Run: `rg -n "ProxyAds|AdNoticeAlert|Proxy Ads" submodules/ChatListUI/Sources/ChatListController.swift`
Expected: MATCHES around proxy ads acknowledgment and alert.

**Step 3: Write minimal implementation**

- Remove the proxy ads acknowledgment flow under `promoInfo` handling.
- Keep PSA handling intact.

**Step 4: Run test to verify it passes**

Run: `rg -n "ProxyAds|AdNoticeAlert|Proxy Ads" submodules/ChatListUI/Sources/ChatListController.swift`
Expected: NO MATCHES.

**Step 5: Commit**

```bash
git add submodules/ChatListUI/Sources/ChatListController.swift
git commit -m "remove proxy ads notice from chat list"
```

### Task 6: Global verification and build

**Files:**
- Verify: `submodules/ChatListUI`

**Step 1: Write the failing test**

```bash
rg -n "openAdInfo|AdsInfoScreen|isAd|adButtonAction|AdNotice|ProxyAds" submodules/ChatListUI
```

**Step 2: Run test to verify it fails**

Run: `rg -n "openAdInfo|AdsInfoScreen|isAd|adButtonAction|AdNotice|ProxyAds" submodules/ChatListUI`
Expected: NO MATCHES (pass).

**Step 3: Write minimal implementation**

- Fix any remaining references surfaced by the global scan.

**Step 4: Run test to verify it passes**

Run: `rg -n "openAdInfo|AdsInfoScreen|isAd|adButtonAction|AdNotice|ProxyAds" submodules/ChatListUI`
Expected: NO MATCHES.

**Step 5: Commit**

```bash
git add submodules/ChatListUI
git commit -m "remove ChatListUI ad-related code"
```

**Build Check**

Run: `bazel build //submodules/ChatListUI:ChatListUI`
Expected: BUILD SUCCESS.
