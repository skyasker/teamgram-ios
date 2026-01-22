import Foundation
import Postbox
import SwiftSignalKit
import TelegramApi
import MtProtoKit

public final class QuickReplyMessageShortcut: Codable, Equatable {
    public let id: Int32
    public let shortcut: String

    public init(id: Int32, shortcut: String) {
        self.id = id
        self.shortcut = shortcut
    }
    
    public static func ==(lhs: QuickReplyMessageShortcut, rhs: QuickReplyMessageShortcut) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.shortcut != rhs.shortcut {
            return false
        }
        return true
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: StringCodingKey.self)
        
        self.id = try container.decode(Int32.self, forKey: "id")
        self.shortcut = try container.decode(String.self, forKey: "shortcut")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: StringCodingKey.self)
        
        try container.encode(self.id, forKey: "id")
        try container.encode(self.shortcut, forKey: "shortcut")
    }
}

struct QuickReplyMessageShortcutsState: Codable, Equatable {
    var shortcuts: [QuickReplyMessageShortcut]
    
    init(shortcuts: [QuickReplyMessageShortcut]) {
        self.shortcuts = shortcuts
    }
}

public final class ShortcutMessageList: Equatable {
    public final class Item: Equatable {
        public let id: Int32?
        public let shortcut: String
        public let topMessage: EngineMessage
        public let totalCount: Int
        
        public init(id: Int32?, shortcut: String, topMessage: EngineMessage, totalCount: Int) {
            self.id = id
            self.shortcut = shortcut
            self.topMessage = topMessage
            self.totalCount = totalCount
        }
        
        public static func ==(lhs: Item, rhs: Item) -> Bool {
            if lhs === rhs {
                return true
            }
            if lhs.id != rhs.id {
                return false
            }
            if lhs.shortcut != rhs.shortcut {
                return false
            }
            if lhs.topMessage != rhs.topMessage {
                return false
            }
            if lhs.totalCount != rhs.totalCount {
                return false
            }
            return true
        }
    }
    
    public let items: [Item]
    public let isLoading: Bool
    
    public init(items: [Item], isLoading: Bool) {
        self.items = items
        self.isLoading = isLoading
    }
    
    public static func ==(lhs: ShortcutMessageList, rhs: ShortcutMessageList) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.items != rhs.items {
            return false
        }
        if lhs.isLoading != rhs.isLoading {
            return false
        }
        return true
    }
}

func _internal_quickReplyMessageShortcutsState(account: Account) -> Signal<QuickReplyMessageShortcutsState?, NoError> {
    let _ = account
    return .single(QuickReplyMessageShortcutsState(shortcuts: []))
}

func _internal_keepShortcutMessagesUpdated(account: Account) -> Signal<Never, NoError> {
    let _ = account
    return .complete()
}

func _internal_shortcutMessageList(account: Account, onlyRemote: Bool) -> Signal<ShortcutMessageList, NoError> {
    let _ = account
    let _ = onlyRemote
    return .single(ShortcutMessageList(items: [], isLoading: false))
}

func _internal_editMessageShortcut(account: Account, id: Int32, shortcut: String) -> Signal<Never, NoError> {
    let _ = account
    let _ = id
    let _ = shortcut
    return .complete()
}

func _internal_deleteMessageShortcuts(account: Account, ids: [Int32]) -> Signal<Never, NoError> {
    let _ = account
    let _ = ids
    return .complete()
}

func _internal_reorderMessageShortcuts(account: Account, ids: [Int32], localCompletion: @escaping () -> Void) -> Signal<Never, NoError> {
    let _ = account
    let _ = ids
    localCompletion()
    return .complete()
}

func _internal_sendMessageShortcut(account: Account, peerId: PeerId, id: Int32) -> Signal<Never, NoError> {
    let _ = account
    let _ = peerId
    let _ = id
    return .complete()
}

func _internal_applySentQuickReplyMessage(transaction: Transaction, shortcut: String, quickReplyId: Int32) {
    let _ = transaction
    let _ = shortcut
    let _ = quickReplyId
}

public final class TelegramBusinessRecipients: Codable, Equatable {
    public struct Categories: OptionSet {
        public var rawValue: Int32
        
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
        
        public static let existingChats = Categories(rawValue: 1 << 0)
        public static let newChats = Categories(rawValue: 1 << 1)
        public static let contacts = Categories(rawValue: 1 << 2)
        public static let nonContacts = Categories(rawValue: 1 << 3)
    }
    
