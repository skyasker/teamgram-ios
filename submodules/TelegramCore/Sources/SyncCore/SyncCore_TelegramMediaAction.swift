import Postbox
import Foundation

public enum PhoneCallDiscardReason: Int32 {
    case missed = 0
    case disconnect = 1
    case hangup = 2
    case busy = 3
}

public enum SentSecureValueType: Int32 {
    case personalDetails = 0
    case passport = 1
    case driversLicense = 2
    case idCard = 3
    case address = 4
    case bankStatement = 5
    case utilityBill = 6
    case rentalAgreement = 7
    case phone = 8
    case email = 9
    case internalPassport = 10
    case passportRegistration = 11
    case temporaryRegistration = 12
}

public enum BotSendMessageAccessGrantedType: Int32 {
    case attachMenu = 0
    case request = 1
}

public enum TelegramMediaActionType: PostboxCoding, Equatable {
    public enum ForumTopicEditComponent: PostboxCoding, Equatable {
        case title(String)
        case iconFileId(Int64?)
        case isClosed(Bool)
        case isHidden(Bool)
        
        public init(decoder: PostboxDecoder) {
            switch decoder.decodeInt32ForKey("_t", orElse: 0) {
            case 0:
                self = .title(decoder.decodeStringForKey("title", orElse: ""))
            case 1:
                self = .iconFileId(decoder.decodeOptionalInt64ForKey("fileId"))
            case 2:
                self = .isClosed(decoder.decodeBoolForKey("isClosed", orElse: false))
            case 3:
                self = .isHidden(decoder.decodeBoolForKey("isHidden", orElse: false))
            default:
                assertionFailure()
                self = .title("")
            }
        }
        
        public func encode(_ encoder: PostboxEncoder) {
            switch self {
            case let .title(title):
                encoder.encodeInt32(0, forKey: "_t")
                encoder.encodeString(title, forKey: "title")
            case let .iconFileId(fileId):
                encoder.encodeInt32(1, forKey: "_t")
                if let fileId = fileId {
                    encoder.encodeInt64(fileId, forKey: "fileId")
                } else {
                    encoder.encodeNil(forKey: "fileId")
                }
            case let .isClosed(isClosed):
                encoder.encodeInt32(2, forKey: "_t")
                encoder.encodeBool(isClosed, forKey: "isClosed")
            case let .isHidden(isHidden):
                encoder.encodeInt32(3, forKey: "_t")
                encoder.encodeBool(isHidden, forKey: "isHidden")
            }
        }
    }
    
    public struct CustomTextAttributes: Equatable {
        public var attributes: [(NSRange, NSAttributedString.Key, Any)]
        
        public init(attributes: [(NSRange, NSAttributedString.Key, Any)]) {
            self.attributes = attributes
        }
        
        public static func ==(lhs: CustomTextAttributes, rhs: CustomTextAttributes) -> Bool {
            return true
        }
    }
    
