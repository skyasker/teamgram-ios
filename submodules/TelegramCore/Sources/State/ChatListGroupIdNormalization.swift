import Postbox

@inline(__always)
func isSupportedChatListGroupId(_ groupId: PeerGroupId) -> Bool {
    return groupId == .root
}

@inline(__always)
func normalizedChatListGroupId(_ groupId: PeerGroupId) -> PeerGroupId {
    let _ = groupId
    return .root
}

@inline(__always)
func normalizedChatListGroupId(_ folderId: Int32?) -> PeerGroupId {
    let _ = folderId
    return .root
}
