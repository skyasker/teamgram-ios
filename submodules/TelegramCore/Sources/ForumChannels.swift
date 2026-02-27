import Foundation
import SwiftSignalKit
import Postbox
import TelegramApi

public extension EngineMessageHistoryThread {
    final class Info: Equatable, Codable {
        private enum CodingKeys: String, CodingKey {
            case title
            case icon
            case iconColor
        }
        
        public let title: String
        public let icon: Int64?
        public let iconColor: Int32
        
        public init(
            title: String,
            icon: Int64?,
            iconColor: Int32
        ) {
            self.title = title
            self.icon = icon
            self.iconColor = iconColor
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            self.title = try container.decode(String.self, forKey: .title)
            self.icon = try container.decodeIfPresent(Int64.self, forKey: .icon)
            self.iconColor = try container.decodeIfPresent(Int32.self, forKey: .iconColor) ?? 0
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(self.title, forKey: .title)
            try container.encodeIfPresent(self.icon, forKey: .icon)
            try container.encode(self.iconColor, forKey: .iconColor)
        }
        
        public static func ==(lhs: Info, rhs: Info) -> Bool {
            if lhs.title != rhs.title {
                return false
            }
            if lhs.icon != rhs.icon {
                return false
            }
            if lhs.iconColor != rhs.iconColor {
                return false
            }
            return true
        }
    }
}

public struct MessageHistoryThreadData: Codable, Equatable {
    private enum CodingKeys: CodingKey {
        case creationDate
        case isOwnedByMe
        case author
        case info
        case incomingUnreadCount
        case maxIncomingReadId
        case maxKnownMessageId
        case maxOutgoingReadId
        case isClosed
        case isHidden
        case notificationSettings
    }
    
    public var creationDate: Int32
    public var isOwnedByMe: Bool
    public var author: PeerId
    public var info: EngineMessageHistoryThread.Info
    public var incomingUnreadCount: Int32
    public var maxIncomingReadId: Int32 
    public var maxKnownMessageId: Int32
    public var maxOutgoingReadId: Int32
    public var isClosed: Bool
    public var isHidden: Bool
    public var notificationSettings: TelegramPeerNotificationSettings
    
    public init(
        creationDate: Int32,
        isOwnedByMe: Bool,
        author: PeerId,
        info: EngineMessageHistoryThread.Info,
        incomingUnreadCount: Int32,
        maxIncomingReadId: Int32,
        maxKnownMessageId: Int32,
        maxOutgoingReadId: Int32,
        isClosed: Bool,
        isHidden: Bool,
        notificationSettings: TelegramPeerNotificationSettings
    ) {
        self.creationDate = creationDate
        self.isOwnedByMe = isOwnedByMe
        self.author = author
        self.info = info
        self.incomingUnreadCount = incomingUnreadCount
        self.maxIncomingReadId = maxIncomingReadId
        self.maxKnownMessageId = maxKnownMessageId
        self.maxOutgoingReadId = maxOutgoingReadId
        self.isClosed = isClosed
        self.isHidden = isHidden
        self.notificationSettings = notificationSettings
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.creationDate = try container.decode(Int32.self, forKey: .creationDate)
        self.isOwnedByMe = try container.decodeIfPresent(Bool.self, forKey: .isOwnedByMe) ?? false
        self.author = try container.decode(PeerId.self, forKey: .author)
        self.info = try container.decode(EngineMessageHistoryThread.Info.self, forKey: .info)
        self.incomingUnreadCount = try container.decode(Int32.self, forKey: .incomingUnreadCount)
        self.maxIncomingReadId = try container.decode(Int32.self, forKey: .maxIncomingReadId)
        self.maxKnownMessageId = try container.decode(Int32.self, forKey: .maxKnownMessageId)
        self.maxOutgoingReadId = try container.decode(Int32.self, forKey: .maxOutgoingReadId)
        self.isClosed = try container.decodeIfPresent(Bool.self, forKey: .isClosed) ?? false
        self.isHidden = try container.decodeIfPresent(Bool.self, forKey: .isHidden) ?? false
        self.notificationSettings = try container.decode(TelegramPeerNotificationSettings.self, forKey: .notificationSettings)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.creationDate, forKey: .creationDate)
        try container.encode(self.isOwnedByMe, forKey: .isOwnedByMe)
        try container.encode(self.author, forKey: .author)
        try container.encode(self.info, forKey: .info)
        try container.encode(self.incomingUnreadCount, forKey: .incomingUnreadCount)
        try container.encode(self.maxIncomingReadId, forKey: .maxIncomingReadId)
        try container.encode(self.maxKnownMessageId, forKey: .maxKnownMessageId)
        try container.encode(self.maxOutgoingReadId, forKey: .maxOutgoingReadId)
        try container.encode(self.isClosed, forKey: .isClosed)
        try container.encode(self.isHidden, forKey: .isHidden)
        try container.encode(self.notificationSettings, forKey: .notificationSettings)
    }
}

