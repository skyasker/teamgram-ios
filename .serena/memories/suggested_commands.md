# Suggested Commands
- Generate Xcode project (example):
  `python3 build-system/Make/Make.py --cacheDir="$HOME/telegram-bazel-cache" generateProject --configurationPath=build-system/template_minimal_development_configuration.json --xcodeManagedCodesigning`
- Clean: `python3 build-system/Make/Make.py --cacheDir="$HOME/telegram-bazel-cache" clean`
- Build (example):
  `python3 build-system/Make/Make.py --cacheDir="$HOME/telegram-bazel-cache" build --configurationPath=build-system/appstore-configuration.json --codesigningInformationPath=build-system/fake-codesigning --buildNumber=100001 --configuration=release_arm64`
- Tip: add `--disableProvisioningProfiles` for simulator-only builds.
- Xcode version checks can be bypassed with `--overrideXcodeVersion`.