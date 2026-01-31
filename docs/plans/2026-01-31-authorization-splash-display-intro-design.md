# Authorization Splash Display Intro (Design)

## Summary
Replace RMIntro with a native Display-based splash intro implemented in
`AuthorizationSequenceSplashController` and
`AuthorizationSequenceSplashControllerNode`. The new intro keeps the same
user-facing functionality (6-page tour, animated illustrations, page dots,
Start button, suggested language) while removing the UIKit/RMIntro embedding
and lifecycle forwarding.

## Goals
- Implement the intro UI using Display/AsyncDisplayKit nodes.
- Preserve current behaviors: 6 pages, paging dots, Start button, suggested
  language action, animation snapshot for transition.
- Keep localization flow and navigation behavior unchanged.

## Non-goals
- Rework onboarding flow logic or change server/localization behavior.
- Introduce new assets or new string keys.
- Create a reusable global intro component beyond Authorization UI.

## Architecture
- `AuthorizationSequenceSplashController` stays as the coordinator:
  - Owns localization signals and enable/disable state.
  - Wires Node actions to `activateLocalization(_:)` and `nextPressed`.
  - Passes presentation data and suggested localization to the Node.
- `AuthorizationSequenceSplashControllerNode` owns the UI:
  - `ASScrollNode` with paging enabled.
  - 6 `IntroPageNode` instances (animation + title + description).
  - `PageControlNode` for dot indicator.
  - `SolidRoundedButtonNode` for Start.
  - Alternative language button under Start (smaller, secondary).
  - Snapshot helpers for animation/text to preserve transition behavior.

## Data Flow
- Controller observes suggested localization via existing Promise/Signal.
- On update, Controller calls Node:
  - `updatePresentationData(presentationData)`
  - `updateSuggestedLocalization(_:)`
  - `setIsEnabled(_:)`
- Node publishes closures:
  - `startPressed` -> Controller `activateLocalization("en")`
  - `alternativeLanguagePressed(code)` -> Controller `activateLocalization(code)`
- Node handles scroll updates and sets `PageControlNode` page index.

## Layout & Visuals
- Layout uses safe insets and dynamic sizes (no hardcoded device tables).
- Order (top to bottom): animation, title, description, page dots, Start,
  suggested language.
- Start button width: `min(430, width - 48)`; height 50.
- Suggested language button: smaller font (15-16), secondary color with alpha.
- Dots: active = theme accent color, inactive = theme intro dot color.

## Strings & Markdown
- Page titles/text use existing keys: `Tour.Title1..6`, `Tour.Text1..6`.
- Start button uses `Tour.StartButton`.
- Lookup via `PresentationStrings` dict with fallback to English/key.
- Description text uses Markdown parsing to support `**bold**`.

## Animation Assets (Initial Mapping)
Maintain RMIntro ordering (1,2,6,3,4,5) and map to existing .tgs:
1 -> IntroMessage
2 -> IntroPhone
6 -> IntroFragment
3 -> IntroPassword
4 -> IntroMail
5 -> IntroLetter

Only the current page animation is visible/playing. Others pause for perf.

## Lifecycle
- Controller calls Node `setIsActive(true/false)` on appear/disappear.
- Node pauses all animations when inactive.
- Snapshot methods provide transition assets for splash->phone entry.

## Error Handling
- Keep existing localization flow; no new error UI.
- UI is disabled while localization is applying and re-enabled on completion.

## Manual Test Checklist
- Swipe through 6 pages, dots update correctly.
- Start button and alt-language button tap actions work.
- Suggested language button appears under Start and is secondary.
- Transition from splash to phone entry keeps animation/text snapshot.
- Layout on small iPhones and iPad (safe area, spacing).
- Background/foreground pauses/resumes animations without glitches.
