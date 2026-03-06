# Repository Guidelines

This file provides guidance to AI assistants when working with code in this repository.

## Build
The app is built using Bazel.

```bash
python3 build-system/Make/Make.py \
    --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
    build \
    --configurationPath=build-system/template_minimal_development_configuration.json \
    --codesigningInformationPath=/Users/xsun/x/apple/teamgram-ios/build-system/dev-codesigning \
    --buildNumber=100001 \
    --configuration=debug_arm64
```

## Code Style Guidelines
- **Naming**: PascalCase for types, camelCase for variables/methods
- **Imports**: Group and sort imports at the top of files
- **Error Handling**: Properly handle errors with appropriate redaction of sensitive data
- **Formatting**: Use standard Swift/Objective-C formatting and spacing
- **Types**: Prefer strong typing and explicit type annotations where needed
- **Documentation**: Document public APIs with comments

## Project Structure
- Core launch and application extensions code is in `Telegram/` directory
- Most code is organized into libraries in `submodules/`
- External code is located in `third-party/`
- No tests are used at the moment

## Related Repos
- Telegram Official: `/Users/xsun/x/apple/Telegram-iOS`
- Original repo: `/Users/xsun/x/apple/teamgram-ios-original`
- Server: `/Users/xsun/x/apple/server`
- Web: `/Users/xsun/x/apple/teamgram-tt`
- Android: `/Users/xsun/x/apple/teamgram-android`
