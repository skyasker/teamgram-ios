# Resolve Username Channel Fallback Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Ensure `contacts.resolveUsername` returns a channel chat entity for public channels/supergroups even when the enterprise plugin is unavailable.

**Architecture:** Keep the fix server-side and localized to the `contacts.resolveUsername` channel branch. Add a small fallback helper that prefers plugin-provided chats but falls back to locally built channel chats, using existing channel/participant/photo/username/location helpers so the returned chat matches the server's normal shape.

**Tech Stack:** Go, mtproto models, server helpers under `server/`, `go test`

---

### Task 1: Add failing regression tests

**Files:**
- Create: `/Users/xsun/x/apple/server/server/service_contacts_resolve_username_test.go`

**Step 1: Write the failing test**

Add tests that cover:

```go
func TestResolveUsernameChannelChatsFallsBackWhenPluginMissing(t *testing.T) {
    fallbackChat := mtproto.MakeTLChannel(&mtproto.Chat{Id: 10001, Title: "public"}).To_Chat()
    got := resolveUsernameChannelChats(nil, func() (*mtproto.Chat, error) {
        return fallbackChat, nil
    })
    if len(got) != 1 || got[0] != fallbackChat {
        t.Fatalf("expected fallback chat, got %#v", got)
    }
}

func TestResolveUsernameChannelChatsPrefersPluginChats(t *testing.T) {
    pluginChat := mtproto.MakeTLChannel(&mtproto.Chat{Id: 20002, Title: "plugin"}).To_Chat()
    got := resolveUsernameChannelChats([]*mtproto.Chat{pluginChat}, func() (*mtproto.Chat, error) {
        t.Fatalf("fallback builder should not be called when plugin chats exist")
        return nil, nil
    })
    if len(got) != 1 || got[0] != pluginChat {
        t.Fatalf("expected plugin chat, got %#v", got)
    }
}
```

**Step 2: Run test to verify it fails**

Run: `go test ./server -run 'TestResolveUsernameChannelChats'`

Expected: FAIL because `resolveUsernameChannelChats` does not exist yet.

### Task 2: Add a reusable local channel-chat builder

**Files:**
- Modify: `/Users/xsun/x/apple/server/server/helper_channel_dialogs.go`

**Step 1: Write minimal implementation**

Add a helper that can build a channel chat with an optional participant:

```go
func (s *Server) buildChannelChat(ctx context.Context, ch *database.ChannelsDO, participant *database.ChannelParticipantsDO) *mtproto.Chat
```

Requirements:
- Return `nil` only when `s`, `s.channel`, or `ch` is `nil`
- If `participant` is banned from viewing messages, return `channelForbidden`
- Otherwise build a normal channel chat
- Reuse existing photo, usernames, and location helpers
- Allow `participant == nil`, which should naturally produce `Left=true` via `applyChannelParticipantToChat`

Then keep `buildChannelChatForParticipant(...)` as a thin wrapper around the new helper so existing call sites remain unchanged.

**Step 2: Run focused tests**

Run: `go test ./server -run 'TestApplyChannelParticipantToChat'`

Expected: PASS

### Task 3: Implement resolveUsername channel fallback

**Files:**
- Modify: `/Users/xsun/x/apple/server/server/service_contacts.go`

**Step 1: Add minimal helper**

Add:

```go
func resolveUsernameChannelChats(pluginChats []*mtproto.Chat, buildFallback func() (*mtproto.Chat, error)) []*mtproto.Chat
```

Behavior:
- Return non-empty `pluginChats` immediately
- Otherwise call `buildFallback`
- If fallback returns a chat, wrap it in a one-element slice
- If fallback errors or returns `nil`, return an empty slice

**Step 2: Use the helper in `ContactsResolveUsername`**

In the `mtproto.PEER_CHANNEL` branch:
- Keep plugin behavior when it returns chats
- If plugin is missing or returns no chats, fetch the full channel row
- Load the current user's participant row via `loadChannelParticipants`
- Build the final chat with the new local helper
- Store that chat in `resolvedPeer.Chats`

**Step 3: Run the regression tests**

Run: `go test ./server -run 'TestResolveUsernameChannelChats'`

Expected: PASS

### Task 4: Verify no regression in existing channel chat helpers

**Files:**
- Existing tests only

**Step 1: Run existing focused tests**

Run: `go test ./server -run 'TestApplyChannelParticipantToChat|TestApplyChannelFullFlags'`

Expected: PASS

### Task 5: Final verification

**Files:**
- Modified: `/Users/xsun/x/apple/server/server/helper_channel_dialogs.go`
- Modified: `/Users/xsun/x/apple/server/server/service_contacts.go`
- Created: `/Users/xsun/x/apple/server/server/service_contacts_resolve_username_test.go`

**Step 1: Run complete focused package verification**

Run: `go test ./server`

Expected: PASS
