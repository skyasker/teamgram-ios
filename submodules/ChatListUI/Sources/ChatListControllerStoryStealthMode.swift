import Foundation
import Display
import TelegramPresentationData
import PresentationDataUtils
import AccountContext
import AlertUI

extension ChatListControllerImpl {
    func requestStealthMode() {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        let controller = textAlertController(context: self.context, title: nil, text: presentationData.strings.Theme_Unsupported, actions: [
            TextAlertAction(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})
        ])
        self.present(controller, in: .window(.root))
    }
    
    func presentStealthModeUpgrade(action: @escaping () -> Void) {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        let controller = textAlertController(context: self.context, title: nil, text: presentationData.strings.Theme_Unsupported, actions: [
            TextAlertAction(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})
        ])
        self.present(controller, in: .window(.root))
    }
    
    func presentUpgradeStoriesScreen() {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        let controller = textAlertController(context: self.context, title: nil, text: presentationData.strings.Theme_Unsupported, actions: [
            TextAlertAction(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})
        ])
        self.present(controller, in: .window(.root))
    }
}
