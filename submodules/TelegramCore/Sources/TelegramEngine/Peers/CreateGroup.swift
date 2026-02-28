import Foundation
import Postbox
import SwiftSignalKit

public enum CreateGroupError {
    case generic
    case privacy
    case restricted
    case tooMuchJoined
    case tooMuchLocationBasedGroups
    case serverProvided(String)
}

public struct CreateGroupResult {
    public var peerId: EnginePeer.Id
    public var result: TelegramInvitePeersResult
    
    public init(
        peerId: EnginePeer.Id,
        result: TelegramInvitePeersResult
    ) {
        self.peerId = peerId
        self.result = result
    }
}

func _internal_createGroup(account: Account, title: String, peerIds: [PeerId], ttlPeriod: Int32?) -> Signal<CreateGroupResult?, CreateGroupError> {
    let _ = ttlPeriod
    
    let mapCreateChannelError: (CreateChannelError) -> CreateGroupError = { error in
        switch error {
        case .generic:
            return .generic
        case .restricted:
            return .restricted
        case .tooMuchJoined:
            return .tooMuchJoined
        case .tooMuchLocationBasedGroups:
            return .tooMuchLocationBasedGroups
        case let .serverProvided(text):
            return .serverProvided(text)
        }
    }
    let mapAddChannelMembersError: (AddChannelMemberError) -> CreateGroupError = { error in
        switch error {
        case .restricted(_), .notMutualContact:
            return .privacy
        case .tooMuchJoined:
            return .tooMuchJoined
        case .generic, .limitExceeded, .bot(_), .botDoesntSupportGroups, .tooMuchBots, .kicked:
            return .generic
        }
    }
    
    return _internal_createSupergroup(
        postbox: account.postbox,
        network: account.network,
        stateManager: account.stateManager,
        title: title,
        description: nil,
        username: nil
    )
    |> mapError(mapCreateChannelError)
    |> mapToSignal { peerId -> Signal<CreateGroupResult?, CreateGroupError> in
        if peerIds.isEmpty {
            return .single(
                CreateGroupResult(
                    peerId: peerId,
                    result: TelegramInvitePeersResult(forbiddenPeers: [])
                )
            )
            |> map(Optional.init)
            |> castError(CreateGroupError.self)
        } else {
            return _internal_addChannelMembers(account: account, peerId: peerId, memberIds: peerIds)
            |> mapError(mapAddChannelMembersError)
            |> map { inviteResult -> CreateGroupResult? in
                return CreateGroupResult(peerId: peerId, result: inviteResult)
            }
        }
    }
}