extension StoredMessageHistoryThreadInfo {
    init?(_ data: MessageHistoryThreadData) {
        guard let entry = CodableEntry(data) else {
            return nil
        }
        var mutedUntil: Int32?
        switch data.notificationSettings.muteState {
        case let .muted(until):
            mutedUntil = until
        case .unmuted, .default:
            break
        }
        self.init(data: entry, summary: Summary(
            totalUnreadCount: data.incomingUnreadCount,
            mutedUntil: mutedUntil
        ))
    }
}

struct StoreMessageHistoryThreadData {
    var data: MessageHistoryThreadData
    var topMessageId: Int32
    var unreadMentionCount: Int32
    var unreadReactionCount: Int32
}

struct PeerThreadCombinedState: Equatable, Codable {
    var validIndexBoundary: StoredPeerThreadCombinedState.Index?
    
    init(validIndexBoundary: StoredPeerThreadCombinedState.Index?) {
        self.validIndexBoundary = validIndexBoundary
    }
}

extension StoredPeerThreadCombinedState {
    init?(_ state: PeerThreadCombinedState) {
        guard let entry = CodableEntry(state) else {
            return nil
        }
        self.init(data: entry, validIndexBoundary: state.validIndexBoundary)
    }
}

struct LoadMessageHistoryThreadsResult {
    struct Item {
        var threadId: Int64
        var data: MessageHistoryThreadData?
        var topMessage: Int32
        var unreadMentionsCount: Int32
        var unreadReactionsCount: Int32
        var index: StoredPeerThreadCombinedState.Index?
        
        init(
            threadId: Int64,
            data: MessageHistoryThreadData?,
            topMessage: Int32,
            unreadMentionsCount: Int32,
            unreadReactionsCount: Int32,
            index: StoredPeerThreadCombinedState.Index
        ) {
            self.threadId = threadId
            self.data = data
            self.topMessage = topMessage
            self.unreadMentionsCount = unreadMentionsCount
            self.unreadReactionsCount = unreadReactionsCount
            self.index = index
        }
    }
    
    var peerId: PeerId
    var items: [Item]
    var pinnedThreadIds: [Int64]?
    var combinedState: PeerThreadCombinedState
    var messages: [StoreMessage]
    var users: [Api.User]
    var chats: [Api.Chat]
    
    init(
        peerId: PeerId,
        items: [Item],
        messages: [StoreMessage],
        pinnedThreadIds: [Int64]?,
        combinedState: PeerThreadCombinedState,
        users: [Api.User],
        chats: [Api.Chat]
    ) {
        self.peerId = peerId
        self.items = items
        self.messages = messages
        self.pinnedThreadIds = pinnedThreadIds
        self.combinedState = combinedState
        self.users = users
        self.chats = chats
    }
}

enum LoadMessageHistoryThreadsError {
    case generic
}

