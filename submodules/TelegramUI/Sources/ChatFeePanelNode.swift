import Foundation
import AsyncDisplayKit
import Display
import AccountContext
import ChatPresentationInterfaceState

final class ChatFeePanelNode: ASDisplayNode {
    private let context: AccountContext

    init(context: AccountContext) {
        self.context = context
        super.init()
    }

    func updateLayout(width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, transition: ContainedViewLayoutTransition, interfaceState: ChatPresentationInterfaceState) -> CGFloat {
        return 0.0
    }
}
