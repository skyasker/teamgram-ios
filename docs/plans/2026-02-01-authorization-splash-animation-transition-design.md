# Authorization Splash Animation Transition Design

## Context
The Display-based intro replaces RMIntro. Text and paging now render correctly. The remaining issue is animation transitions feeling jumpy when swiping between pages. The goal is to make the tgs animation feel smooth and natural during horizontal paging.

## Goals
- Smooth, continuous animation transition during horizontal swipe.
- Minimal visual "jump" when page changes.
- Maintain Telegram-style restraint (no flashy effects).
- Keep performance stable on older devices.

## Non-Goals
- Frame-scrubbing tgs animations.
- New animation assets.
- Major re-layout changes.

## Proposed Interaction
During scroll, display only the current and next animation nodes, and drive their opacity and transform by scroll progress.

Let:
- `pageWidth = scrollView.bounds.width`
- `p = clamp(scrollView.contentOffset.x / pageWidth, 0 ..< count-1)`
- `i = floor(p)`, `t = p - i` (0..1)

Then:
- Current page (i):
  - alpha: `1 - t`
  - scale: `1.0 - 0.04 * t`
  - translateX: `-12 * t`
- Next page (i+1):
  - alpha: `t`
  - scale: `0.96 + 0.04 * t`
  - translateX: `12 * (1 - t)`

Other pages:
- `alpha = 0`
- `isHidden = true`
- `visibility = false`

This yields a subtle crossfade with a gentle depth cue.

## Reduce Motion
If `presentationData.reduceMotion` is true:
- Skip scale and translate.
- Keep only alpha transition.

## State Alignment
On end of drag or deceleration:
- Set `currentPage = round(p)`.
- Reset the active page animation to alpha 1 and identity transform.
- Keep others hidden.

## Performance Considerations
Only two animations update each frame. All changes are GPU-friendly (alpha + transform), and layout is not recomputed during scroll.

## Test Plan (Manual)
- Swipe slowly between pages: animation should blend smoothly without popping.
- Swipe quickly: transitions should remain stable and not lag.
- Confirm page dots track the swipe continuously.
- Toggle reduce motion: transitions should remove scale/translate but retain fade.
