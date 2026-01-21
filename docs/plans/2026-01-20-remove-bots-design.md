# Remove Bots (End-to-End) Design

**Goal**: Remove all bot functionality end-to-end while keeping bot accounts and messages visible and rendered like normal users in chats.

## Scope
- Remove bot-specific protocol/types, engine capabilities, and UI entry points.
- Preserve rendering of bot-authored messages as normal messages with no special actions.
- Remove bot interactions: commands, inline queries, callback queries, bot keyboards, bot menus, start/stop flows, bot webviews.

## Architecture
- **Protocol/Model**: Strip bot flags/permissions, bot command data, inline query/result types, callback query payloads, bot keyboard structures. Keep generic message and peer types needed for normal chat rendering.
- **Engine/Services**: Remove bot discovery/search, bot command caches, inline bot query pipelines, bot start/stop logic, and bot-only updates/handlers. Any API that is only reachable via bot features is deleted; shared APIs stay.
- **UI**: Remove bot-specific UI components (command suggestions, bot profiles actions, inline result UI, bot keyboards/callback buttons). All `isBot`-guarded branches should fall back to normal user rendering.

## Behavior
- Bot accounts remain in chat lists and message history with standard user/peer presentation.
- Bot-specific affordances (start button, command list, inline results, special keyboard actions) are removed.
- Message sending/receiving behaves normally; bot-only actions are not available.

## Risk Control
- If a module is bot-only, delete it completely. If shared, remove only bot-related code paths.
- Compile after each batch removal to surface missing references early.
- No new tests (repo currently has no tests); rely on build and manual UI smoke.

## Verification
- Bazel build should succeed.
- Manual smoke: chats open, bot-authored messages render, no bot actions or inline bot UI are present.
