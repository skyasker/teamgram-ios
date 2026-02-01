# Clean RMIntro Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Remove the unused RMIntro module and its build dependencies from the repo.

**Architecture:** Drop RMIntro from Bazel deps and delete the RMIntro submodule sources. Verify no remaining references via `rg`, then build once.

**Tech Stack:** Swift/ObjC, Bazel BUILD files.

### Task 1: Remove RMIntro from Bazel deps

**Files:**
- Modify: `submodules/AuthorizationUI/BUILD`
- Modify: `submodules/TelegramUI/BUILD`

**Step 1: Write the failing test**

Manual check (expected FAIL before change):
```
rg -n "RMIntro" submodules/AuthorizationUI/BUILD submodules/TelegramUI/BUILD
```
Expected: lines still reference `//submodules/RMIntro:RMIntro`.

**Step 2: Run test to verify it fails**

Run the command above and confirm RMIntro is still present.

**Step 3: Write minimal implementation**

Remove the RMIntro dep lines from both BUILD files:
- Delete `//submodules/RMIntro:RMIntro` from `submodules/AuthorizationUI/BUILD`
- Delete `//submodules/RMIntro:RMIntro` from `submodules/TelegramUI/BUILD`

**Step 4: Run test to verify it passes**

Re-run:
```
rg -n "RMIntro" submodules/AuthorizationUI/BUILD submodules/TelegramUI/BUILD
```
Expected: no matches.

**Step 5: Commit**

Skip commit (user requested no commits).

### Task 2: Remove RMIntro module sources

**Files:**
- Delete: `submodules/RMIntro/`

**Step 1: Write the failing test**

Manual check (expected FAIL before deletion):
```
test -d submodules/RMIntro
```
Expected: directory exists.

**Step 2: Run test to verify it fails**

Run the command above and confirm the directory exists.

**Step 3: Write minimal implementation**

Delete the RMIntro directory:
```
rm -rf submodules/RMIntro
```

**Step 4: Run test to verify it passes**

Confirm no references remain:
```
rg -n "RMIntro" submodules -g"BUILD" -g"*.swift" -g"*.m" -g"*.h"
```
Expected: no matches (aside from docs/plans if included by wider searches).

**Step 5: Commit**

Skip commit (user requested no commits).

### Task 3: Build verification

**Files:**
- None

**Step 1: Write the failing test**

Manual check (expected FAIL if deps still exist):
Build should fail if RMIntro is still referenced.

**Step 2: Run test to verify it fails**

Skip (only run after deletion).

**Step 3: Write minimal implementation**

Run:
```
python3 build-system/Make/Make.py \
    --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
    build \
    --configurationPath=build-system/template_minimal_development_configuration.json \
    --xcodeManagedCodesigning \
    --buildNumber=100001 \
    --configuration=debug_arm64
```

**Step 4: Run test to verify it passes**

Build completes successfully.

**Step 5: Commit**

Skip commit (user requested no commits).
