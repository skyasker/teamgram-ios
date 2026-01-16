# Project Overview
- Purpose: Telegram iOS client (Teamgram fork) and related app extensions.
- Tech stack: Swift/Objective-C, Bazel-based build system, Xcode project generation via `build-system/Make/Make.py`.
- Structure: `Telegram/` for core app + extensions, `submodules/` for internal libraries, `third-party/` for external deps, `build-system/` for build tooling.
- Testing: No tests used currently (per AGENTS.md).
- Platform: Darwin (macOS/iOS).