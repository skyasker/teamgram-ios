# Build commands (Teamgram-iOS)

## Simulator build
```
python3 build-system/Make/Make.py \
  --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
  --bazelUserRoot="/Users/xsun/x/apple/teamgram-ios/tmp/bazel-user-root" \
  build \
  --configurationPath=build-system/template_minimal_development_configuration.json \
  --xcodeManagedCodesigning \
  --buildNumber=100001 \
  --configuration=debug_sim_arm64
```

## Device build (debug_arm64, Xcode managed codesigning)
```
python3 build-system/Make/Make.py \
  --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
  build \
  --configurationPath=build-system/template_minimal_development_configuration.json \
  --xcodeManagedCodesigning \
  --buildNumber=100001 \
  --configuration=debug_arm64
```

## Device install/logs
```
ideviceinstaller install bazel-bin/Telegram/Telegram.ipa
idevicesyslog -u <device-udid>
idevicesyslog -u <device-udid> | rg -i "Telegram"
```

## Notes
- Bazel 8.4.2 via Bzlmod; .bazelrc includes `--incompatible_disallow_empty_glob=false`.
- For Xcode managed codesigning on device, extensions are disabled in `Telegram/BUILD` when `telegram_use_xcode_managed_codesigning` is true to avoid missing provisioning profiles.
- Device build output: `bazel-bin/Telegram/Telegram.ipa`.
