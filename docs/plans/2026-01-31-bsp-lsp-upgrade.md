# BSP/LSP Fix for Xcode 26 Upgrade Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Restore Bazel BSP (sourcekit-bazel-bsp) navigation in VSCode after macOS 26/Xcode 26.2 upgrade while keeping the project buildable.

**Architecture:** Identify why BSP aquery misses top-level targets, then update the BSP action mnemonic filter to include current rules_apple top-level actions (e.g., BundleApp). Regenerate BSP config and verify the build still succeeds.

**Tech Stack:** Bazel 8.4.2, sourcekit-bazel-bsp, Swift/ObjC, VSCode SourceKit-LSP.

### Task 1: Reproduce and capture the BSP failure (root-cause evidence)

**Files:**
- Create: `tmp/aquery_before.txt`
- Create: `tmp/aquery_all.txt`

**Step 1: Run aquery with current mnemonics (expected failure)**

```bash
./build-input/bazel-8.4.2-darwin-arm64 \
  --install_base=/Users/xsun/x/apple/teamgram-ios/tmp/bazel-install \
  --output_base=/Users/xsun/x/apple/teamgram-ios/tmp/bazel-bsp-output \
  aquery "mnemonic('BundleTreeApp|SignBinary|TestRunner|SwiftCompile|ObjcCompile|CppCompile', deps(//Telegram:Telegram))" \
  --output text \
  --config=index_build \
  --noinclude_artifacts \
  --noinclude_aspects \
  --features=-compiler_param_file \
  --incompatible_disallow_empty_glob=false \
  > /Users/xsun/x/apple/teamgram-ios/tmp/aquery_before.txt
```

Expected: `rg -n "Target: //Telegram:Telegram" tmp/aquery_before.txt` returns no matches.

**Step 2: Run unfiltered aquery to discover actual top-level mnemonics**

```bash
./build-input/bazel-8.4.2-darwin-arm64 \
  --install_base=/Users/xsun/x/apple/teamgram-ios/tmp/bazel-install \
  --output_base=/Users/xsun/x/apple/teamgram-ios/tmp/bazel-bsp-output \
  aquery "deps(//Telegram:Telegram)" \
  --output text \
  --config=index_build \
  --noinclude_artifacts \
  --noinclude_aspects \
  --incompatible_disallow_empty_glob=false \
  > /Users/xsun/x/apple/teamgram-ios/tmp/aquery_all.txt

awk '
  /Mnemonic: / { m=$2 }
  /Target: \\/\\/Telegram:Telegram/ { if (m != "") { seen[m]=1 } }
  END { for (k in seen) print k }
' /Users/xsun/x/apple/teamgram-ios/tmp/aquery_all.txt | sort
```

Expected: output includes `BundleApp` (and not `BundleTreeApp`).

### Task 2: Update BSP top-level action mnemonics

**Files:**
- Modify: `build-system/bazel-rules/sourcekit-bazel-bsp/Sources/SourceKitBazelBSP/RequestHandlers/BuildTargets/BazelTargetStore.swift`

**Step 1: Edit the top-level mnemonics list**

```swift
// Add BundleApp for rules_apple versions that emit BundleApp actions
static let topLevelMnemonics: Set<String> = ["BundleApp", "BundleTreeApp", "SignBinary", "TestRunner"]
```

**Step 2: Rebuild/regenerate BSP config**

```bash
./build-input/bazel-8.4.2-darwin-arm64 \
  --install_base=/Users/xsun/x/apple/teamgram-ios/tmp/bazel-install \
  --output_base=/Users/xsun/x/apple/teamgram-ios/tmp/bazel-bsp-output \
  run //:setup_sourcekit_bsp_telegram_project
```

Expected: `.bsp/skbsp.json` updated and BSP binary rebuilt.

### Task 3: Validate BSP + VSCode navigation

**Files:**
- None

**Step 1: Validate aquery now includes top-level target**

```bash
./build-input/bazel-8.4.2-darwin-arm64 \
  --install_base=/Users/xsun/x/apple/teamgram-ios/tmp/bazel-install \
  --output_base=/Users/xsun/x/apple/teamgram-ios/tmp/bazel-bsp-output \
  aquery "mnemonic('BundleApp|BundleTreeApp|SignBinary|TestRunner|SwiftCompile|ObjcCompile|CppCompile', deps(//Telegram:Telegram))" \
  --output text \
  --config=index_build \
  --noinclude_artifacts \
  --noinclude_aspects \
  --features=-compiler_param_file \
  --incompatible_disallow_empty_glob=false \
  > /Users/xsun/x/apple/teamgram-ios/tmp/aquery_after.txt

rg -n "Target: //Telegram:Telegram" /Users/xsun/x/apple/teamgram-ios/tmp/aquery_after.txt | head -n 5
```

Expected: top-level target appears.

**Step 2: Restart SourceKit-LSP in VSCode**

Expected: `workspace/buildTargets` succeeds; jump-to-definition works on Swift/ObjC symbols.

### Task 4: Verify full build still succeeds

**Files:**
- None

**Step 1: Run the build command**

```bash
python3 build-system/Make/Make.py \
  --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
  build \
  --configurationPath=build-system/template_minimal_development_configuration.json \
  --xcodeManagedCodesigning \
  --buildNumber=100001 \
  --configuration=debug_arm64
```

Expected: Build completes successfully.
