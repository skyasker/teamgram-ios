# Chat-Only Cleanup Build Fixes Implementation Plan

> **For Codex:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Keep Telegram chat-only build green while removing non-core features (Premium, polls, dice, gifts, bots, nearby, business-only surfaces).

**Current Status (2026-01-21):**
- Build is green with chat-only changes so far.
- Premium UI and poll/dice modules removed from TelegramUI.
- Secret chat, premium demos/intro, poll creation, dice effects, and nearby controller are stubbed or removed.

**Tech Stack:** Swift, SwiftSignalKit, TelegramUI, Bazel build via Make.py

## Task 1: Update plan and record current state (this file)

**Files:**
- Modify: `docs/plans/2026-01-21-chat-only-cleanup-build-fixes.md`

**Steps:**
1) Replace outdated tasks with current state and next steps.
2) Keep build command consistent with repo build instructions.

## Task 2: Remove remaining gift/business/bot UI affordances

**Files (likely):**
- `submodules/TelegramUI/Sources/ChatTextInputPanelNode.swift`
- `submodules/TelegramUI/Sources/SharedAccountContext.swift`
- `submodules/TelegramUI/Sources/ChatController.swift`

**Steps:**
1) Remove or no-op gift accessory actions and tooltips.
2) Remove business/bot UI flows and surfaces (no-ops or unsupported screens).
3) Ensure no Premium/Gift labels or icons remain in chat UI.

## Task 3: Remove remaining poll/dice references outside ChatControllerNode

**Files (likely):**
- `submodules/TelegramUI/Sources/ChatController.swift`
- `submodules/TelegramUI/Sources/ChatMessage*` (if any residual references)

**Steps:**
1) Remove any residual references to poll bubble content nodes or poll creation.
2) Remove interactive emoji / dice flows in remaining code paths.

## Task 4: Clean warnings-as-errors

**Files:**
- Any file flagged by the build (Swift warnings treated as errors).

**Steps:**
1) Convert never-mutated vars to let.
2) Replace unused bindings with `_`.
3) Keep edits minimal to avoid functional change.

## Task 5: Full build verification

Run:
```bash
python3 build-system/Make/Make.py --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" build --configurationPath=build-system/template_minimal_development_configuration.json --xcodeManagedCodesigning --buildNumber=100001 --configuration=debug_sim_arm64
```
Expected: PASS.