    case unknown
    case groupCreated(title: String)
    case addedMembers(peerIds: [PeerId])
    case removedMembers(peerIds: [PeerId])
    case photoUpdated(image: TelegramMediaImage?)
    case titleUpdated(title: String)
    case pinnedMessageUpdated
    case joinedByLink(inviter: PeerId)
    case channelMigratedFromGroup(title: String, groupId: PeerId)
    case groupMigratedToChannel(channelId: PeerId)
    case historyCleared
    case historyScreenshot
    case messageAutoremoveTimeoutUpdated(period: Int32, autoSettingSource: PeerId?)
    case gameScore(gameId: Int64, score: Int32)
    case phoneCall(callId: Int64, discardReason: PhoneCallDiscardReason?, duration: Int32?, isVideo: Bool)
    case customText(text: String, entities: [MessageTextEntity], additionalAttributes: CustomTextAttributes?)
    case botDomainAccessGranted(domain: String)
    case botAppAccessGranted(appName: String?, type: BotSendMessageAccessGrantedType?)
    case botSentSecureValues(types: [SentSecureValueType])
    case peerJoined
    case phoneNumberRequest
    case geoProximityReached(from: PeerId, to: PeerId, distance: Int32)
    case setChatTheme(emoji: String)
    case joinedByRequest
    case webViewData(String)
    case giftPremium(currency: String, amount: Int64, months: Int32, cryptoCurrency: String?, cryptoAmount: Int64?, text: String?, entities: [MessageTextEntity]?)
    case topicCreated(title: String, iconColor: Int32, iconFileId: Int64?)
    case topicEdited(components: [ForumTopicEditComponent])
    case suggestedProfilePhoto(image: TelegramMediaImage?)
    case attachMenuBotAllowed
    case requestedPeer(buttonId: Int32, peerIds: [PeerId])
    case setChatWallpaper(wallpaper: TelegramWallpaper, forBoth: Bool)
    case setSameChatWallpaper(wallpaper: TelegramWallpaper)
    case giftCode(slug: String, fromGiveaway: Bool, isUnclaimed: Bool, boostPeerId: PeerId?, months: Int32, currency: String?, amount: Int64?, cryptoCurrency: String?, cryptoAmount: Int64?, text: String?, entities: [MessageTextEntity]?)
    case giveawayLaunched(stars: Int64?)
    case joinedChannel
    case giveawayResults(winners: Int32, unclaimed: Int32, stars: Bool)
    case boostsApplied(boosts: Int32)

