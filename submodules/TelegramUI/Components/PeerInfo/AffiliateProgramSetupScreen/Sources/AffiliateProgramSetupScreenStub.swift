import Foundation
import Display
import SwiftSignalKit
import TelegramCore
import TelegramPresentationData
import AccountContext

public final class AffiliateProgramSetupScreen: ViewController {
    public final class Content: AffiliateProgramSetupScreenInitialData {
        public init() {
        }
    }
    
    public init(context: AccountContext, initialContent: AffiliateProgramSetupScreenInitialData) {
        let _ = context
        let _ = initialContent
        super.init(navigationBarPresentationData: nil)
    }
    
    required public init(coder: NSCoder) {
        preconditionFailure()
    }
    
    public static func content(context: AccountContext, peerId: EnginePeer.Id, mode: AffiliateProgramSetupScreenMode) -> Signal<AffiliateProgramSetupScreenInitialData, NoError> {
        let _ = context
        let _ = peerId
        let _ = mode
        return .single(Content())
    }
}

public final class JoinAffiliateProgramScreen: ViewController {
    public typealias Mode = JoinAffiliateProgramScreenMode
    
    public init(context: AccountContext, sourcePeer: EnginePeer, commissionPermille: Int32, programDuration: Int32?, revenuePerUser: Double, mode: Mode) {
        let _ = context
        let _ = sourcePeer
        let _ = commissionPermille
        let _ = programDuration
        let _ = revenuePerUser
        let _ = mode
        super.init(navigationBarPresentationData: nil)
    }
    
    required public init(coder: NSCoder) {
        preconditionFailure()
    }
}