    private enum CodingKeys: String, CodingKey {
        case categories
        case additionalPeers
        case excludePeers
        case exclude
    }
    
    public let categories: Categories
    public let additionalPeers: Set<PeerId>
    public let excludePeers: Set<PeerId>
    public let exclude: Bool
    
    public init(categories: Categories, additionalPeers: Set<PeerId>, excludePeers: Set<PeerId>, exclude: Bool) {
        self.categories = categories
        self.additionalPeers = additionalPeers
        self.excludePeers = excludePeers
        self.exclude = exclude
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.categories = Categories(rawValue: try container.decode(Int32.self, forKey: .categories))
        self.additionalPeers = Set(try container.decode([PeerId].self, forKey: .additionalPeers))
        if let excludePeers = try container.decodeIfPresent([PeerId].self, forKey: .excludePeers) {
            self.excludePeers = Set(excludePeers)
        } else {
            self.excludePeers = Set()
        }
        self.exclude = try container.decode(Bool.self, forKey: .exclude)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.categories.rawValue, forKey: .categories)
        try container.encode(Array(self.additionalPeers).sorted(), forKey: .additionalPeers)
        try container.encode(Array(self.excludePeers).sorted(), forKey: .excludePeers)
        try container.encode(self.exclude, forKey: .exclude)
    }
    
    public static func ==(lhs: TelegramBusinessRecipients, rhs: TelegramBusinessRecipients) -> Bool {
        if lhs === rhs {
            return true
        }
        
        if lhs.categories != rhs.categories {
            return false
        }
        if lhs.additionalPeers != rhs.additionalPeers {
            return false
        }
        if lhs.excludePeers != rhs.excludePeers {
            return false
        }
        if lhs.exclude != rhs.exclude {
            return false
        }
        
        return true
    }
}

public final class TelegramBusinessGreetingMessage: Codable, Equatable {
    private enum CodingKeys: String, CodingKey {
        case shortcutId
        case recipients
        case inactivityDays
    }
    
    public let shortcutId: Int32
    public let recipients: TelegramBusinessRecipients
    public let inactivityDays: Int
    
    public init(shortcutId: Int32, recipients: TelegramBusinessRecipients, inactivityDays: Int) {
        self.shortcutId = shortcutId
        self.recipients = recipients
        self.inactivityDays = inactivityDays
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.shortcutId = try container.decode(Int32.self, forKey: .shortcutId)
        self.recipients = try container.decode(TelegramBusinessRecipients.self, forKey: .recipients)
        self.inactivityDays = Int(try container.decode(Int32.self, forKey: .inactivityDays))
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.shortcutId, forKey: .shortcutId)
        try container.encode(self.recipients, forKey: .recipients)
        try container.encode(Int32(clamping: self.inactivityDays), forKey: .inactivityDays)
    }
    
    public static func ==(lhs: TelegramBusinessGreetingMessage, rhs: TelegramBusinessGreetingMessage) -> Bool {
        if lhs === rhs {
            return true
        }
        
        if lhs.shortcutId != rhs.shortcutId {
            return false
        }
        if lhs.recipients != rhs.recipients {
            return false
        }
        if lhs.inactivityDays != rhs.inactivityDays {
            return false
        }
        
        return true
    }
}

extension TelegramBusinessGreetingMessage {
    convenience init(apiGreetingMessage: Api.BusinessGreetingMessage) {
        switch apiGreetingMessage {
        case let .businessGreetingMessage(shortcutId, recipients, noActivityDays):
            self.init(
                shortcutId: shortcutId,
                recipients: TelegramBusinessRecipients(apiValue: recipients),
                inactivityDays: Int(noActivityDays)
            )
        }
    }
}

public final class TelegramBusinessAwayMessage: Codable, Equatable {
    public enum Schedule: Codable, Equatable {
        private enum CodingKeys: String, CodingKey {
            case discriminator
            case customBeginTimestamp
            case customEndTimestamp
        }
        
