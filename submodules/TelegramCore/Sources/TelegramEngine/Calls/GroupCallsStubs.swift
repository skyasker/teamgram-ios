import Foundation
import Postbox
import SwiftSignalKit

public struct GroupCallInfo: Equatable {
    public var id: Int64
    public var accessHash: Int64
    public var participantCount: Int
    public var streamDcId: Int32?
    public var title: String?
    public var scheduleTimestamp: Int32?
    public var subscribedToScheduled: Bool
    public var recordingStartTimestamp: Int32?
    public var sortAscending: Bool
    public var defaultParticipantsAreMuted: GroupCallParticipantsContext.State.DefaultParticipantsAreMuted?
    public var isVideoEnabled: Bool
    public var unmutedVideoLimit: Int32?
    public var isStream: Bool?
    public var upgradedPrivateCallId: Int64?

    public init(
        id: Int64,
        accessHash: Int64,
        participantCount: Int,
        streamDcId: Int32?,
        title: String?,
        scheduleTimestamp: Int32?,
        subscribedToScheduled: Bool,
        recordingStartTimestamp: Int32?,
        sortAscending: Bool,
        defaultParticipantsAreMuted: GroupCallParticipantsContext.State.DefaultParticipantsAreMuted?,
        isVideoEnabled: Bool,
        unmutedVideoLimit: Int32?,
        isStream: Bool?,
        upgradedPrivateCallId: Int64?
    ) {
        self.id = id
        self.accessHash = accessHash
        self.participantCount = participantCount
        self.streamDcId = streamDcId
        self.title = title
        self.scheduleTimestamp = scheduleTimestamp
        self.subscribedToScheduled = subscribedToScheduled
        self.recordingStartTimestamp = recordingStartTimestamp
        self.sortAscending = sortAscending
        self.defaultParticipantsAreMuted = defaultParticipantsAreMuted
        self.isVideoEnabled = isVideoEnabled
        self.unmutedVideoLimit = unmutedVideoLimit
        self.isStream = isStream
        self.upgradedPrivateCallId = upgradedPrivateCallId
    }
}

public struct GroupCallSummary: Equatable {
    public var info: GroupCallInfo
    public var topParticipants: [GroupCallParticipantsContext.Participant]

    public init(info: GroupCallInfo, topParticipants: [GroupCallParticipantsContext.Participant]) {
        self.info = info
        self.topParticipants = topParticipants
    }
}

public enum GetCurrentGroupCallError {
    case generic
}

public enum CreateGroupCallError {
    case generic
}

public enum StartScheduledGroupCallError {
    case generic
}

public enum ToggleScheduledGroupCallSubscriptionError {
    case generic
}

public enum UpdateGroupCallJoinAsPeerError {
    case generic
}

public enum GetGroupCallParticipantsError {
    case generic
}

public enum JoinGroupCallError {
    case generic
}

public struct JoinGroupCallResult {
    public enum ConnectionMode {
        case none
        case rtc
        case broadcast
    }

    public var callInfo: GroupCallInfo
    public var connectionMode: ConnectionMode
    public var clientParams: String
    public var localSsrc: UInt32
    public var participantsState: GroupCallParticipantsContext.State

    public init(callInfo: GroupCallInfo, connectionMode: ConnectionMode, clientParams: String, localSsrc: UInt32, participantsState: GroupCallParticipantsContext.State) {
        self.callInfo = callInfo
        self.connectionMode = connectionMode
        self.clientParams = clientParams
        self.localSsrc = localSsrc
        self.participantsState = participantsState
    }
}

public struct JoinGroupCallAsScreencastResult {
    public var clientParams: String
    public var localSsrc: UInt32

    public init(clientParams: String, localSsrc: UInt32) {
        self.clientParams = clientParams
        self.localSsrc = localSsrc
    }
}

public enum LeaveGroupCallAsScreencastError {
    case generic
}

public enum LeaveGroupCallError {
    case generic
}

public enum StopGroupCallError {
    case generic
}

public enum InviteToGroupCallError {
    case generic
}

public struct GroupCallInviteLinks {
    public var listenerLink: String
    public var speakerLink: String?

    public init(listenerLink: String, speakerLink: String?) {
        self.listenerLink = listenerLink
        self.speakerLink = speakerLink
    }
}

public enum EditGroupCallTitleError {
    case generic
}

public final class GroupCallParticipantsContext {
    public struct State: Equatable {
        public struct DefaultParticipantsAreMuted: Equatable {
            public var isMuted: Bool
            public var canChange: Bool

            public init(isMuted: Bool, canChange: Bool) {
                self.isMuted = isMuted
                self.canChange = canChange
            }
        }

