# ChatListUI Filter UI Removal Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove ChatListUI filter UI source files, update ChatListUI Bazel deps, and clean ChatListUI docs to match.

**Architecture:** Pure deletion of UI sources and dependency declarations; no runtime replacements. Documentation is updated to reflect the new file list.

**Tech Stack:** Swift, Bazel BUILD files, Markdown.

### Task 1: Delete ChatListUI filter UI source files

**Files:**
- Delete: `submodules/ChatListUI/Sources/ChatListFilterPresetCategoryItem.swift`
- Delete: `submodules/ChatListUI/Sources/ChatListFilterPresetController.swift`
- Delete: `submodules/ChatListUI/Sources/ChatListFilterPresetListController.swift`
- Delete: `submodules/ChatListUI/Sources/ChatListFilterPresetListItem.swift`
- Delete: `submodules/ChatListUI/Sources/ChatListFilterPresetListSuggestedItem.swift`
- Delete: `submodules/ChatListUI/Sources/ChatListFilterTabContainerNode.swift`
- Delete: `submodules/ChatListUI/Sources/ChatListFilterTagSectionHeaderItem.swift`
- Delete: `submodules/ChatListUI/Sources/TabBarChatListFilterController.swift`
- Delete: `submodules/ChatListUI/Sources/ItemListFilterTitleInputItem.swift`

**Step 1: Confirm the files exist**

Run: `ls submodules/ChatListUI/Sources | rg 'ChatListFilterPreset|ChatListFilterTabContainerNode|ChatListFilterTagSectionHeaderItem|TabBarChatListFilterController|ItemListFilterTitleInputItem'`

Expected: file names listed.

**Step 2: Remove the files**

Run:
```bash
rm submodules/ChatListUI/Sources/ChatListFilterPresetCategoryItem.swift \
   submodules/ChatListUI/Sources/ChatListFilterPresetController.swift \
   submodules/ChatListUI/Sources/ChatListFilterPresetListController.swift \
   submodules/ChatListUI/Sources/ChatListFilterPresetListItem.swift \
   submodules/ChatListUI/Sources/ChatListFilterPresetListSuggestedItem.swift \
   submodules/ChatListUI/Sources/ChatListFilterTabContainerNode.swift \
   submodules/ChatListUI/Sources/ChatListFilterTagSectionHeaderItem.swift \
   submodules/ChatListUI/Sources/TabBarChatListFilterController.swift \
   submodules/ChatListUI/Sources/ItemListFilterTitleInputItem.swift
```

Expected: no output.

### Task 2: Remove filter deps from ChatListUI BUILD

**Files:**
- Modify: `submodules/ChatListUI/BUILD`

**Step 1: Remove the two deps**

Edit `submodules/ChatListUI/BUILD` and delete:
```bzl
"//submodules/ChatListFilterSettingsHeaderItem:ChatListFilterSettingsHeaderItem",
"//submodules/TelegramUI/Components/ChatFolderLinkPreviewScreen",
```

Expected: deps list no longer includes these entries.

### Task 3: Clean ChatListUI doc list

**Files:**
- Modify: `doc/ChatListUI.md`

**Step 1: Remove deleted file entries**

Edit `doc/ChatListUI.md` and remove list items that reference the deleted ChatListUI filter UI files from Task 1.

Expected: the doc list no longer contains any of the removed file names.

### Task 4: Testing

**Step 1: Confirm no tests required**

No tests are requested for this task. Skip test execution.

### Task 5: Commit

**Step 1: Commit changes**

Run:
```bash
git add submodules/ChatListUI/BUILD doc/ChatListUI.md submodules/ChatListUI/Sources

git commit -m "chore: remove chatlist filter ui"
```

Expected: commit created with removed files and updated BUILD/doc.
