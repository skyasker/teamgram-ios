# Remove Payments + Unlock Premium Features Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove the Payments module and make all premium/paid features available to normal users while removing paywall/upsell UI.

**Architecture:** Treat premium purchase as disabled but premium access as always-on for the current account. Centralize the “premium unlocked” behavior in AccountContext and key gating helpers, then remove/disable premium purchase UI entry points. Move remaining Stars pricing types out of the Payments directory to keep API decoding intact without a Payments module.

**Tech Stack:** Swift, Bazel, TelegramCore, TelegramUI

### Task 1: Remove Payments module sources (keep Stars types elsewhere)

**Files:**
- Move: `submodules/TelegramCore/Sources/TelegramEngine/Payments/StarsSubscriptionPricing.swift` -> `submodules/TelegramCore/Sources/SyncCore/SyncCore_StarsSubscriptionPricing.swift`
- Delete: `submodules/TelegramCore/Sources/TelegramEngine/Payments/`

**Step 1: Write the failing test**
- Not applicable (no test harness in repo). Document skip in commit message.

**Step 2: Run test to verify it fails**
- Not applicable.

**Step 3: Write minimal implementation**
- Move the file to SyncCore and keep the types intact.
- Remove the Payments directory after move.

**Step 4: Run test to verify it passes**
- Not applicable. Use a basic build in Task 5.

**Step 5: Commit**
```bash
git add submodules/TelegramCore/Sources/SyncCore/SyncCore_StarsSubscriptionPricing.swift submodules/TelegramCore/Sources/TelegramEngine
git commit -m "chore: remove Payments module sources"
```

### Task 2: Force premium access for the current account

**Files:**
- Modify: `submodules/TelegramUI/Sources/AccountContext.swift`

**Step 1: Write the failing test**
- Not applicable (no test harness). Document skip in commit message.

**Step 2: Run test to verify it fails**
- Not applicable.

**Step 3: Write minimal implementation**
- In `userLimitsConfigurationDisposable`, replace the `isPremium` derivation with a constant `true` and subscribe to `UserLimits(isPremium: true)`.
- Keep `self.isPremium` pinned to `true`.
- In `audioTranscriptionTrialDisposable`, force the premium branch for all users.

**Step 4: Run test to verify it passes**
- Not applicable. Use a basic build in Task 5.

**Step 5: Commit**
```bash
git add submodules/TelegramUI/Sources/AccountContext.swift
git commit -m "feat: force premium access for account context"
```

### Task 3: Unlock premium-gated emoji/sticker UX

**Files:**
- Modify: `submodules/TelegramUI/Components/ChatEntityKeyboardInputNode/Sources/ChatEntityKeyboardInputNode.swift`
- Modify: `submodules/TelegramUI/Components/EntityKeyboard/Sources/EmojiPagerContentSignals.swift`

**Step 1: Write the failing test**
- Not applicable (no test harness). Document skip in commit message.

**Step 2: Run test to verify it fails**
- Not applicable.

**Step 3: Write minimal implementation**
- Change `hasPremium` helpers to return `.single(true)` for the current account path.
- Keep existing logic for other peers unchanged if needed, but ensure UI never marks emoji/sticker items as locked for the current user.

**Step 4: Run test to verify it passes**
- Not applicable. Use a basic build in Task 5.

**Step 5: Commit**
```bash
git add submodules/TelegramUI/Components/ChatEntityKeyboardInputNode/Sources/ChatEntityKeyboardInputNode.swift submodules/TelegramUI/Components/EntityKeyboard/Sources/EmojiPagerContentSignals.swift
git commit -m "feat: unlock premium emoji and sticker access"
```

### Task 4: Remove paywall/upsell entry points

**Files:**
- Modify: `submodules/TelegramUI/Sources/SharedAccountContext.swift`
- Modify: any direct `makePremiumIntroController` call sites that still present UI when premium is unlocked (audit from `rg makePremiumIntroController`)

**Step 1: Write the failing test**
- Not applicable (no test harness). Document skip in commit message.

**Step 2: Run test to verify it fails**
- Not applicable.

**Step 3: Write minimal implementation**
- Make `makePremiumIntroController`, `makePremiumDemoController`, `makePremiumLimitController`, `makePremiumPrivacyControllerController`, and `makePremiumBoostLevelsController` return a lightweight no-op controller (or early-return in call sites) so no paywall UI is shown.
- For call sites that always present premium UI, guard with a “premium unlocked” check and return without presenting.

**Step 4: Run test to verify it passes**
- Not applicable. Use a basic build in Task 5.

**Step 5: Commit**
```bash
git add submodules/TelegramUI/Sources/SharedAccountContext.swift submodules/TelegramUI
# (include only audited call sites you touched)
git commit -m "chore: disable premium paywall entry points"
```

### Task 5: Verification (manual)

**Files:**
- No code changes.

**Step 1: Build**
Run (if available in your environment):
```bash
bazel build //Telegram:Telegram
```
Expected: build succeeds.

**Step 2: Manual sanity check**
- Launch app and confirm premium-only emojis/stickers and other premium features are usable without prompts.
- Ensure no premium purchase/upsell UI appears when accessing previously gated features.

**Step 3: Commit**
- No commit needed unless changes were made during verification.
