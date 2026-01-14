# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build System

This project uses **Bazel** as its build system, wrapped by a Python script at `build-system/Make/Make.py`.

### Build Commands for SweetPad / Xcode

**Build for connected device:**
```bash
xcodebuild -scheme Telegram \
    -configuration Debug \
    -workspace /Users/xsun/x/apple/teamgram-ios/Telegram/Telegram.xcodeproj/project.xcworkspace \
    -destination platform=iOS,id=00008110-000C5C400C52801E \
    -resultBundlePath '/Users/xsun/Library/Application Support/Code/User/workspaceStorage/7299644272c9c815397410b5f920c75b/sweetpad.sweetpad/bundle/Telegram' \
    -allowProvisioningUpdates build
```

**Quick build (simulator only):**
```bash
python3 build-system/Make/Make.py \
    --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
    generateProject \
    --configurationPath=build-system/template_minimal_development_configuration.json \
    --xcodeManagedCodesigning \
    --disableProvisioningProfiles

# Then open Telegram.xcodeproj and build
```

**Build for simulator (debug):**
```bash
python3 build-system/Make/Make.py \
    --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
    build \
    --configurationPath=build-system/template_minimal_development_configuration.json \
    --xcodeManagedCodesigning \
    --configuration=debug_sim_arm64
```

**Build for device (release):**
```bash
python3 build-system/Make/Make.py \
    --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
    build \
    --configurationPath=build-system/template_minimal_development_configuration.json \
    --xcodeManagedCodesigning \
    --configuration=release_arm64 \
    --buildNumber=100001
```

**Run tests:**
```bash
python3 build-system/Make/Make.py \
    --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
    test \
    --configurationPath=build-system/template_minimal_development_configuration.json \
    --xcodeManagedCodesigning
```

**Clean build:**
```bash
python3 build-system/Make/Make.py \
    --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
    clean
```

**Bypass version checks:**
```bash
python3 build-system/Make/Make.py --overrideXcodeVersion build ...
```

## Architecture

### Project Structure

- **Telegram/Telegram-iOS/**: Main application entry point (resources, app delegate, Info.plist)
- **Telegram/Telegram-iOS/Application.swift**: Custom UIApplication subclass
- **submodules/**: 270+ modular submodules organized by functionality
- **Tests/**: Unit tests (AllTests, AnimationCacheTest, CallUITest, LottieMetalTest, etc.)
- **third-party/**: External dependencies (libjxl, webp, ffmpeg)
- **build-system/**: Bazel configuration and build utilities

### Key Submodule Categories

- **TelegramCore/**: Core networking, account management, Telegram API protocol
- **TelegramUI/**: Main chat UI components (ChatControllerNode, ChatHistoryListNode)
- **Display/**: Custom UI rendering framework (ViewController, ListView, Navigation)
- **AsyncDisplayKit/**: Async rendering node-based UI framework
- **ChatListUI/**: Conversation list screen
- **Components/**: Reusable UI components (ComponentFlow, various component types)
- **AlertUI/, ActionSheetPeerItem/**: Modal dialogs and action sheets
- **ContextUI/**: Context menus and popovers
- **Media*/*: Media handling (Camera, AudioWaveform, AudioBlob, etc.)

### Core Data Flow

1. **AccountManager** (`submodules/TelegramCore/Sources/Account/AccountManager.swift`): Manages Telegram accounts and authentication state
2. **Network** (`submodules/TelegramCore/Sources/Network/`): MTProto protocol implementation for communicating with Telegram servers
3. **Postbox** (`submodules/Postbox/`): SQLite-based persistent storage for messages and peers
4. **TelegramEngine** (`submodules/TelegramCore/Sources/TelegramEngine/`): High-level business logic layer

### UI Rendering

The app uses a custom rendering approach:
- **Display** framework: Core UI primitives (ViewController, ListView, NavigationController)
- **AsyncDisplayKit**: Node-based declarative UI with async rendering
- **ComponentFlow**: Composable layout system in `submodules/ComponentFlow/`

### Important Entry Points

- **main.m** (`Telegram/Telegram-iOS/main.m`): App entry point
- **AppDelegate** pattern via submodules (AppBundle, AppLock)
- **MainWindow** and **WindowContent** in Display framework

## Configuration

### Build Configuration File

`build-system/template_minimal_development_configuration.json` contains:
- `bundle_id`: App bundle identifier (e.g., `org.{identifier}.Telegram`)
- `api_id` / `api_hash`: Telegram API credentials
- `team_id`: Apple Developer Team ID
- `app_specific_url_scheme`: URL scheme for deep linking

## Code Signing

The build system supports multiple codesigning modes:
- `--xcodeManagedCodesigning`: Use Xcode's automatic codesigning
- `--codesigningInformationPath`: Path to directory with provisioning profiles
- `--disableProvisioningProfiles`: Skip codesigning (simulator builds)

## Caching

Set `--cacheDir` to a persistent directory to enable local Bazel disk caching, significantly speeding up rebuilds.