        case always
        case outsideWorkingHours
        case custom(beginTimestamp: Int32, endTimestamp: Int32)
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            switch try container.decode(Int32.self, forKey: .discriminator) {
            case 0:
                self = .always
            case 1:
                self = .outsideWorkingHours
            case 2:
                self = .custom(beginTimestamp: try container.decode(Int32.self, forKey: .customBeginTimestamp), endTimestamp: try container.decode(Int32.self, forKey: .customEndTimestamp))
            default:
                self = .always
            }
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            switch self {
            case .always:
                try container.encode(0 as Int32, forKey: .discriminator)
            case .outsideWorkingHours:
                try container.encode(1 as Int32, forKey: .discriminator)
            case let .custom(beginTimestamp, endTimestamp):
                try container.encode(2 as Int32, forKey: .discriminator)
                try container.encode(beginTimestamp, forKey: .customBeginTimestamp)
                try container.encode(endTimestamp, forKey: .customEndTimestamp)
            }
        }
    }
    
    private enum CodingKeys: String, CodingKey {
        case shortcutId
        case recipients
        case schedule
        case sendWhenOffline
    }
    
    public let shortcutId: Int32
    public let recipients: TelegramBusinessRecipients
    public let schedule: Schedule
    public let sendWhenOffline: Bool
    
    public init(shortcutId: Int32, recipients: TelegramBusinessRecipients, schedule: Schedule, sendWhenOffline: Bool) {
        self.shortcutId = shortcutId
        self.recipients = recipients
        self.schedule = schedule
        self.sendWhenOffline = sendWhenOffline
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.shortcutId = try container.decode(Int32.self, forKey: .shortcutId)
        self.recipients = try container.decode(TelegramBusinessRecipients.self, forKey: .recipients)
        self.schedule = try container.decode(Schedule.self, forKey: .schedule)
        self.sendWhenOffline = try container.decodeIfPresent(Bool.self, forKey: .sendWhenOffline) ?? false
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.shortcutId, forKey: .shortcutId)
        try container.encode(self.recipients, forKey: .recipients)
        try container.encode(self.schedule, forKey: .schedule)
        try container.encode(self.sendWhenOffline, forKey: .sendWhenOffline)
    }
    
    public static func ==(lhs: TelegramBusinessAwayMessage, rhs: TelegramBusinessAwayMessage) -> Bool {
        if lhs === rhs {
            return true
        }
        
        if lhs.shortcutId != rhs.shortcutId {
            return false
        }
        if lhs.recipients != rhs.recipients {
            return false
        }
        if lhs.schedule != rhs.schedule {
            return false
        }
        if lhs.sendWhenOffline != rhs.sendWhenOffline {
            return false
        }
        
        return true
    }
}

public final class TelegramBusinessIntro: Codable, Equatable {
    private enum CodingKeys: String, CodingKey {
        case title
        case text
        case stickerFile
    }
    
    public let title: String
    public let text: String
    public let stickerFile: TelegramMediaFile?
    
    public init(title: String, text: String, stickerFile: TelegramMediaFile?) {
        self.title = title
        self.text = text
        self.stickerFile = stickerFile
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.title = try container.decode(String.self, forKey: .title)
        self.text = try container.decode(String.self, forKey: .text)
        
        if let stickerFileData = try container.decodeIfPresent(Data.self, forKey: .stickerFile) {
            self.stickerFile = TelegramMediaFile(decoder: PostboxDecoder(buffer: MemoryBuffer(data: stickerFileData)))
        } else {
            self.stickerFile = nil
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.title, forKey: .title)
        try container.encode(self.text, forKey: .text)
        
        if let stickerFile = self.stickerFile {
            let innerEncoder = PostboxEncoder()
            stickerFile.encode(innerEncoder)
            try container.encode(innerEncoder.makeData(), forKey: .stickerFile)
        }
    }
    
    public static func ==(lhs: TelegramBusinessIntro, rhs: TelegramBusinessIntro) -> Bool {
        if lhs.title != rhs.title {
            return false
        }
        if lhs.text != rhs.text {
            return false
        }
        if lhs.stickerFile != rhs.stickerFile {
            return false
        }
        return true
    }
}

extension TelegramBusinessAwayMessage {
    convenience init(apiAwayMessage: Api.BusinessAwayMessage) {
        switch apiAwayMessage {
        case let .businessAwayMessage(flags, shortcutId, schedule, recipients):
            let mappedSchedule: Schedule
            switch schedule {
            case .businessAwayMessageScheduleAlways:
                mappedSchedule = .always
            case .businessAwayMessageScheduleOutsideWorkHours:
                mappedSchedule = .outsideWorkingHours
            case let .businessAwayMessageScheduleCustom(startDate, endDate):
                mappedSchedule = .custom(beginTimestamp: startDate, endTimestamp: endDate)
            }
            
            let sendWhenOffline = (flags & (1 << 0)) != 0
            
            self.init(
                shortcutId: shortcutId,
                recipients: TelegramBusinessRecipients(apiValue: recipients),
                schedule: mappedSchedule,
                sendWhenOffline: sendWhenOffline
            )
        }
    }
}