    public init(decoder: PostboxDecoder) {
        let rawValue: Int32 = decoder.decodeInt32ForKey("_rawValue", orElse: 0)
        switch rawValue {
        case 1:
            self = .groupCreated(title: decoder.decodeStringForKey("title", orElse: ""))
        case 2:
            self = .addedMembers(peerIds: PeerId.decodeArrayFromBuffer(decoder.decodeBytesForKeyNoCopy("peerIds")!))
        case 3:
            self = .removedMembers(peerIds: PeerId.decodeArrayFromBuffer(decoder.decodeBytesForKeyNoCopy("peerIds")!))
        case 4:
            self = .photoUpdated(image: decoder.decodeObjectForKey("image") as? TelegramMediaImage)
        case 5:
            self = .titleUpdated(title: decoder.decodeStringForKey("title", orElse: ""))
        case 6:
            self = .pinnedMessageUpdated
        case 7:
            self = .joinedByLink(inviter: PeerId(decoder.decodeInt64ForKey("inviter", orElse: 0)))
        case 8:
            self = .channelMigratedFromGroup(title: decoder.decodeStringForKey("title", orElse: ""), groupId: PeerId(decoder.decodeInt64ForKey("groupId", orElse: 0)))
        case 9:
            self = .groupMigratedToChannel(channelId: PeerId(decoder.decodeInt64ForKey("channelId", orElse: 0)))
        case 10:
            self = .historyCleared
        case 11:
            self = .historyScreenshot
        case 12:
            self = .messageAutoremoveTimeoutUpdated(period: decoder.decodeInt32ForKey("t", orElse: 0), autoSettingSource: decoder.decodeOptionalInt64ForKey("src").flatMap(PeerId.init))
        case 13:
            self = .gameScore(gameId: decoder.decodeInt64ForKey("i", orElse: 0), score: decoder.decodeInt32ForKey("s", orElse: 0))
        case 14:
            var discardReason: PhoneCallDiscardReason?
            if let value = decoder.decodeOptionalInt32ForKey("dr") {
                discardReason = PhoneCallDiscardReason(rawValue: value)
            }
            self = .phoneCall(callId: decoder.decodeInt64ForKey("i", orElse: 0), discardReason: discardReason, duration: decoder.decodeOptionalInt32ForKey("d"), isVideo: decoder.decodeInt32ForKey("vc", orElse: 0) != 0)
        case 15:
            self = .unknown
        case 16:
            self = .customText(text: decoder.decodeStringForKey("text", orElse: ""), entities: decoder.decodeObjectArrayWithDecoderForKey("ent"), additionalAttributes: nil)
        case 17:
            self = .botDomainAccessGranted(domain: decoder.decodeStringForKey("do", orElse: ""))
        case 18:
            self = .botSentSecureValues(types: decoder.decodeInt32ArrayForKey("ty").map { value -> SentSecureValueType in
                return SentSecureValueType(rawValue: value) ?? .personalDetails
            })
        case 19:
            self = .peerJoined
        case 20:
            self = .phoneNumberRequest
        case 21:
            self = .geoProximityReached(from: PeerId(decoder.decodeInt64ForKey("fromId", orElse: 0)), to: PeerId(decoder.decodeInt64ForKey("toId", orElse: 0)), distance: (decoder.decodeInt32ForKey("dst", orElse: 0)))
        case 24:
            self = .setChatTheme(emoji: decoder.decodeStringForKey("emoji", orElse: ""))
        case 25:
            self = .joinedByRequest
        case 26:
            self = .webViewData(decoder.decodeStringForKey("t", orElse: ""))
        case 27:
            self = .unknown
        case 28:
            self = .topicCreated(title: decoder.decodeStringForKey("title", orElse: ""), iconColor: decoder.decodeInt32ForKey("iconColor", orElse: 0), iconFileId: decoder.decodeOptionalInt64ForKey("iconFileId"))
        case 29:
            self = .topicEdited(components: decoder.decodeObjectArrayWithDecoderForKey("components"))
        case 30:
            self = .suggestedProfilePhoto(image: decoder.decodeObjectForKey("image") as? TelegramMediaImage)
        case 31:
            self = .attachMenuBotAllowed
        case 32:
            var peerIds = decoder.decodeInt64ArrayForKey("pis").map { PeerId($0) }
            if peerIds.isEmpty {
                peerIds = [PeerId(decoder.decodeInt64ForKey("pi", orElse: 0))]
            }
            self = .requestedPeer(buttonId: decoder.decodeInt32ForKey("b", orElse: 0), peerIds: peerIds)
        case 33:
            if let wallpaper = decoder.decode(TelegramWallpaperNativeCodable.self, forKey: "wallpaper")?.value {
                self = .setChatWallpaper(wallpaper: wallpaper, forBoth: decoder.decodeBoolForKey("both", orElse: false))
            } else {
                self = .unknown
            }
        case 34:
            if let wallpaper = decoder.decode(TelegramWallpaperNativeCodable.self, forKey: "wallpaper")?.value {
                self = .setSameChatWallpaper(wallpaper: wallpaper)
            } else {
                self = .unknown
            }
        case 35:
            self = .botAppAccessGranted(appName: decoder.decodeOptionalStringForKey("app"), type: decoder.decodeOptionalInt32ForKey("atp").flatMap { BotSendMessageAccessGrantedType(rawValue: $0) })
        case 36:
            self = .unknown
        case 37:
            self = .unknown
        case 38:
            self = .joinedChannel
        case 39:
            self = .unknown
        case 40:
            self = .boostsApplied(boosts: decoder.decodeInt32ForKey("boosts", orElse: 0))
        case 41:
            self = .unknown
        case 42:
            self = .unknown
        case 43:
            self = .unknown
        default:
            self = .unknown
        }
    }
    