        public var title: String?
        public var scheduleTimestamp: Int32?
        public var subscribedToScheduled: Bool
        public var isStream: Bool
        public var sortAscending: Bool
        public var participants: [Participant]
        public var nextParticipantsFetchOffset: String?
        public var adminIds: Set<PeerId>
        public var isCreator: Bool
        public var totalCount: Int
        public var defaultParticipantsAreMuted: DefaultParticipantsAreMuted
        public var isVideoEnabled: Bool
        public var unmutedVideoLimit: Int32?
        public var upgradedPrivateCallId: Int64?

        public init(
            title: String?,
            scheduleTimestamp: Int32?,
            subscribedToScheduled: Bool,
            isStream: Bool,
            sortAscending: Bool,
            participants: [Participant],
            nextParticipantsFetchOffset: String?,
            adminIds: Set<PeerId>,
            isCreator: Bool,
            totalCount: Int,
            defaultParticipantsAreMuted: DefaultParticipantsAreMuted,
            isVideoEnabled: Bool,
            unmutedVideoLimit: Int32?,
            upgradedPrivateCallId: Int64?
        ) {
            self.title = title
            self.scheduleTimestamp = scheduleTimestamp
            self.subscribedToScheduled = subscribedToScheduled
            self.isStream = isStream
            self.sortAscending = sortAscending
            self.participants = participants
            self.nextParticipantsFetchOffset = nextParticipantsFetchOffset
            self.adminIds = adminIds
            self.isCreator = isCreator
            self.totalCount = totalCount
            self.defaultParticipantsAreMuted = defaultParticipantsAreMuted
            self.isVideoEnabled = isVideoEnabled
            self.unmutedVideoLimit = unmutedVideoLimit
            self.upgradedPrivateCallId = upgradedPrivateCallId
        }
    }

    public struct ServiceState: Equatable {
        public init() {
        }
    }

    public struct Participant: Equatable {
        public struct MuteState: Equatable {
            public var canUnmute: Bool
            public var mutedByYou: Bool

            public init(canUnmute: Bool, mutedByYou: Bool) {
                self.canUnmute = canUnmute
                self.mutedByYou = mutedByYou
            }
        }

        public struct VideoDescription: Equatable {
            public struct SsrcGroup: Equatable {
                public var semantics: String
                public var ssrcs: [UInt32]

                public init(semantics: String, ssrcs: [UInt32]) {
                    self.semantics = semantics
                    self.ssrcs = ssrcs
                }
            }

            public var endpointId: String
            public var ssrcGroups: [SsrcGroup]
            public var audioSsrc: UInt32?
            public var isPaused: Bool

            public init(endpointId: String, ssrcGroups: [SsrcGroup], audioSsrc: UInt32?, isPaused: Bool) {
                self.endpointId = endpointId
                self.ssrcGroups = ssrcGroups
                self.audioSsrc = audioSsrc
                self.isPaused = isPaused
            }
        }

        public var peer: EnginePeer
        public var ssrc: UInt32?
        public var joinTimestamp: Int32
        public var activityTimestamp: Double?
        public var raiseHandRating: Int64?
        public var hasRaiseHand: Bool
        public var muteState: MuteState?
        public var videoDescription: VideoDescription?
        public var presentationDescription: VideoDescription?
        public var displayOrder: Int32?

        public init(
            peer: EnginePeer,
            ssrc: UInt32?,
            joinTimestamp: Int32,
            activityTimestamp: Double?,
            raiseHandRating: Int64?,
            hasRaiseHand: Bool,
            muteState: MuteState?,
            videoDescription: VideoDescription?,
            presentationDescription: VideoDescription?,
            displayOrder: Int32?
        ) {
            self.peer = peer
            self.ssrc = ssrc
            self.joinTimestamp = joinTimestamp
            self.activityTimestamp = activityTimestamp
            self.raiseHandRating = raiseHandRating
            self.hasRaiseHand = hasRaiseHand
            self.muteState = muteState
            self.videoDescription = videoDescription
            self.presentationDescription = presentationDescription
            self.displayOrder = displayOrder
        }

        public static func == (lhs: Participant, rhs: Participant) -> Bool {
            return lhs.peer.id == rhs.peer.id
            && lhs.ssrc == rhs.ssrc
            && lhs.joinTimestamp == rhs.joinTimestamp
            && lhs.activityTimestamp == rhs.activityTimestamp
            && lhs.raiseHandRating == rhs.raiseHandRating
            && lhs.hasRaiseHand == rhs.hasRaiseHand
            && lhs.muteState == rhs.muteState
            && lhs.videoDescription == rhs.videoDescription
            && lhs.presentationDescription == rhs.presentationDescription
            && lhs.displayOrder == rhs.displayOrder
        }

