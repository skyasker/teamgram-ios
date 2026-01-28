# Update Generator Build Dir Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Update generated Xcode project settings so `CONFIGURATION_BUILD_DIR` uses the writable `$(BUILD_DIR)` value.

**Architecture:** Adjust the default build settings in both generator implementations to set `CONFIGURATION_BUILD_DIR = "$(BUILD_DIR)"`, then align tests and README examples to match. This keeps the project output in DerivedData instead of Bazel output paths.

**Tech Stack:** Bazel, rules_xcodeproj generators, Swift

### Task 1: Update generator build settings to use a writable build dir

**Files:**
- Modify: `build-system/bazel-rules/rules_xcodeproj/tools/generators/pbxproj_prefix/src/Generator/PBXProjectBuildSettings.swift`
- Modify: `build-system/bazel-rules/rules_xcodeproj/tools/generators/legacy/src/Generator/CreateProject.swift`
- Modify: `build-system/bazel-rules/rules_xcodeproj/tools/generators/pbxproj_prefix/test/PBXProjectBuildSettingsTests.swift`
- Modify: `build-system/bazel-rules/rules_xcodeproj/tools/generators/legacy/test/CreateProjectTests.swift`
- Modify: `build-system/bazel-rules/rules_xcodeproj/tools/generators/pbxproj_prefix/README.md`

**Step 1: Write the failing test**

Update the expected `CONFIGURATION_BUILD_DIR` in tests to `$(BUILD_DIR)`.

In `PBXProjectBuildSettingsTests.swift`, update the expected string:
```swift
CONFIGURATION_BUILD_DIR = "$(BUILD_DIR)";
```

In `CreateProjectTests.swift`, update both `CONFIGURATION_BUILD_DIR` values:
```swift
"CONFIGURATION_BUILD_DIR": """
$(BUILD_DIR)
""",
```

**Step 2: Run tests to verify failure**

Run:
```bash
bazel test //build-system/bazel-rules/rules_xcodeproj/tools/generators/pbxproj_prefix/test:PBXProjectBuildSettingsTests //build-system/bazel-rules/rules_xcodeproj/tools/generators/legacy/test:CreateProjectTests
```
Expected: FAIL with mismatched `CONFIGURATION_BUILD_DIR` values.

**Step 3: Write minimal implementation**

Update the generator defaults to use `$(BUILD_DIR)`.

In `PBXProjectBuildSettings.swift`:
```swift
.init(
    key: "CONFIGURATION_BUILD_DIR",
    value: #""$(BUILD_DIR)""#
),
```

In `CreateProject.swift`:
```swift
"CONFIGURATION_BUILD_DIR": "$(BUILD_DIR)",
```

**Step 4: Update README examples**

Replace the `CONFIGURATION_BUILD_DIR` example strings in
`pbxproj_prefix/README.md` with `"$(BUILD_DIR)"`.

**Step 5: Run tests to verify pass**

Run:
```bash
bazel test //build-system/bazel-rules/rules_xcodeproj/tools/generators/pbxproj_prefix/test:PBXProjectBuildSettingsTests //build-system/bazel-rules/rules_xcodeproj/tools/generators/legacy/test:CreateProjectTests
```
Expected: PASS.

**Step 6: Regenerate the project**

Run:
```bash
python3 build-system/Make/Make.py --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" generateProject --configurationPath=build-system/template_minimal_development_configuration.json --xcodeManagedCodesigning
```
Expected: Project regen completes successfully.

**Step 7: Commit**

```bash
git add build-system/bazel-rules/rules_xcodeproj/tools/generators/pbxproj_prefix/src/Generator/PBXProjectBuildSettings.swift \
  build-system/bazel-rules/rules_xcodeproj/tools/generators/legacy/src/Generator/CreateProject.swift \
  build-system/bazel-rules/rules_xcodeproj/tools/generators/pbxproj_prefix/test/PBXProjectBuildSettingsTests.swift \
  build-system/bazel-rules/rules_xcodeproj/tools/generators/legacy/test/CreateProjectTests.swift \
  build-system/bazel-rules/rules_xcodeproj/tools/generators/pbxproj_prefix/README.md

git commit -m "fix: use writable configuration build dir"
```
