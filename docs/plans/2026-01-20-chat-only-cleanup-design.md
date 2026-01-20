# Chat-Only Cleanup Design

Date: 2026-01-20
Status: Approved

## Goal
Reduce the Telegram iOS codebase to a strict chat-only product with maximal simplicity.
Non-core features must be fully deleted (no parsing, no UI, no storage) to keep the
codebase minimal and readable.

## Core Feature Definition
Keep only chat-centric capabilities:
- Private chats, groups, channels
- All standard message types: text, photos, videos, files, voice messages, video messages,
  contacts, locations
- Emoji and sticker system
- Reactions
- Themes
- Chat folders

## Remove Completely
Delete all code, assets, and build targets for:
- Calls and live/voice chats (including WebRTC and related deps)
- Stories
- Bots (no bot accounts, bot dialogs, commands, inline, web apps)
- Mini apps / web apps
- Payments, gifts, stars
- Games and interactive dice-style emoji
- TON
- Polls and quizzes
- People Nearby / nearby groups
- Premium subscription and premium gating
- Secret chats
- Apple Watch targets/resources

Behavior requirement: upstream data for removed features must not be parsed; downstream UI
must not display placeholders.

## Principles
- Prefer deletion over stubbing; remove targets and files when feature-specific.
- For mixed modules, surgically remove non-core symbols and shrink exports.
- No hidden entry points; remove navigation routes, settings items, menus, and actions.
- Avoid logging raw payloads for unsupported features.

## Approach Options
Recommended: hard delete + build-graph cleanup. Remove feature targets and modules first,
then follow compile errors to delete references and reduce dependencies. This yields the
smallest and cleanest end state.

## Removal Strategy
1. **Build graph first**
   - Remove Bazel targets and source sets for deleted features.
   - Delete feature-only resources and Info.plist strings.

2. **Module and source cleanup**
   - Delete feature-specific submodules in `submodules/` and `Telegram/`.
   - For mixed modules, remove non-core types and functions and adjust exports.

3. **Networking and parsing**
   - Remove TL schema parsing for bots, payments, gifts, stars, mini apps, games, polls,
     stories, secret chats, and premium signals.
   - Discard unsupported updates early so data never enters the model layer.

4. **Storage and migrations**
   - Remove feature-only entities and migrations.
   - Keep only minimal placeholders if required by existing DB schema, without usage.

5. **UI cleanup**
   - Remove entry points: settings items, context menus, chat action sheets, and attach panel
     entries for deleted features.
   - Remove renderers for deleted message types and service messages.

6. **Third-party dependencies**
   - Remove WebRTC and other third-party libs only used by deleted features.

## Error Handling
- If unsupported updates are encountered, silently discard or log a redacted marker only.
- Do not log raw payloads for privacy.

## Verification
- Compile relevant chat targets after target removal.
- Manual smoke check: launch, login, open chat, send/receive text + media, view stickers and
  reactions, use chat folders.

## Notes
- No bot dialogs or bot-related message parsing.
- Location messages are retained; People Nearby is removed.
- Voice and video messages are retained; calls and live chats are removed.

