import Foundation
import SwiftSignalKit
import Postbox
import TelegramCore

public enum Stories {
    public struct PendingTarget {
        public init() {
        }
    }
    
    public struct PendingForwardInfo {
        public init() {
        }
    }
}

public struct EngineStoryItem: Equatable {
    public struct Views: Equatable {
        public let seenCount: Int
        public let reactedCount: Int
        
        public init(seenCount: Int = 0, reactedCount: Int = 0) {
            self.seenCount = seenCount
            self.reactedCount = reactedCount
        }
    }
    
    public let id: Int32
    public let media: EngineMedia
    public let text: String
    public let entities: [MessageTextEntity]
    public let privacy: EngineStoryPrivacy?
    public let mediaAreas: [MediaArea]
    public let views: Views?
    public let myReaction: MessageReaction.Reaction?
    
    public init(
        id: Int32 = 0,
        media: EngineMedia = .unsupported(TelegramMediaUnsupported()),
        text: String = "",
        entities: [MessageTextEntity] = [],
        privacy: EngineStoryPrivacy? = nil,
        mediaAreas: [MediaArea] = [],
        views: Views? = nil,
        myReaction: MessageReaction.Reaction? = nil
    ) {
        self.id = id
        self.media = media
        self.text = text
        self.entities = entities
        self.privacy = privacy
        self.mediaAreas = mediaAreas
        self.views = views
        self.myReaction = myReaction
    }
}

public struct StarGift: Equatable {
    public struct UniqueGift: Equatable, Codable {
        public enum Owner: Equatable, Codable {
            case peerId(PeerId)
            case none
        }
        
        public enum Attribute: Equatable, Codable {
            case model(name: String, file: TelegramMediaFile, rarity: Int32)
            case pattern(name: String, file: TelegramMediaFile, rarity: Int32)
            case backdrop(name: String, innerColor: Int32, outerColor: Int32, patternColor: Int32, textColor: Int32, rarity: Int32)
        }
        
        public struct Availability: Equatable, Codable {
            public let issued: Int32
            public let total: Int32
            
            public init(issued: Int32, total: Int32) {
                self.issued = issued
                self.total = total
            }
        }
        
        public let id: Int64
        public let title: String
        public let number: Int32
        public let slug: String
        public let owner: Owner
        public let attributes: [Attribute]
        public let availability: Availability
        public let giftAddress: String?
        
        public init(
            id: Int64 = 0,
            title: String = "",
            number: Int32 = 0,
            slug: String = "",
            owner: Owner = .none,
            attributes: [Attribute] = [],
            availability: Availability = Availability(issued: 0, total: 0),
            giftAddress: String? = nil
        ) {
            self.id = id
            self.title = title
            self.number = number
            self.slug = slug
            self.owner = owner
            self.attributes = attributes
            self.availability = availability
            self.giftAddress = giftAddress
        }
    }
    
    public init() {
    }
}

public struct StarGiftReference: Equatable {
    public init() {
    }
}

public struct EngineGroupCallDescription: Equatable {
    public init() {
    }
}

public final class InlineBotMessageAttribute: MessageAttribute {
    public let peerId: PeerId?
    public let title: String?
    
    public init(peerId: PeerId?, title: String?) {
        self.peerId = peerId
        self.title = title
    }
    
    public init(decoder: PostboxDecoder) {
        if let peerId = decoder.decodeOptionalInt64ForKey("p") {
            self.peerId = PeerId(peerId)
        } else {
            self.peerId = nil
        }
        self.title = decoder.decodeOptionalStringForKey("t")
    }
    
    public func encode(_ encoder: PostboxEncoder) {
        if let peerId = self.peerId {
            encoder.encodeInt64(peerId.toInt64(), forKey: "p")
        }
        if let title = self.title {
            encoder.encodeString(title, forKey: "t")
        }
    }
    
    public var associatedPeerIds: [PeerId] {
        if let peerId = self.peerId {
            return [peerId]
        }
        return []
    }
}