extension TelegramBusinessIntro {
    convenience init(apiBusinessIntro: Api.BusinessIntro) {
        switch apiBusinessIntro {
        case let .businessIntro(_, title, description, sticker):
            self.init(title: title, text: description, stickerFile: sticker.flatMap { telegramMediaFileFromApiDocument($0, altDocuments: []) })
        }
    }
    
    func apiInputIntro() -> Api.InputBusinessIntro {
        var flags: Int32 = 0
        var sticker: Api.InputDocument?
        if let stickerFile = self.stickerFile {
            if let fileResource = stickerFile.resource as? CloudDocumentMediaResource, let resource = stickerFile.resource as? TelegramCloudMediaResourceWithFileReference, let reference = resource.fileReference {
                flags |= 1 << 0
                sticker = .inputDocument(id: fileResource.fileId, accessHash: fileResource.accessHash, fileReference: Buffer(data: reference))
            }
        }
        return .inputBusinessIntro(
            flags: flags,
            title: self.title,
            description: self.text,
            sticker: sticker
        )
    }
}

extension TelegramBusinessRecipients {
    convenience init(apiValue: Api.BusinessRecipients) {
        switch apiValue {
        case let .businessRecipients(flags, users):
            var categories: Categories = []
            if (flags & (1 << 0)) != 0 {
                categories.insert(.existingChats)
            }
            if (flags & (1 << 1)) != 0 {
                categories.insert(.newChats)
            }
            if (flags & (1 << 2)) != 0 {
                categories.insert(.contacts)
            }
            if (flags & (1 << 3)) != 0 {
                categories.insert(.nonContacts)
            }
            
            self.init(
                categories: categories,
                additionalPeers: Set((users ?? []).map( { PeerId(namespace: Namespaces.Peer.CloudUser, id: ._internalFromInt64Value($0)) })),
                excludePeers: Set(),
                exclude: (flags & (1 << 5)) != 0
            )
        }
    }
    
    convenience init(apiValue: Api.BusinessBotRecipients) {
        switch apiValue {
        case let .businessBotRecipients(flags, users, excludeUsers):
            var categories: Categories = []
            if (flags & (1 << 0)) != 0 {
                categories.insert(.existingChats)
            }
            if (flags & (1 << 1)) != 0 {
                categories.insert(.newChats)
            }
            if (flags & (1 << 2)) != 0 {
                categories.insert(.contacts)
            }
            if (flags & (1 << 3)) != 0 {
                categories.insert(.nonContacts)
            }
            
            self.init(
                categories: categories,
                additionalPeers: Set((users ?? []).map( { PeerId(namespace: Namespaces.Peer.CloudUser, id: ._internalFromInt64Value($0)) })),
                excludePeers: Set((excludeUsers ?? []).map( { PeerId(namespace: Namespaces.Peer.CloudUser, id: ._internalFromInt64Value($0)) })),
                exclude: (flags & (1 << 5)) != 0
            )
        }
    }
    
    func apiInputValue(additionalPeers: [Peer]) -> Api.InputBusinessRecipients {
        var users: [Api.InputUser]?
        if !additionalPeers.isEmpty {
            users = additionalPeers.compactMap(apiInputUser)
        }
        
        var flags: Int32 = 0
        
        if self.categories.contains(.existingChats) {
            flags |= 1 << 0
        }
        if self.categories.contains(.newChats) {
            flags |= 1 << 1
        }
        if self.categories.contains(.contacts) {
            flags |= 1 << 2
        }
        if self.categories.contains(.nonContacts) {
            flags |= 1 << 3
        }
        if self.exclude {
            flags |= 1 << 5
        }
        if users != nil {
            flags |= 1 << 4
        }
        
        return .inputBusinessRecipients(flags: flags, users: users)
    }
    
    func apiInputBotValue(additionalPeers: [Peer], excludePeers: [Peer]) -> Api.InputBusinessBotRecipients {
        var users: [Api.InputUser]?
        if !additionalPeers.isEmpty {
            users = additionalPeers.compactMap(apiInputUser)
        }
        var excludeUsers: [Api.InputUser]?
        if !excludePeers.isEmpty {
            excludeUsers = excludePeers.compactMap(apiInputUser)
        }
        
        var flags: Int32 = 0
        
        if self.categories.contains(.existingChats) {
            flags |= 1 << 0
        }
        if self.categories.contains(.newChats) {
            flags |= 1 << 1
        }
        if self.categories.contains(.contacts) {
            flags |= 1 << 2
        }
        if self.categories.contains(.nonContacts) {
            flags |= 1 << 3
        }
        if self.exclude {
            flags |= 1 << 5
        }
        if users != nil {
            flags |= 1 << 4
        }
        if excludeUsers != nil {
            flags |= 1 << 6
        }
        
        return .inputBusinessBotRecipients(flags: flags, users: users, excludeUsers: excludeUsers)
    }
}

