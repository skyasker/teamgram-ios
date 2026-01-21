import Foundation
import AccountContext
import Display
import SwiftSignalKit
import TelegramCore
import TelegramPresentationData

public final class UserAppearanceScreen: ViewController {
    public init(context: AccountContext, updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)? = nil) {
        super.init(navigationBarPresentationData: nil)
    }
    
    required public init(coder: NSCoder) {
        preconditionFailure()
    }
}

public final class ChannelAppearanceScreen: ViewController {
    public init(context: AccountContext, updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)? = nil, peerId: EnginePeer.Id, boostStatus: Any? = nil) {
        super.init(navigationBarPresentationData: nil)
    }
    
    required public init(coder: NSCoder) {
        preconditionFailure()
    }
}