    public func encode(_ encoder: PostboxEncoder) {
        switch self {
        case .unknown:
            break
        case let .groupCreated(title):
            encoder.encodeInt32(1, forKey: "_rawValue")
            encoder.encodeString(title, forKey: "title")
        case let .addedMembers(peerIds):
            encoder.encodeInt32(2, forKey: "_rawValue")
            let buffer = WriteBuffer()
            PeerId.encodeArrayToBuffer(peerIds, buffer: buffer)
            encoder.encodeBytes(buffer, forKey: "peerIds")
        case let .removedMembers(peerIds):
            encoder.encodeInt32(3, forKey: "_rawValue")
            let buffer = WriteBuffer()
            PeerId.encodeArrayToBuffer(peerIds, buffer: buffer)
            encoder.encodeBytes(buffer, forKey: "peerIds")
        case let .photoUpdated(image):
            encoder.encodeInt32(4, forKey: "_rawValue")
            if let image = image {
                encoder.encodeObject(image, forKey: "image")
            }
        case let .titleUpdated(title):
            encoder.encodeInt32(5, forKey: "_rawValue")
            encoder.encodeString(title, forKey: "title")
        case .pinnedMessageUpdated:
            encoder.encodeInt32(6, forKey: "_rawValue")
        case let .joinedByLink(inviter):
            encoder.encodeInt32(7, forKey: "_rawValue")
            encoder.encodeInt64(inviter.toInt64(), forKey: "inviter")
        case let .channelMigratedFromGroup(title, groupId):
            encoder.encodeInt32(8, forKey: "_rawValue")
            encoder.encodeString(title, forKey: "title")
            encoder.encodeInt64(groupId.toInt64(), forKey: "groupId")
        case let .groupMigratedToChannel(channelId):
            encoder.encodeInt32(9, forKey: "_rawValue")
            encoder.encodeInt64(channelId.toInt64(), forKey: "channelId")
        case .historyCleared:
            encoder.encodeInt32(10, forKey: "_rawValue")
        case .historyScreenshot:
            encoder.encodeInt32(11, forKey: "_rawValue")
        case let .messageAutoremoveTimeoutUpdated(timeout, autoSettingSource):
            encoder.encodeInt32(12, forKey: "_rawValue")
            encoder.encodeInt32(timeout, forKey: "t")
            if let autoSettingSource = autoSettingSource {
                encoder.encodeInt64(autoSettingSource.toInt64(), forKey: "src")
            } else {
                encoder.encodeNil(forKey: "src")
            }
        case let .gameScore(gameId, score):
            encoder.encodeInt32(13, forKey: "_rawValue")
            encoder.encodeInt64(gameId, forKey: "i")
            encoder.encodeInt32(score, forKey: "s")
        case let .phoneCall(callId, discardReason, duration, isVideo):
            encoder.encodeInt32(14, forKey: "_rawValue")
            encoder.encodeInt64(callId, forKey: "i")
            if let discardReason = discardReason {
                encoder.encodeInt32(discardReason.rawValue, forKey: "dr")
            } else {
                encoder.encodeNil(forKey: "dr")
            }
            if let duration = duration {
                encoder.encodeInt32(duration, forKey: "d")
            } else {
                encoder.encodeNil(forKey: "d")
            }
            encoder.encodeInt32(isVideo ? 1 : 0, forKey: "vc")
        case let .customText(text, entities, _):
            encoder.encodeInt32(16, forKey: "_rawValue")
            encoder.encodeString(text, forKey: "text")
            encoder.encodeObjectArray(entities, forKey: "ent")
        case let .botDomainAccessGranted(domain):
            encoder.encodeInt32(17, forKey: "_rawValue")
            encoder.encodeString(domain, forKey: "do")
        case let .botSentSecureValues(types):
            encoder.encodeInt32(18, forKey: "_rawValue")
            encoder.encodeInt32Array(types.map { $0.rawValue }, forKey: "ty")
        case .peerJoined:
            encoder.encodeInt32(19, forKey: "_rawValue")
        case .phoneNumberRequest:
            encoder.encodeInt32(20, forKey: "_rawValue")
        case let .geoProximityReached(from, to, distance):
            encoder.encodeInt32(21, forKey: "_rawValue")
            encoder.encodeInt64(from.toInt64(), forKey: "fromId")
            encoder.encodeInt64(to.toInt64(), forKey: "toId")
            encoder.encodeInt32(distance, forKey: "dst")
        case let .setChatTheme(emoji):
            encoder.encodeInt32(24, forKey: "_rawValue")
            encoder.encodeString(emoji, forKey: "emoji")
        case .joinedByRequest:
            encoder.encodeInt32(25, forKey: "_rawValue")
        case let .webViewData(text):
            encoder.encodeInt32(26, forKey: "_rawValue")
            encoder.encodeString(text, forKey: "t")
        case .giftPremium:
            break
        case let .topicCreated(title, iconColor, iconFileId):
            encoder.encodeInt32(28, forKey: "_rawValue")
            encoder.encodeString(title, forKey: "title")
            encoder.encodeInt32(iconColor, forKey: "iconColor")
            if let iconFileId = iconFileId {
                encoder.encodeInt64(iconFileId, forKey: "iconFileId")
            } else {
                encoder.encodeNil(forKey: "iconFileId")
            }
        case let .topicEdited(components):
            encoder.encodeInt32(29, forKey: "_rawValue")
            encoder.encodeObjectArray(components, forKey: "components")
        case let .suggestedProfilePhoto(image):
            encoder.encodeInt32(30, forKey: "_rawValue")
            if let image = image {
                encoder.encodeObject(image, forKey: "image")
            }
        case .attachMenuBotAllowed:
            encoder.encodeInt32(31, forKey: "_rawValue")
        case let .requestedPeer(buttonId, peerIds):
            encoder.encodeInt32(32, forKey: "_rawValue")
            encoder.encodeInt32(buttonId, forKey: "b")
            encoder.encodeInt64Array(peerIds.map { $0.toInt64() }, forKey: "pis")
        case let .setChatWallpaper(wallpaper, forBoth):
            encoder.encodeInt32(33, forKey: "_rawValue")
            encoder.encode(TelegramWallpaperNativeCodable(wallpaper), forKey: "wallpaper")
            encoder.encodeBool(forBoth, forKey: "both")
        case let .setSameChatWallpaper(wallpaper):
            encoder.encodeInt32(34, forKey: "_rawValue")
            encoder.encode(TelegramWallpaperNativeCodable(wallpaper), forKey: "wallpaper")
        case let .botAppAccessGranted(appName, type):
            encoder.encodeInt32(35, forKey: "_rawValue")
            if let appName = appName {
                encoder.encodeString(appName, forKey: "app")
            } else {
                encoder.encodeNil(forKey: "app")
            }
            if let type = type {
                encoder.encodeInt32(type.rawValue, forKey: "atp")
            } else {
                encoder.encodeNil(forKey: "atp")
            }
        case .giftCode,
             .giveawayLaunched,
             .giveawayResults:
            break
        case .joinedChannel:
            encoder.encodeInt32(38, forKey: "_rawValue")
        case let .boostsApplied(boosts):
            encoder.encodeInt32(40, forKey: "_rawValue")
            encoder.encodeInt32(boosts, forKey: "boosts")
        }
    }
    