public func _internal_fillSavedMessageHistory(accountPeerId: PeerId, postbox: Postbox, network: Network) -> Signal<Never, NoError> {
    enum PassResult {
        case restart
    }
    let fillSignal = (postbox.transaction { transaction -> Range<Int>? in
        let holes = transaction.getHoles(peerId: accountPeerId, namespace: Namespaces.Message.Cloud)
        return holes.rangeView.last
    }
    |> castError(PassResult.self)
    |> mapToSignal { range -> Signal<Never, PassResult> in
        if let range {
            return fetchMessageHistoryHole(
                accountPeerId: accountPeerId,
                source: .network(network),
                postbox: postbox,
                peerInput: .direct(peerId: accountPeerId, threadId: nil),
                namespace: Namespaces.Message.Cloud,
                direction: .range(
                    start: MessageId(peerId: accountPeerId, namespace: Namespaces.Message.Cloud, id: Int32(range.upperBound) - 1),
                    end: MessageId(peerId: accountPeerId, namespace: Namespaces.Message.Cloud, id: Int32(range.lowerBound) - 1)
                ),
                space: .everywhere,
                count: 100
            )
            |> ignoreValues
            |> castError(PassResult.self)
            |> then(.fail(.restart))
        } else {
            return .complete()
        }
    })
    |> restartIfError
    
    let applySignal = postbox.transaction { transaction -> Void in
        var topMessages: [Int64: Message] = [:]
        transaction.scanTopMessages(peerId: accountPeerId, namespace: Namespaces.Message.Cloud, limit: 100000, { message in
            if let threadId = message.threadId {
                if let current = topMessages[threadId] {
                    if current.id < message.id {
                        topMessages[threadId] = message
                    }
                } else {
                    topMessages[threadId] = message
                }
            }
            
            return true
        })
        
        
        var items: [LoadMessageHistoryThreadsResult.Item] = []
        for message in topMessages.values.sorted(by: { $0.id > $1.id }) {
            guard let threadId = message.threadId else {
                continue
            }
            items.append(LoadMessageHistoryThreadsResult.Item(
                threadId: threadId,
                data: MessageHistoryThreadData(
                    creationDate: 0,
                    isOwnedByMe: true,
                    author: accountPeerId,
                    info: EngineMessageHistoryThread.Info(title: "", icon: nil, iconColor: 0),
                    incomingUnreadCount: 0,
                    maxIncomingReadId: 0,
                    maxKnownMessageId: 0,
                    maxOutgoingReadId: 0,
                    isClosed: false,
                    isHidden: false,
                    notificationSettings: TelegramPeerNotificationSettings.defaultSettings
                ),
                topMessage: message.id.id,
                unreadMentionsCount: 0,
                unreadReactionsCount: 0,
                index: StoredPeerThreadCombinedState.Index(timestamp: message.timestamp, threadId: threadId, messageId: message.id.id)
            ))
        }
        
        let result = LoadMessageHistoryThreadsResult(
            peerId: accountPeerId,
            items: items,
            messages: [],
            pinnedThreadIds: nil,
            combinedState: PeerThreadCombinedState(validIndexBoundary: StoredPeerThreadCombinedState.Index(timestamp: 0, threadId: 0, messageId: 1)),
            users: [],
            chats: []
        )
        
        applyLoadMessageHistoryThreadsResults(accountPeerId: accountPeerId, transaction: transaction, results: [result])
    }
    |> ignoreValues
    
    return fillSignal
    |> then(applySignal)
}