public struct EngineConnectedStarRefBotsContext {
    public struct Item: Equatable {
        public init() {
        }
    }
    
    public init() {
    }
}

public protocol PresentationCallManager: AnyObject {
}

public final class SearchStoryListContext {
    public init() {
    }
}

public struct MessageActionUrlSubject: Equatable {
    public init() {
    }
}

public struct BotCommand: Hashable {
    public var text: String
    public var description: String

    public init(text: String = "", description: String = "") {
        self.text = text
        self.description = description
    }
}

public struct PeerCommand: Hashable {
    public var peer: EnginePeer?
    public var command: BotCommand

    public init(peer: EnginePeer? = nil, command: BotCommand = BotCommand()) {
        self.peer = peer
        self.command = command
    }

    public static func == (lhs: PeerCommand, rhs: PeerCommand) -> Bool {
        return lhs.peer?.id == rhs.peer?.id && lhs.command == rhs.command
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(peer?.id.toInt64() ?? 0)
        hasher.combine(command)
    }
}

public final class ProfileGiftsContext {
    public struct State: Equatable {
        public struct StarGift: Equatable {
            public init() {
            }
        }
        
        public init() {
        }
    }
    
    public init(account: Account, peerId: PeerId) {
        let _ = account
        let _ = peerId
    }
    
    public var state: Signal<State, NoError> {
        return .single(State())
    }
    
    public var currentState: State? {
        return nil
    }
    
    public func updateFilter(_ filter: Any) {
        let _ = filter
    }
    
    public func updateSorting(_ sorting: Any) {
        let _ = sorting
    }
    
    public func reload() {
    }
}

public struct BotVerifierSettings: Equatable {
    public let companyName: String
    public let customDescription: String?
    public let canModifyDescription: Bool
    
    public init(companyName: String = "", customDescription: String? = nil, canModifyDescription: Bool = false) {
        self.companyName = companyName
        self.customDescription = customDescription
        self.canModifyDescription = canModifyDescription
    }
}

public struct EngineStoryPrivacy: Codable, Equatable {
    public enum Base: Int32, Codable, Hashable {
        case everyone
        case contacts
        case closeFriends
        case nobody
    }
    
    public let base: Base
    public let additionallyIncludePeers: [EnginePeer.Id]
    
    public init(base: Base = .everyone, additionallyIncludePeers: [EnginePeer.Id] = []) {
        self.base = base
        self.additionallyIncludePeers = additionallyIncludePeers
    }
}

public enum StoriesUploadAvailability: Equatable {
    case available
    case expiringLimit
    case weeklyLimit
    case monthlyLimit
}

public enum StoriesUploadTarget {
    case myStories
}

public extension TelegramEngine.Messages {
    func checkStoriesUploadAvailability(target: StoriesUploadTarget) -> Signal<StoriesUploadAvailability, NoError> {
        let _ = target
        return .single(.available)
    }
}

public extension UpdateMessageReaction {
    static var stars: UpdateMessageReaction {
        return .builtin("\\u{2B50}")
    }
}

public struct GroupCallStreamCredentials: Codable, Equatable {
    public let url: String
    public let streamKey: String
    
    public init(url: String = "", streamKey: String = "") {
        self.url = url
        self.streamKey = streamKey
    }
}

public struct CallId: Codable, Hashable {
    public let id: Int64
    
    public init(id: Int64 = 0) {
        self.id = id
    }
}

public enum BotMenuButton: Equatable {
    case commands
}

public enum MessageActionCallbackResult: Equatable {
    case none
    case alert(String)
    case toast(String)
    case url(String)
}

public enum MessageActionCallbackError: Error, Equatable {
    case requestPassword
    case twoStepAuthTooFresh
    case authSessionTooFresh
    case twoStepAuthMissing
    case invalidPassword
    case limitExceeded
    case userBlocked
    case restricted
    case generic
}