func _internal_updateBusinessGreetingMessage(account: Account, greetingMessage: TelegramBusinessGreetingMessage?) -> Signal<Never, NoError> {
    let remoteApply = account.postbox.transaction { transaction -> [Peer] in
        guard let greetingMessage else {
            return []
        }
        return greetingMessage.recipients.additionalPeers.compactMap(transaction.getPeer)
    }
    |> mapToSignal { additionalPeers in
        var mappedMessage: Api.InputBusinessGreetingMessage?
        if let greetingMessage {
            mappedMessage = .inputBusinessGreetingMessage(
                shortcutId: greetingMessage.shortcutId,
                recipients: greetingMessage.recipients.apiInputValue(additionalPeers: additionalPeers),
                noActivityDays: Int32(clamping: greetingMessage.inactivityDays)
            )
        }
        
        var flags: Int32 = 0
        if mappedMessage != nil {
            flags |= 1 << 0
        }
        
        return account.network.request(Api.functions.account.updateBusinessGreetingMessage(flags: flags, message: mappedMessage))
        |> `catch` { _ -> Signal<Api.Bool, NoError> in
            return .single(.boolFalse)
        }
        |> mapToSignal { _ -> Signal<Never, NoError> in
            return .complete()
        }
    }
    
    return account.postbox.transaction { transaction in
        transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, current in
            var current = (current as? CachedUserData) ?? CachedUserData()
            current = current.withUpdatedGreetingMessage(greetingMessage)
            return current
        })
    }
    |> ignoreValues
    |> then(remoteApply)
}

func _internal_updateBusinessAwayMessage(account: Account, awayMessage: TelegramBusinessAwayMessage?) -> Signal<Never, NoError> {
    let remoteApply = account.postbox.transaction { transaction -> [Peer] in
        guard let awayMessage else {
            return []
        }
        return awayMessage.recipients.additionalPeers.compactMap(transaction.getPeer)
    }
    |> mapToSignal { additionalPeers in
        var mappedMessage: Api.InputBusinessAwayMessage?
        if let awayMessage {
            let mappedSchedule: Api.BusinessAwayMessageSchedule
            switch awayMessage.schedule {
            case .always:
                mappedSchedule = .businessAwayMessageScheduleAlways
            case .outsideWorkingHours:
                mappedSchedule = .businessAwayMessageScheduleOutsideWorkHours
            case let .custom(beginTimestamp, endTimestamp):
                mappedSchedule = .businessAwayMessageScheduleCustom(startDate: beginTimestamp, endDate: endTimestamp)
            }
            
            var flags: Int32 = 0
            if awayMessage.sendWhenOffline {
                flags |= 1 << 0
            }
            
            mappedMessage = .inputBusinessAwayMessage(
                flags: flags,
                shortcutId: awayMessage.shortcutId,
                schedule: mappedSchedule,
                recipients: awayMessage.recipients.apiInputValue(additionalPeers: additionalPeers)
            )
        }
        
        var flags: Int32 = 0
        if mappedMessage != nil {
            flags |= 1 << 0
        }
        
        return account.network.request(Api.functions.account.updateBusinessAwayMessage(flags: flags, message: mappedMessage))
        |> `catch` { _ -> Signal<Api.Bool, NoError> in
            return .single(.boolFalse)
        }
        |> mapToSignal { _ -> Signal<Never, NoError> in
            return .complete()
        }
    }
    
    return account.postbox.transaction { transaction in
        transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, current in
            var current = (current as? CachedUserData) ?? CachedUserData()
            current = current.withUpdatedAwayMessage(awayMessage)
            return current
        })
    }
    |> ignoreValues
    |> then(remoteApply)
}

