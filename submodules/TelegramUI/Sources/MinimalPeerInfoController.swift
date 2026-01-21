import Foundation
import UIKit
import AsyncDisplayKit
import Display
import SwiftSignalKit
import AccountContext
import TelegramCore
import TelegramPresentationData
import Postbox

final class MinimalPeerInfoController: ViewController, PeerInfoScreen {
    let context: AccountContext
    let peerId: PeerId
    let privacySettings: Promise<AccountPrivacySettings?> = Promise(nil)

    private let presentationData: PresentationData
    private let isSettingsScreen: Bool
    private let infoTextNode = ASTextNode()

    init(context: AccountContext, peerId: PeerId, isSettings: Bool) {
        self.context = context
        self.peerId = peerId
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.isSettingsScreen = isSettings
        super.init(navigationBarPresentationData: nil)

        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        if isSettings {
            self.title = self.presentationData.strings.Settings_Title
            self.tabBarItem.title = self.presentationData.strings.Settings_Title
            let icon = UIImage(bundleImageName: "Chat List/Tabs/IconSettings")
            self.tabBarItem.image = icon
            self.tabBarItem.selectedImage = icon
            if !self.presentationData.reduceMotion {
                self.tabBarItem.animationName = "TabSettings"
            }
        } else {
            self.title = "Profile"
        }
    }

    required init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadDisplayNode() {
        self.displayNode = ASDisplayNode()
        self.displayNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor

        let infoText: String
        if self.isSettingsScreen {
            infoText = "Settings"
        } else {
            infoText = "Profile\n\(self.peerId)"
        }
        self.infoTextNode.maximumNumberOfLines = 0
        self.infoTextNode.attributedText = NSAttributedString(
            string: infoText,
            font: Font.medium(17.0),
            textColor: self.presentationData.theme.list.itemPrimaryTextColor
        )
        self.infoTextNode.truncationMode = .byTruncatingTail
        self.displayNode.addSubnode(self.infoTextNode)
        self.displayNodeDidLoad()
    }

    override func containerLayoutUpdated(_ layout: ContainerViewLayout, transition: ContainedViewLayoutTransition) {
        super.containerLayoutUpdated(layout, transition: transition)

        let horizontalInset: CGFloat = 16.0
        let contentWidth = max(1.0, layout.size.width - layout.safeInsets.left - layout.safeInsets.right - horizontalInset * 2.0)
        let textSize = self.infoTextNode.measure(CGSize(width: contentWidth, height: layout.size.height))
        let textFrame = CGRect(
            x: floor((layout.size.width - textSize.width) / 2.0),
            y: floor((layout.size.height - textSize.height) / 2.0),
            width: textSize.width,
            height: textSize.height
        )
        transition.updateFrame(node: self.infoTextNode, frame: textFrame)
    }

    func openAvatarSetup(completedWithUploadingImage: @escaping (UIImage, Signal<PeerInfoAvatarUploadStatus, NoError>) -> UIView?) {
        let _ = completedWithUploadingImage
    }

    func openAvatars() {
    }

    func openBirthdaySetup() {
    }

    func togglePaneIsReordering(isReordering: Bool) {
        let _ = isReordering
    }

    func cancelItemSelection() {
    }
}
