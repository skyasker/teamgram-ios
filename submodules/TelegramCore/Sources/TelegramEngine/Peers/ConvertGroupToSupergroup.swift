import Postbox
import SwiftSignalKit

public enum GroupConversionUnavailableError {
    case generic
}

public func unavailableGroupConversion(account: Account, peerId: PeerId) -> Signal<Never, GroupConversionUnavailableError> {
    let _ = account
    let _ = peerId
    return .fail(.generic)
}