        public static func compare(lhs: Participant, rhs: Participant, sortAscending: Bool) -> Bool {
            if sortAscending {
                return lhs.joinTimestamp < rhs.joinTimestamp
            } else {
                return lhs.joinTimestamp > rhs.joinTimestamp
            }
        }
    }

    public let id: Int64
    public let accessHash: Int64

    public init(account: Account, peerId: PeerId?, myPeerId: PeerId, id: Int64, accessHash: Int64, state: State, previousServiceState: ServiceState?) {
        let _ = account
        let _ = peerId
        let _ = myPeerId
        let _ = state
        let _ = previousServiceState

        self.id = id
        self.accessHash = accessHash
    }
}

public final class AudioBroadcastDataSource {
    public init() {
    }
}

public struct GetAudioBroadcastPartResult {
    public enum Status {
        case data(Data)
        case notReady
        case resyncNeeded
        case rejoinNeeded
    }

    public var responseTimestamp: Double
    public var status: Status

    public init(responseTimestamp: Double, status: Status) {
        self.responseTimestamp = responseTimestamp
        self.status = status
    }
}

public struct GroupCallStreamCredentials: Equatable {
    public var url: String
    public var streamKey: String

    public init(url: String, streamKey: String) {
        self.url = url
        self.streamKey = streamKey
    }
}

public enum GetGroupCallStreamCredentialsError {
    case generic
}

private func disabledGroupCallInfo(id: Int64, accessHash: Int64) -> GroupCallInfo {
    return GroupCallInfo(
        id: id,
        accessHash: accessHash,
        participantCount: 0,
        streamDcId: nil,
        title: nil,
        scheduleTimestamp: nil,
        subscribedToScheduled: false,
        recordingStartTimestamp: nil,
        sortAscending: true,
        defaultParticipantsAreMuted: .init(isMuted: false, canChange: false),
        isVideoEnabled: false,
        unmutedVideoLimit: nil,
        isStream: nil,
        upgradedPrivateCallId: nil
    )
}

private func disabledParticipantsState() -> GroupCallParticipantsContext.State {
    return GroupCallParticipantsContext.State(
        title: nil,
        scheduleTimestamp: nil,
        subscribedToScheduled: false,
        isStream: false,
        sortAscending: true,
        participants: [],
        nextParticipantsFetchOffset: nil,
        adminIds: Set(),
        isCreator: false,
        totalCount: 0,
        defaultParticipantsAreMuted: .init(isMuted: false, canChange: false),
        isVideoEnabled: false,
        unmutedVideoLimit: nil,
        upgradedPrivateCallId: nil
    )
}

func _internal_getCurrentGroupCall(account: Account, callId: Int64, accessHash: Int64, peerId: PeerId? = nil) -> Signal<GroupCallSummary?, GetCurrentGroupCallError> {
    let _ = account
    let _ = callId
    let _ = accessHash
    let _ = peerId
    return .single(nil)
}

func _internal_createGroupCall(account: Account, peerId: PeerId, title: String?, scheduleDate: Int32?, isExternalStream: Bool) -> Signal<GroupCallInfo, CreateGroupCallError> {
    let _ = account
    let _ = peerId
    let _ = title
    let _ = scheduleDate
    let _ = isExternalStream
    return .fail(.generic)
}

func _internal_startScheduledGroupCall(account: Account, peerId: PeerId, callId: Int64, accessHash: Int64) -> Signal<GroupCallInfo, StartScheduledGroupCallError> {
    let _ = account
    let _ = peerId
    return .single(disabledGroupCallInfo(id: callId, accessHash: accessHash))
}

func _internal_toggleScheduledGroupCallSubscription(account: Account, peerId: PeerId, callId: Int64, accessHash: Int64, subscribe: Bool) -> Signal<Void, ToggleScheduledGroupCallSubscriptionError> {
    let _ = account
    let _ = peerId
    let _ = callId
    let _ = accessHash
    let _ = subscribe
    return .single(Void())
}

func _internal_updateGroupCallJoinAsPeer(account: Account, peerId: PeerId, joinAs: PeerId) -> Signal<Never, UpdateGroupCallJoinAsPeerError> {
    let _ = account
    let _ = peerId
    let _ = joinAs
    return .complete()
}

func _internal_getGroupCallParticipants(account: Account, callId: Int64, accessHash: Int64, offset: String, ssrcs: [UInt32], limit: Int32, sortAscending: Bool?) -> Signal<GroupCallParticipantsContext.State, GetGroupCallParticipantsError> {
    let _ = account
    let _ = callId
    let _ = accessHash
    let _ = offset
    let _ = ssrcs
    let _ = limit
    let _ = sortAscending
    return .single(disabledParticipantsState())
}