    public var peerIds: [PeerId] {
        switch self {
        case let .addedMembers(peerIds):
            return peerIds
        case let .removedMembers(peerIds):
            return peerIds
        case let .joinedByLink(inviter):
            return [inviter]
        case let .channelMigratedFromGroup(_, groupId):
            return [groupId]
        case let .groupMigratedToChannel(channelId):
            return [channelId]
        case let .geoProximityReached(from, to, _):
            return [from, to]
        case let .requestedPeer(_, peerIds):
            return peerIds
        default:
            return []
        }
    }
}

public final class TelegramMediaAction: Media, Equatable {
    public let id: MediaId? = nil
    public var peerIds: [PeerId] {
        return self.action.peerIds
    }
    
    public let action: TelegramMediaActionType

    public func preventsAutomaticMessageSendingFailure() -> Bool {
        if case .historyScreenshot = self.action {
            return true
        }
        return false
    }
    
    public init(action: TelegramMediaActionType) {
        self.action = action
    }
    
    public init(decoder: PostboxDecoder) {
        self.action = TelegramMediaActionType(decoder: decoder)
    }
    
    public func encode(_ encoder: PostboxEncoder) {
        self.action.encode(encoder)
    }
    
    public static func ==(lhs: TelegramMediaAction, rhs: TelegramMediaAction) -> Bool {
        return lhs.isEqual(to: rhs)
    }
    
    public func isEqual(to other: Media) -> Bool {
        if let other = other as? TelegramMediaAction {
            return self.action == other.action
        }
        return false
    }
    
    public func isSemanticallyEqual(to other: Media) -> Bool {
        return self.isEqual(to: other)
    }
}

public extension TelegramMediaActionType {
    var disablesImplicitReactions: Bool {
        switch self {
        case .unknown, .groupCreated, .channelMigratedFromGroup, .groupMigratedToChannel, .historyCleared, .customText, .botDomainAccessGranted, .botAppAccessGranted, .botSentSecureValues, .phoneNumberRequest, .webViewData, .attachMenuBotAllowed, .requestedPeer:
            return true
        default:
            return false
        }
    }
}
