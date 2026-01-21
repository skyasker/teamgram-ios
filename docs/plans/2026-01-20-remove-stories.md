# Remove Stories Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan.

**Goal:** Remove Stories end-to-end (UI, engine/data/protocol, assets) while keeping core chat features intact.

**Architecture:** Remove story-specific entry points and data flows, then delete story-only assets. Clean up storage categories and presentation resources that referenced stories. Ensure no story enums/keys remain in UI/resource layers.

**Tech Stack:** Swift, Bazel, Telegram iOS modules.

### Task 1: Remove remaining Story UI components in Media Editor

**Files:**
- Delete: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/StorySource.swift`
- Delete: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/StoryPreviewComponent.swift`
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/MediaEditorScreen.swift`
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/MediaEditorDrafts.swift`
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/EditCover.swift`
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/MediaEditorRecording.swift`
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/MediaCoverScreen.swift`
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/EditStories.swift`
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/CreateLinkScreen.swift`
- Modify: `submodules/TelegramUI/Components/MediaEditorScreen/Sources/Weather.swift`

**Step 1: Write the failing test**

Not available (no test harness in repo). Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Remove `Mode.storyEditor` and story-only state/branches in `MediaEditorScreen.swift`.
- Remove draft/preview/source helpers tied to stories.
- Remove story-specific link/cover/weather features if only used for stories.

**Step 4: Run test to verify it passes**

Skip.

**Step 5: Commit**

Skip (user did not request a commit).

### Task 2: Remove Stories from storage settings

**Files:**
- Modify: `submodules/TelegramUI/Components/StorageUsageScreen/Sources/StorageUsageScreen.swift`

**Step 1: Write the failing test**

Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Remove `.stories` from category maps and conditionals.
- Ensure UI lists, category mapping, and cleanup logic do not reference stories.

**Step 4: Run test to verify it passes**

Skip.

**Step 5: Commit**

Skip.

### Task 3: Remove Story-related presentation resources and icons

**Files:**
- Modify: `submodules/TelegramPresentationData/Sources/Resources/PresentationResourcesChat.swift`
- Modify: `submodules/TelegramPresentationData/Sources/Resources/PresentationResourcesChatList.swift`
- Modify: `submodules/TelegramPresentationData/Sources/Resources/PresentationResourcesRootController.swift`
- Modify: `submodules/TelegramPresentationData/Sources/Resources/PresentationResourceKey.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageReplyInfoNode/Sources/ChatMessageReplyInfoNode.swift`
- Modify: `submodules/TelegramUI/Components/Chat/ChatMessageForwardInfoNode/Sources/ChatMessageForwardInfoNode.swift`
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoHeaderNavigationButton.swift`
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoHeaderNavigationButtonContainerNode.swift`
- Modify: `submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoScreen.swift`
- Modify: `submodules/StatisticsUI/Sources/BackButton.swift`
- Modify: `submodules/TelegramUI/Components/Settings/PeerNameColorScreen/Sources/BackButton.swift`
- Modify: `submodules/ShareController/Sources/ShareControllerPeerGridItem.swift`
- Modify: `submodules/ShareController/Sources/SharePeersContainerNode.swift`
- Modify: `submodules/AvatarNode/Sources/AvatarNode.swift`
- Modify: `submodules/SelectablePeerNode/Sources/SelectablePeerNode.swift`

**Step 1: Write the failing test**

Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Remove story icons/resources/functions and their usages.
- Remove share-to-story entry and repost animation usage.

**Step 4: Run test to verify it passes**

Skip.

**Step 5: Commit**

Skip.

### Task 4: Delete story-only assets and animations

**Files:**
- Delete: `submodules/TelegramUI/Resources/Animations/StoryListEmpty.tgs`
- Delete: `submodules/TelegramUI/Resources/Animations/StoryUpgradeSheet.tgs`
- Delete: `submodules/TelegramUI/Resources/Animations/anim_story_more.tgs`
- Delete: `submodules/TelegramUI/Resources/Animations/anim_storymute.json`
- Delete: `submodules/TelegramUI/Resources/Animations/anim_storyplayback.json`
- Delete: `submodules/TelegramUI/Resources/Animations/anim_storyrepost.json`
- Delete: `submodules/TelegramUI/Resources/Animations/anim_storysave.json`
- Delete: `submodules/TelegramUI/Resources/Animations/story_back.tgs`
- Delete: `submodules/TelegramUI/Resources/Animations/story_expired.tgs`
- Delete: `submodules/TelegramUI/Resources/Animations/story_forward.tgs`
- Delete: `submodules/TelegramUI/Resources/Animations/story_move.tgs`
- Delete: `submodules/TelegramUI/Resources/Animations/story_pause.tgs`
- Delete: `submodules/TelegramUI/Images.xcassets/Chat List/AddStoryIcon.imageset/ic_newstory.pdf`
- Delete: `submodules/TelegramUI/Images.xcassets/Chat List/StoryReplyIcon.imageset/ic_storyreply.pdf`
- Delete: `submodules/TelegramUI/Images.xcassets/Chat/Message/ReplyStoryIcon.imageset/ic_chatstoryreply.pdf`

**Step 1: Write the failing test**

Skip.

**Step 2: Run test to verify it fails**

Skip.

**Step 3: Write minimal implementation**

- Delete assets after references are removed.

**Step 4: Run test to verify it passes**

Skip.

**Step 5: Commit**

Skip.

### Task 5: Build verification (optional)

**Files:**
- None

**Step 1: Run build**

Run:
`python3 build-system/Make/Make.py --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" --bazelUserRoot="/Users/xsun/x/apple/teamgram-ios/tmp/bazel-user-root" build --configurationPath=build-system/template_minimal_development_configuration.json --xcodeManagedCodesigning --buildNumber=100001 --configuration=debug_sim_arm64`

Expected: Build completes or reports remaining story references.

**Step 2: Address failures**

Iterate removals if any story references remain.

---

Plan complete and saved to `docs/plans/2026-01-20-remove-stories.md`. Two execution options:

1. Subagent-Driven (this session) — I dispatch fresh subagent per task, review between tasks, fast iteration
2. Parallel Session (separate) — Open new session with executing-plans, batch execution with checkpoints

Which approach?
