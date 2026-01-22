import Foundation
import Display
import AccountContext

final class MonetizationIntroScreen: ViewController {
    enum Mode {
        case channel
        case bot
    }

    init(context: AccountContext, mode: Mode, openMore: @escaping () -> Void) {
        let _ = context
        let _ = mode
        let _ = openMore
        super.init(navigationBarPresentationData: nil)
    }

    required init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
