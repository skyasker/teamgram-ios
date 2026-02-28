import Foundation
import TelegramPresentationData
import AccountContext
import Postbox
import SwiftSignalKit
import Display

extension ChatControllerImpl {    
    func openMessageReplies(messageId: MessageId, displayProgressInMessage: MessageId?, isChannelPost: Bool, atMessage atMessageId: MessageId?, displayModalProgress: Bool) {
        let _ = (messageId, displayProgressInMessage, isChannelPost, atMessageId, displayModalProgress)
    }
    
    static func openMessageReplies(context: AccountContext, updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)? = nil, navigationController: NavigationController, present: @escaping (ViewController, Any?) -> Void, messageId: MessageId, isChannelPost: Bool, atMessage atMessageId: MessageId?, displayModalProgress: Bool) -> Signal<Never, NoError> {
        let _ = (context, updatedPresentationData, navigationController, present, messageId, isChannelPost, atMessageId, displayModalProgress)
        return .complete()
    }
}
