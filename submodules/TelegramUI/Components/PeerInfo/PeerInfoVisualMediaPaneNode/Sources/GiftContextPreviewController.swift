import Foundation
import Display
import AccountContext

final class GiftContextPreviewController: ViewController {
    private let context: AccountContext
    
    init(context: AccountContext) {
        self.context = context
        super.init(navigationBarPresentationData: nil)
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