func _internal_requestMessageHistoryThreads(accountPeerId: PeerId, postbox: Postbox, network: Network, peerId: PeerId, query: String?, offsetIndex: StoredPeerThreadCombinedState.Index?, limit: Int) -> Signal<LoadMessageHistoryThreadsResult, LoadMessageHistoryThreadsError> {
    if peerId == accountPeerId {
        var flags: Int32 = 0
        flags = 0
        
        var offsetDate: Int32 = 0
        var offsetId: Int32 = 0
        var offsetPeer: Api.InputPeer = .inputPeerEmpty
        if let offsetIndex = offsetIndex {
            offsetDate = offsetIndex.timestamp
            offsetId = offsetIndex.messageId
            //TODO:api
            offsetPeer = .inputPeerEmpty
        }
        let signal: Signal<LoadMessageHistoryThreadsResult, LoadMessageHistoryThreadsError> = network.request(Api.functions.messages.getSavedDialogs(
            flags: flags,
            offsetDate: offsetDate,
            offsetId: offsetId,
            offsetPeer: offsetPeer,
            limit: Int32(limit),
            hash: 0
        ))
        |> `catch` { error -> Signal<Api.messages.SavedDialogs, LoadMessageHistoryThreadsError> in
            if error.errorDescription == "SAVED_DIALOGS_UNSUPPORTED" {
                return .never()
            } else {
                return .fail(.generic)
            }
        }
        |> mapToSignal { result -> Signal<LoadMessageHistoryThreadsResult, LoadMessageHistoryThreadsError> in
            switch result {
            case .savedDialogs(let dialogs, let messages, let chats, let users), .savedDialogsSlice(_, let dialogs, let messages, let chats, let users):
                var items: [LoadMessageHistoryThreadsResult.Item] = []
                var pinnedIds: [Int64] = []
                
                let addedMessages = messages.compactMap { message -> StoreMessage? in
                    return StoreMessage(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: false)
                }
                
                var minIndex: StoredPeerThreadCombinedState.Index?
                
                for dialog in dialogs {
                    switch dialog {
                    case let .savedDialog(flags, peer, topMessage):
                        if (flags & (1 << 2)) != 0 {
                            pinnedIds.append(peer.peerId.toInt64())
                        }
                        
                        let data = MessageHistoryThreadData(
                            creationDate: 0,
                            isOwnedByMe: true,
                            author: peer.peerId,
                            info: EngineMessageHistoryThread.Info(
                                title: "",
                                icon: nil,
                                iconColor: 0
                            ),
                            incomingUnreadCount: 0,
                            maxIncomingReadId: 0,
                            maxKnownMessageId: topMessage,
                            maxOutgoingReadId: 0,
                            isClosed: false,
                            isHidden: false,
                            notificationSettings: TelegramPeerNotificationSettings.defaultSettings
                        )
                        
                        var topTimestamp: Int32 = 1
                        for message in addedMessages {
                            if message.id.peerId == peerId && message.threadId == peer.peerId.toInt64() {
                                topTimestamp = max(topTimestamp, message.timestamp)
                            }
                        }
                        
                        let topicIndex = StoredPeerThreadCombinedState.Index(timestamp: topTimestamp, threadId: peer.peerId.toInt64(), messageId: topMessage)
                        if let minIndexValue = minIndex {
                            if topicIndex < minIndexValue {
                                minIndex = topicIndex
                            }
                        } else {
                            minIndex = topicIndex
                        }
                        
                        items.append(LoadMessageHistoryThreadsResult.Item(
                            threadId: peer.peerId.toInt64(),
                            data: data,
                            topMessage: topMessage,
                            unreadMentionsCount: 0,
                            unreadReactionsCount: 0,
                            index: topicIndex
                        ))
                    }
                }
                
                var pinnedThreadIds: [Int64]?
                if offsetIndex == nil {
                    pinnedThreadIds = pinnedIds
                }
                
                var nextIndex: StoredPeerThreadCombinedState.Index
                if dialogs.count != 0 {
                    nextIndex = minIndex ?? StoredPeerThreadCombinedState.Index(timestamp: 0, threadId: 0, messageId: 1)
                } else {
                    nextIndex = StoredPeerThreadCombinedState.Index(timestamp: 0, threadId: 0, messageId: 1)
                }
                if let offsetIndex = offsetIndex, nextIndex == offsetIndex {
                    nextIndex = StoredPeerThreadCombinedState.Index(timestamp: 0, threadId: 0, messageId: 1)
                }
                
                let combinedState = PeerThreadCombinedState(validIndexBoundary: nextIndex)
                
                return .single(LoadMessageHistoryThreadsResult(
                    peerId: peerId,
                    items: items,
                    messages: addedMessages,
                    pinnedThreadIds: pinnedThreadIds,
                    combinedState: combinedState,
                    users: users,
                    chats: chats
                ))
            case .savedDialogsNotModified:
                return .complete()
            }
        }
        return signal
    } else {
        let _ = postbox
        let _ = network
        let _ = query
        let _ = offsetIndex
        let _ = limit
        return .single(LoadMessageHistoryThreadsResult(
            peerId: peerId,
            items: [],
            messages: [],
            pinnedThreadIds: offsetIndex == nil ? [] : nil,
            combinedState: PeerThreadCombinedState(validIndexBoundary: StoredPeerThreadCombinedState.Index(timestamp: 0, threadId: 0, messageId: 1)),
            users: [],
            chats: []
        ))
    }
}