func _internal_updateBusinessIntro(account: Account, intro: TelegramBusinessIntro?) -> Signal<Never, NoError> {
    let remoteApply = account.postbox.transaction { transaction -> Void in
        return
    }
    |> mapToSignal { _ -> Signal<Never, NoError> in
        var flags: Int32 = 0
        var inputIntro: Api.InputBusinessIntro?
        
        if let intro {
            flags |= 1 << 0
            inputIntro = intro.apiInputIntro()
        }
        
        return account.network.request(Api.functions.account.updateBusinessIntro(flags: flags, intro: inputIntro))
        |> `catch` { _ -> Signal<Api.Bool, NoError> in
            return .single(.boolFalse)
        }
        |> mapToSignal { _ -> Signal<Never, NoError> in
            return .complete()
        }
    }
    
    return account.postbox.transaction { transaction in
        transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, current in
            var current = (current as? CachedUserData) ?? CachedUserData()
            current = current.withUpdatedBusinessIntro(intro)
            return current
        })
    }
    |> ignoreValues
    |> then(remoteApply)
}

public final class TelegramAccountConnectedBot: Codable, Equatable {
    public let id: PeerId
    public let recipients: TelegramBusinessRecipients
    public let canReply: Bool
    
    public init(id: PeerId, recipients: TelegramBusinessRecipients, canReply: Bool) {
        self.id = id
        self.recipients = recipients
        self.canReply = canReply
    }
    
    public static func ==(lhs: TelegramAccountConnectedBot, rhs: TelegramAccountConnectedBot) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.id != rhs.id {
            return false
        }
        if lhs.recipients != rhs.recipients {
            return false
        }
        if lhs.canReply != rhs.canReply {
            return false
        }
        return true
    }
}

public func _internal_setAccountConnectedBot(account: Account, bot: TelegramAccountConnectedBot?) -> Signal<Never, NoError> {
    let remoteApply = account.postbox.transaction { transaction -> (Peer?, [Peer], [Peer]) in
        guard let bot else {
            return (nil, [], [])
        }
        return (
            transaction.getPeer(bot.id),
            bot.recipients.additionalPeers.compactMap(transaction.getPeer),
            bot.recipients.excludePeers.compactMap(transaction.getPeer)
        )
    }
    |> mapToSignal { botUser, additionalPeers, excludePeers in
        var flags: Int32 = 0
        var mappedBot: Api.InputUser = .inputUserEmpty
        var mappedRecipients: Api.InputBusinessBotRecipients = .inputBusinessBotRecipients(flags: 0, users: nil, excludeUsers: nil)
        
        if let bot, let inputBotUser = botUser.flatMap(apiInputUser) {
            mappedBot = inputBotUser
            if bot.canReply {
                flags |= 1 << 0
            }
            mappedRecipients = bot.recipients.apiInputBotValue(additionalPeers: additionalPeers, excludePeers: excludePeers)
        } else {
            flags |= 1 << 1
        }
        
        return account.network.request(Api.functions.account.updateConnectedBot(flags: flags, bot: mappedBot, recipients: mappedRecipients))
        |> map(Optional.init)
        |> `catch` { _ -> Signal<Api.Updates?, NoError> in
            return .single(nil)
        }
        |> mapToSignal { result -> Signal<Never, NoError> in
            if let result {
                account.stateManager.addUpdates(result)
            }
            return .complete()
        }
    }
    
    return account.postbox.transaction { transaction in
        transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, current in
            var current = (current as? CachedUserData) ?? CachedUserData()
            current = current.withUpdatedConnectedBot(bot)
            return current
        })
    }
    |> ignoreValues
    |> then(remoteApply)
}

func _internal_updatePersonalChannel(account: Account, personalChannel: TelegramPersonalChannel?) -> Signal<Never, NoError> {
    let remoteApply = account.postbox.transaction { transaction -> Peer? in
        guard let personalChannel else {
            return nil
        }
        return (
            transaction.getPeer(personalChannel.peerId)
        )
    }
    |> mapToSignal { peer in
        let inputPeer = peer.flatMap(apiInputChannel)
        
        return account.network.request(Api.functions.account.updatePersonalChannel(channel: inputPeer ?? .inputChannelEmpty))
        |> `catch` { _ -> Signal<Api.Bool, NoError> in
            return .single(.boolFalse)
        }
        |> mapToSignal { _ -> Signal<Never, NoError> in
            return .complete()
        }
    }
    
    return account.postbox.transaction { transaction in
        transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, current in
            var current = (current as? CachedUserData) ?? CachedUserData()
            current = current.withUpdatedPersonalChannel(personalChannel)
            return current
        })
    }
    |> ignoreValues
    |> then(remoteApply)
}
