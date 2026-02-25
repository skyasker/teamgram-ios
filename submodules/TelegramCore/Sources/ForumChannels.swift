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

public enum CreateForumChannelTopicError {
    case generic
}

func _internal_createForumChannelTopic(account: Account, peerId: PeerId, title: String, iconColor: Int32, iconFileId: Int64?) -> Signal<Int64, CreateForumChannelTopicError> {
    let _ = account
    let _ = peerId
    let _ = title
    let _ = iconColor
    let _ = iconFileId
    return .fail(.generic)
}

public enum FetchForumChannelTopicResult {
    case progress
    case result(EngineMessageHistoryThread.Info?)
}

func _internal_fetchForumChannelTopic(account: Account, peerId: PeerId, threadId: Int64) -> Signal<FetchForumChannelTopicResult, NoError> {
    let _ = account
    let _ = peerId
    let _ = threadId
    return .single(.result(nil))
}

public enum EditForumChannelTopicError {
    case generic
}

func _internal_editForumChannelTopic(account: Account, peerId: PeerId, threadId: Int64, title: String, iconFileId: Int64?) -> Signal<Never, EditForumChannelTopicError> {
    let _ = account
    let _ = peerId
    let _ = threadId
    let _ = title
    let _ = iconFileId
    return .fail(.generic)
}

func _internal_setForumChannelTopicClosed(account: Account, id: EnginePeer.Id, threadId: Int64, isClosed: Bool) -> Signal<Never, EditForumChannelTopicError> {
    let _ = account
    let _ = id
    let _ = threadId
    let _ = isClosed
    return .fail(.generic)
}

func _internal_setForumChannelTopicHidden(account: Account, id: EnginePeer.Id, threadId: Int64, isHidden: Bool) -> Signal<Never, EditForumChannelTopicError> {
    let _ = account
    let _ = id
    let _ = threadId
    let _ = isHidden
    return .fail(.generic)
}

public enum SetForumChannelTopicPinnedError {
    case generic
    case limitReached(Int)
}

func _internal_setForumChannelPinnedTopics(account: Account, id: EnginePeer.Id, threadIds: [Int64]) -> Signal<Never, SetForumChannelTopicPinnedError> {
    if id == account.peerId {
        return account.postbox.transaction { transaction -> [Api.InputDialogPeer] in
            transaction.setPeerPinnedThreads(peerId: id, threadIds: threadIds)
            
            return threadIds.compactMap { transaction.getPeer(PeerId($0)).flatMap(apiInputPeer).flatMap({ .inputDialogPeer(peer: $0) }) }
        }
        |> castError(SetForumChannelTopicPinnedError.self)
        |> mapToSignal { inputPeers -> Signal<Never, SetForumChannelTopicPinnedError> in
            return account.network.request(Api.functions.messages.reorderPinnedSavedDialogs(flags: 1 << 0, order: inputPeers))
            |> mapError { _ -> SetForumChannelTopicPinnedError in
                return .generic
            }
            |> mapToSignal { _ -> Signal<Never, SetForumChannelTopicPinnedError> in
                return .complete()
            }
        }
    } else {
        let _ = account
        let _ = id
        let _ = threadIds
        return .fail(.generic)
    }
}

func _internal_setChannelForumMode(postbox: Postbox, network: Network, stateManager: AccountStateManager, peerId: PeerId, isForum: Bool) -> Signal<Never, NoError> {
    let _ = postbox
    let _ = network
    let _ = stateManager
    let _ = peerId
    let _ = isForum
    return .complete()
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

func _internal_forumChannelTopicNotificationExceptions(account: Account, id: EnginePeer.Id) -> Signal<[EngineMessageHistoryThread.NotificationException], NoError> {
    let _ = account
    let _ = id
    return .single([])
}

public func _internal_searchForumTopics(account: Account, peerId: EnginePeer.Id, query: String) -> Signal<[EngineChatList.Item], NoError> {
    let _ = account
    let _ = peerId
    let _ = query
    return .single([])
}

public final class ForumChannelTopics {
    private final class Impl {
        private let queue: Queue
        
        private let account: Account
        private let peerId: PeerId
        
        private let statePromise = Promise<State>()
        var state: Signal<State, NoError> {
            return self.statePromise.get()
        }
        
        private let loadMoreDisposable = MetaDisposable()
        private let updateDisposable = MetaDisposable()
        
        init(queue: Queue, account: Account, peerId: PeerId) {
            self.queue = queue
            self.account = account
            self.peerId = peerId
            
            self.updateDisposable.set(account.viewTracker.polledChannel(peerId: peerId).start())
        }
        
        deinit {
            assert(self.queue.isCurrent())
            
            self.loadMoreDisposable.dispose()
            self.updateDisposable.dispose()
        }
    }
    
    public struct Item: Equatable {
        public var id: Int64
        public var info: EngineMessageHistoryThread.Info
        public var index: MessageIndex
        public var topMessage: EngineMessage?
        
        init(
            id: Int64,
            info: EngineMessageHistoryThread.Info,
            index: MessageIndex,
            topMessage: EngineMessage?
        ) {
            self.id = id
            self.info = info
            self.index = index
            self.topMessage = topMessage
        }
    }
    
    public struct State: Equatable {
        public var items: [Item]
        
        init(items: [Item]) {
            self.items = items
        }
    }
    
    private let queue: Queue
    private let impl: QueueLocalObject<Impl>
    
    public var state: Signal<State, NoError> {
        return Signal { subscriber in
            let disposable = MetaDisposable()
            self.impl.with { impl in
                disposable.set(impl.state.start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    public init(account: Account, peerId: PeerId) {
        let queue = Queue()
        self.queue = queue
        self.impl = QueueLocalObject(queue: queue, generate: {
            return Impl(queue: queue, account: account, peerId: peerId)
        })
    }
}