func applyLoadMessageHistoryThreadsResults(accountPeerId: PeerId, transaction: Transaction, results: [LoadMessageHistoryThreadsResult]) {
    for result in results {
        let parsedPeers = AccumulatedPeers(transaction: transaction, chats: result.chats, users: result.users)
        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
        
        let _ = InternalAccountState.addMessages(transaction: transaction, messages: result.messages, location: .Random)
        
        for item in result.items {
            let info: StoredMessageHistoryThreadInfo?
            if let data = item.data {
                info = StoredMessageHistoryThreadInfo(data)
            } else {
                info = telegramPostboxSeedConfiguration.automaticThreadIndexInfo(result.peerId, item.threadId)
            }
            guard let info else {
                continue
            }
            
            transaction.setMessageHistoryThreadInfo(peerId: result.peerId, threadId: item.threadId, info: info)
            
            transaction.replaceMessageTagSummary(peerId: result.peerId, threadId: item.threadId, tagMask: .unseenPersonalMessage, namespace: Namespaces.Message.Cloud, customTag: nil, count: item.unreadMentionsCount, maxId: item.topMessage)
            transaction.replaceMessageTagSummary(peerId: result.peerId, threadId: item.threadId, tagMask: .unseenReaction, namespace: Namespaces.Message.Cloud, customTag: nil, count: item.unreadReactionsCount, maxId: item.topMessage)
            
            if item.topMessage != 0 {
                transaction.removeHole(peerId: result.peerId, threadId: item.threadId, namespace: Namespaces.Message.Cloud, space: .everywhere, range: item.topMessage ... (Int32.max - 1))
            }
            
            for message in result.messages {
                if message.id.peerId == result.peerId && message.threadId == item.threadId {
                    if case let .Id(messageId) = message.id {
                        for media in message.media {
                            if let action = media as? TelegramMediaAction {
                                if case .topicCreated = action.action {
                                    transaction.removeHole(peerId: messageId.peerId, threadId: item.threadId, namespace: Namespaces.Message.Cloud, space: .everywhere, range: 1 ... messageId.id)
                                }
                            }
                        }
                    }
                }
            }
        }
        
        if let pinnedThreadIds = result.pinnedThreadIds {
            transaction.setPeerPinnedThreads(peerId: result.peerId, threadIds: pinnedThreadIds)
        }
        
        if let entry = StoredPeerThreadCombinedState(result.combinedState) {
            transaction.setPeerThreadCombinedState(peerId: result.peerId, state: entry)
        }
    }
}

public extension EngineMessageHistoryThread {
    struct NotificationException: Equatable {
        public var threadId: Int64
        public var info: EngineMessageHistoryThread.Info
        public var notificationSettings: EnginePeer.NotificationSettings
        
        public init(
            threadId: Int64,
            info: EngineMessageHistoryThread.Info,
            notificationSettings: EnginePeer.NotificationSettings
        ) {
            self.threadId = threadId
            self.info = info
            self.notificationSettings = notificationSettings
        }
    }
}
