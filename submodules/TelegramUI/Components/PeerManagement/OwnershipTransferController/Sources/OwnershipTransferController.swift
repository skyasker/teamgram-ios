import Foundation
import Display
import SwiftSignalKit
import TelegramPresentationData
import AccountContext

public func ownershipTransferController(
    context: AccountContext,
    updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)? = nil,
    initialError: MessageActionCallbackError,
    present: @escaping (ViewController, Any?) -> Void,
    commit: @escaping (String) -> Signal<MessageActionCallbackResult, MessageActionCallbackError>,
    completion: @escaping (MessageActionCallbackResult) -> Void
) -> ViewController {
    let _ = context
    let _ = updatedPresentationData
    let _ = initialError
    let _ = present
    let _ = commit
    let _ = completion
    return ViewController(navigationBarPresentationData: nil)
}
