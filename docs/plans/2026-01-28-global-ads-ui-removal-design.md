# Global Ads UI Removal Design

## Goal
Remove all ad-related UI entry points and on-screen advertising indicators across the app, while keeping underlying API/engine structures intact (per scope). Ads UI pages, menus, and labels should no longer be accessible or visible.

## Scope
- UI entry points: remove `openAdsInfo` usage and Ads Info/Report navigation in UI layers.
- On-screen indicators: remove sponsored/ad labels and ad-specific context menu actions.
- Ads UI components: remove usage of AdsInfo/AdsReport screens and corresponding build dependencies if unused.
- Exclude underlying API/engine/data schema for sponsored messages (keep protocol and engine intact).

## Non-Goals
- Removing ad protocol/API models in `TelegramApi` or `TelegramCore`.
- Changing server-side behavior or message delivery.

## Approach
1. Remove `openAdsInfo` from `ChatControllerInteraction` and all call sites (ChatController, SharedAccountContext, OverlayAudioPlayerControllerNode, ChatRecentActionsControllerNode, PeerInfoScreen, etc.).
2. Remove Ads UI screens usage (`AdsInfoScreen`, `AdsReportScreen`) and drop build deps if unused.
3. Remove sponsored UI labels and ad context menu items from chat message UI components (e.g., `ChatMessageWebpageBubbleContentNode`, `ChatInterfaceStateContextMenus`).
4. Verify by scanning for ad UI symbols and running the standard build command.

## Risks & Mitigations
- Risk: Call sites still referencing removed methods. Mitigation: repo-wide `rg` for `openAdsInfo`, `AdsInfoScreen`, `AdsReportScreen`, `SponsoredMessageMenu`, `Message_AdSponsoredLabel`.
- Risk: UI regressions for normal message menus. Mitigation: only delete branches conditioned on ad/sponsored attributes.

## Verification
- `rg -n -g "*.swift" "openAdsInfo|AdsInfoScreen|AdsReportScreen|SponsoredMessageMenu|Message_AdSponsoredLabel|ReportAd" submodules` returns no matches.
- Build with: `python3 build-system/Make/Make.py --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" build --configurationPath=build-system/template_minimal_development_configuration.json --xcodeManagedCodesigning --buildNumber=100001 --configuration=debug_arm64`
