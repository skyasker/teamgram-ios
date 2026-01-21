import Foundation
import SwiftSignalKit
import Display
import AccountContext
import TelegramCore

public final class CreateExternalMediaStreamScreen: ViewController {
    public enum Mode {
        case create
        case edit
    }
    
    public init(context: AccountContext, peerId: EnginePeer.Id, credentialsPromise: Promise<GroupCallStreamCredentials>?, mode: Mode) {
        let _ = context
        let _ = peerId
        let _ = credentialsPromise
        let _ = mode
        super.init(navigationBarPresentationData: nil)
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