func _internal_joinGroupCall(account: Account, peerId: PeerId?, joinAs: PeerId?, callId: Int64, accessHash: Int64, preferMuted: Bool, joinPayload: String, peerAdminIds: Signal<[PeerId], NoError>, inviteHash: String? = nil, keyFingerprint: Int64?) -> Signal<JoinGroupCallResult, JoinGroupCallError> {
    let _ = account
    let _ = peerId
    let _ = joinAs
    let _ = callId
    let _ = accessHash
    let _ = preferMuted
    let _ = joinPayload
    let _ = peerAdminIds
    let _ = inviteHash
    let _ = keyFingerprint
    return .fail(.generic)
}

func _internal_joinGroupCallAsScreencast(account: Account, callId: Int64, accessHash: Int64, joinPayload: String) -> Signal<JoinGroupCallAsScreencastResult, JoinGroupCallError> {
    let _ = account
    let _ = callId
    let _ = accessHash
    let _ = joinPayload
    return .fail(.generic)
}

func _internal_leaveGroupCallAsScreencast(account: Account, callId: Int64, accessHash: Int64) -> Signal<Never, LeaveGroupCallAsScreencastError> {
    let _ = account
    let _ = callId
    let _ = accessHash
    return .complete()
}

func _internal_leaveGroupCall(account: Account, callId: Int64, accessHash: Int64, source: UInt32) -> Signal<Never, LeaveGroupCallError> {
    let _ = account
    let _ = callId
    let _ = accessHash
    let _ = source
    return .complete()
}

func _internal_stopGroupCall(account: Account, peerId: PeerId?, callId: Int64, accessHash: Int64) -> Signal<Never, StopGroupCallError> {
    let _ = account
    let _ = peerId
    let _ = callId
    let _ = accessHash
    return .complete()
}

func _internal_checkGroupCall(account: Account, callId: Int64, accessHash: Int64, ssrcs: [UInt32]) -> Signal<[UInt32], NoError> {
    let _ = account
    let _ = callId
    let _ = accessHash
    let _ = ssrcs
    return .single([])
}

func _internal_inviteToGroupCall(account: Account, callId: Int64, accessHash: Int64, peerId: PeerId) -> Signal<Never, InviteToGroupCallError> {
    let _ = account
    let _ = callId
    let _ = accessHash
    let _ = peerId
    return .complete()
}

func _internal_groupCallInviteLinks(account: Account, callId: Int64, accessHash: Int64) -> Signal<GroupCallInviteLinks?, NoError> {
    let _ = account
    let _ = callId
    let _ = accessHash
    return .single(nil)
}

func _internal_editGroupCallTitle(account: Account, callId: Int64, accessHash: Int64, title: String) -> Signal<Never, EditGroupCallTitleError> {
    let _ = account
    let _ = callId
    let _ = accessHash
    let _ = title
    return .complete()
}

func _internal_clearCachedGroupCallDisplayAsAvailablePeers(account: Account, peerId: PeerId) -> Signal<Never, NoError> {
    let _ = account
    let _ = peerId
    return .complete()
}

func _internal_cachedGroupCallDisplayAsAvailablePeers(account: Account, peerId: PeerId) -> Signal<[FoundPeer], NoError> {
    let _ = account
    let _ = peerId
    return .single([])
}

func _internal_getAudioBroadcastDataSource(account: Account, callId: Int64, accessHash: Int64) -> Signal<AudioBroadcastDataSource?, NoError> {
    let _ = account
    let _ = callId
    let _ = accessHash
    return .single(nil)
}

func _internal_getAudioBroadcastPart(dataSource: AudioBroadcastDataSource, callId: Int64, accessHash: Int64, timestampIdMilliseconds: Int64, durationMilliseconds: Int64) -> Signal<GetAudioBroadcastPartResult, NoError> {
    let _ = dataSource
    let _ = callId
    let _ = accessHash
    let _ = durationMilliseconds
    return .single(GetAudioBroadcastPartResult(responseTimestamp: Double(timestampIdMilliseconds), status: .notReady))
}

func _internal_getVideoBroadcastPart(dataSource: AudioBroadcastDataSource, callId: Int64, accessHash: Int64, timestampIdMilliseconds: Int64, durationMilliseconds: Int64, channelId: Int32, quality: Int32) -> Signal<GetAudioBroadcastPartResult, NoError> {
    let _ = dataSource
    let _ = callId
    let _ = accessHash
    let _ = durationMilliseconds
    let _ = channelId
    let _ = quality
    return .single(GetAudioBroadcastPartResult(responseTimestamp: Double(timestampIdMilliseconds), status: .notReady))
}

func _internal_getGroupCallStreamCredentials(account: Account, peerId: PeerId, revokePreviousCredentials: Bool) -> Signal<GroupCallStreamCredentials, GetGroupCallStreamCredentialsError> {
    let _ = account
    let _ = peerId
    let _ = revokePreviousCredentials
    return .fail(.generic)
}
