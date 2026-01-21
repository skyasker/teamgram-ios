import Foundation
import Display
import SwiftSignalKit
import TelegramPresentationData
import AccountContext

public enum OldChannelsControllerIntent {
    case create
    case upgrade
    case join
}

public func oldChannelsController(
    context: AccountContext,
    updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)? = nil,
    intent: OldChannelsControllerIntent,
    completed: @escaping (Bool) -> Void = { _ in }
) -> ViewController {
    let _ = context
    let _ = updatedPresentationData
    let _ = intent
    let _ = completed
    return ViewController(navigationBarPresentationData: nil)
}
