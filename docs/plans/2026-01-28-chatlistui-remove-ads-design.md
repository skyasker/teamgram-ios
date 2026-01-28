# ChatListUI Ads Removal Design

## Goal
Completely remove ad-related UI and entry points from `submodules/ChatListUI`, including ad info menus, ad-specific UI hooks, and proxy ad notices, while keeping chat list/search behavior intact.

## Scope
- Remove the `openAdInfo` entry point and its wiring across `ChatListController`, `ChatListControllerNode`, `ChatListNode`, `ChatListSearchContainerNode`, `ChatListSearchListPaneNode`, and `ChatListShimmerNode`.
- Remove `AdsInfoScreen` usage and dependency from `ChatListController` and `submodules/ChatListUI/BUILD`.
- Remove ad UI elements in search results, including `isAd` flags and `adButtonAction` wiring.
- Remove proxy ads acknowledgment and UI banner logic (`DialogList_AdNoticeAlert`) in `ChatListController`.

## Non-Goals
- Changes outside `submodules/ChatListUI` (e.g., core ad message handling in other modules).
- New ads-related tests or ad reporting workflows.

## Approach
1. Delete `openAdInfo(_:)` and `AdsInfoContextReferenceContentSource` from `ChatListController.swift`, plus the Ads import.
2. Remove `openAdInfo` from interaction structs and bindings in `ChatListControllerNode.swift`, `ChatListNode.swift`, `ChatListSearchContainerNode.swift`, and `ChatListShimmerNode.swift`.
3. Simplify `ChatListSearchListPaneNode.swift` by removing the `isAd` field, DEBUG ad injection, and `adButtonAction` usage.
4. Remove proxy ads acknowledgment checks and announcements in `ChatListController.swift`.
5. Update `submodules/ChatListUI/BUILD` to drop Ads component dependency.

## Risks & Mitigations
- Risk: Call sites still reference removed APIs. Mitigation: search for `openAdInfo`, `AdsInfoScreen`, `isAd`, and `AdNotice` strings to confirm zero references after edits.
- Risk: UI regressions in search results. Mitigation: verify global search results still render without ad button actions.

## Verification
- `rg -n "openAdInfo|AdsInfoScreen|isAd|adButtonAction|AdNotice|ProxyAds" submodules/ChatListUI` returns no matches.
- Build `//submodules/ChatListUI:ChatListUI` (or the existing app target) to confirm compile success.
