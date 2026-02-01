# Authorization Splash Animation Transition Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Make the intro TGS animation transition smooth during horizontal paging by driving a crossfade + subtle transform with scroll progress.

**Architecture:** Drive animation alpha/transform from scroll progress in `AuthorizationSequenceSplashControllerNode`. Keep only two adjacent animation nodes visible; hide others. Respect reduce-motion by disabling transform while keeping alpha.

**Tech Stack:** Swift, AsyncDisplayKit (Display), AnimatedStickerNode, TelegramPresentationData.

### Task 1: Add reduce-motion aware crossfade + transform

**Files:**
- Modify: `submodules/AuthorizationUI/Sources/AuthorizationSequenceSplashControllerNode.swift`

**Step 1: Write the failing test**

No existing test harness in this repo for AuthorizationUI. Use a manual reproduction as the failing test:

Manual test (expected FAIL before change):
1. Launch intro on iPhone 13.
2. Swipe slowly between pages.
3. Observe animation: it jumps (no smooth transition).

**Step 2: Run test to verify it fails**

Run: build & install current app
Expected: animation jumps during swipe.

**Step 3: Write minimal implementation**

Update animation handling to use scroll progress:

- Add a `reduceMotion` flag from presentation data (pass into node).
- During `scrollViewDidScroll`, compute `progress` and update:
  - `alpha` for left/right animations
  - `transform` (scale + translate) unless reduce motion
- Keep other animations hidden.
- On scroll end, snap to current page and reset to identity for the active node.

**Step 4: Run test to verify it passes**

Manual test (expected PASS):
1. Swipe slowly: animations crossfade smoothly.
2. Swipe quickly: transition remains stable.
3. Reduce Motion enabled: no scale/translate, only fade.

**Step 5: Commit**

Optional (only if user allows commits):
```
git add submodules/AuthorizationUI/Sources/AuthorizationSequenceSplashControllerNode.swift
git commit -m "feat: smooth intro animation transitions"
```

### Task 2: Validate feel and tune parameters

**Files:**
- Modify: `submodules/AuthorizationUI/Sources/AuthorizationSequenceSplashControllerNode.swift` (only if tuning)

**Step 1: Write the failing test**

Manual test (expected FAIL before tuning):
1. Transition still feels abrupt or overly strong.

**Step 2: Run test to verify it fails**

Swipe and observe.

**Step 3: Write minimal implementation**

Adjust parameters to match desired feel (default values):
- scale range: `0.96 ↔ 1.0`
- translateX: `±12pt`

If requested, tune to `0.98 ↔ 1.0` and `±8pt` for more subtle motion.

**Step 4: Run test to verify it passes**

Manual: confirm motion feels natural and “Telegram-style”.

**Step 5: Commit**

Optional (only if user allows commits):
```
git add submodules/AuthorizationUI/Sources/AuthorizationSequenceSplashControllerNode.swift
git commit -m "chore: tune intro animation transitions"
```
