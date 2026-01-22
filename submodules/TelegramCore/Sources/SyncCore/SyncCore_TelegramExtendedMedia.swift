import Foundation
import Postbox

public enum TelegramExtendedMedia: PostboxCoding, Equatable {
    public static func ==(lhs: TelegramExtendedMedia, rhs: TelegramExtendedMedia) -> Bool {
        switch lhs {
        case let .preview(lhsDimensions, lhsImmediateThumbnailData, lhsVideoDuration):
            if case let .preview(rhsDimensions, rhsImmediateThumbnailData, rhsVideoDuration) = rhs {
                return lhsDimensions == rhsDimensions
                    && lhsImmediateThumbnailData == rhsImmediateThumbnailData
                    && lhsVideoDuration == rhsVideoDuration
            }
            return false
        case let .full(lhsMedia):
            if case let .full(rhsMedia) = rhs {
                return lhsMedia.isEqual(to: rhsMedia)
            }
            return false
        }
    }

    case preview(dimensions: PixelDimensions?, immediateThumbnailData: Data?, videoDuration: Int32?)
    case full(media: Media)

    public init(decoder: PostboxDecoder) {
        let type = decoder.decodeInt32ForKey("t", orElse: 0)
        switch type {
        case 0:
            let width = decoder.decodeOptionalInt32ForKey("width")
            let height = decoder.decodeOptionalInt32ForKey("height")
            let dimensions = width.flatMap { width in
                height.flatMap { height in
                    PixelDimensions(width: width, height: height)
                }
            }
            let immediateThumbnailData = decoder.decodeDataForKey("thumb")
            let videoDuration = decoder.decodeOptionalInt32ForKey("duration")
            self = .preview(dimensions: dimensions, immediateThumbnailData: immediateThumbnailData, videoDuration: videoDuration)
        case 1:
            let media = decoder.decodeObjectForKey("media") as! Media
            self = .full(media: media)
        default:
            self = .preview(dimensions: nil, immediateThumbnailData: nil, videoDuration: nil)
        }
    }

    public func encode(_ encoder: PostboxEncoder) {
        switch self {
        case let .preview(dimensions, immediateThumbnailData, videoDuration):
            encoder.encodeInt32(0, forKey: "t")
            if let dimensions {
                encoder.encodeInt32(dimensions.width, forKey: "width")
                encoder.encodeInt32(dimensions.height, forKey: "height")
            } else {
                encoder.encodeNil(forKey: "width")
                encoder.encodeNil(forKey: "height")
            }
            if let immediateThumbnailData {
                encoder.encodeData(immediateThumbnailData, forKey: "thumb")
            } else {
                encoder.encodeNil(forKey: "thumb")
            }
            if let videoDuration {
                encoder.encodeInt32(videoDuration, forKey: "duration")
            } else {
                encoder.encodeNil(forKey: "duration")
            }
        case let .full(media):
            encoder.encodeInt32(1, forKey: "t")
            encoder.encodeObject(media, forKey: "media")
        }
    }
}
