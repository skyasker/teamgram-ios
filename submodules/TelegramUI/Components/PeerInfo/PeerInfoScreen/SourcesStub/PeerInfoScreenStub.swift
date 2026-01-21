import Foundation
import UIKit
import AsyncDisplayKit
import Display
import SwiftSignalKit
import AccountContext
import TelegramCore
import TelegramPresentationData
import Postbox
import ContextUI
import MediaEditor
import MediaEditorScreen

public protocol PeerInfoScreenNodeProtocol: AnyObject {
    func displaySharedMediaFastScrollingTooltip()
}

public enum PeerInfoAvatarEditingMode {
    case generic
    case accept
}

public final class PeerInfoScreenImpl: ViewController, PeerInfoScreen {
    public let context: AccountContext
    public let peerId: PeerId
    public let privacySettings: Promise<AccountPrivacySettings?> = Promise(nil)

    public weak var parentController: AnyObject?

    private let presentationData: PresentationData
    private let isSettingsScreen: Bool
    private let infoTextNode = ASTextNode()

    public init(
        context: AccountContext,
        updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)?,
        peerId: PeerId,
        avatarInitiallyExpanded: Bool,
        isOpenedFromChat: Bool,
        nearbyPeerDistance: Int32?,
        reactionSourceMessageId: MessageId?,
        callMessages: [Message],
        isSettings: Bool = false,
        isMyProfile: Bool = false,
        hintGroupInCommon: PeerId? = nil,
        forumTopicThread: ChatReplyThreadMessage? = nil,
        switchToRecommendedChannels: Bool = false,
        switchToGifts: Bool = false,
        switchToGroupsInCommon: Bool = false
    ) {
        let _ = updatedPresentationData
        let _ = avatarInitiallyExpanded
        let _ = isOpenedFromChat
        let _ = nearbyPeerDistance
        let _ = reactionSourceMessageId
        let _ = callMessages
        let _ = isSettings
        let _ = isMyProfile
        let _ = hintGroupInCommon
        let _ = forumTopicThread
        let _ = switchToRecommendedChannels
        let _ = switchToGifts
        let _ = switchToGroupsInCommon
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

    required public init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override public func loadDisplayNode() {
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

    override public func containerLayoutUpdated(_ layout: ContainerViewLayout, transition: ContainedViewLayoutTransition) {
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

    public func openAvatarSetup(completedWithUploadingImage: @escaping (UIImage, Signal<PeerInfoAvatarUploadStatus, NoError>) -> UIView?) {
        let _ = completedWithUploadingImage
    }

    public func openAvatars() {
    }

    public func openBirthdaySetup() {
    }

    public func updateProfilePhoto(_ image: UIImage, mode: PeerInfoAvatarEditingMode, uploadStatus: Promise<PeerInfoAvatarUploadStatus>?) {
        let _ = image
        let _ = mode
        let _ = uploadStatus
    }

    public func updateProfileVideo(_ image: UIImage, video: MediaEditorScreenImpl.MediaResult.VideoResult?, values: MediaEditorValues?, markup: UploadPeerPhotoMarkup?, mode: PeerInfoAvatarEditingMode, uploadStatus: Promise<PeerInfoAvatarUploadStatus>?) {
        let _ = image
        let _ = video
        let _ = values
        let _ = markup
        let _ = mode
        let _ = uploadStatus
    }

    public func oldUpdateProfileVideo(_ image: UIImage, asset: Any?, adjustments: Any?, mode: PeerInfoAvatarEditingMode) {
        let _ = image
        let _ = asset
        let _ = adjustments
        let _ = mode
    }

    public func togglePaneIsReordering(isReordering: Bool) {
        let _ = isReordering
    }

    public func cancelItemSelection() {
    }

    public static func openPeer(context: AccountContext, peerId: PeerId, navigation: ChatControllerInteractionNavigateToPeer, navigationController: NavigationController) {
        let _ = context
        let _ = peerId
        let _ = navigation
        let _ = navigationController
    }

    public static func displayChatNavigationMenu(context: AccountContext, chatNavigationStack: [ChatNavigationStackItem], nextFolderId: Int32?, parentController: ViewController, backButtonView: UIView, navigationController: NavigationController, gesture: ContextGesture) {
        let _ = context
        let _ = chatNavigationStack
        let _ = nextFolderId
        let _ = parentController
        let _ = backButtonView
        let _ = navigationController
        let _ = gesture
    }

    public static func openSavedMessagesMoreMenu(context: AccountContext, sourceController: ViewController, isViewingAsTopics: Bool, sourceView: UIView, gesture: ContextGesture?) {
        let _ = context
        let _ = sourceController
        let _ = isViewingAsTopics
        let _ = sourceView
        let _ = gesture
    }

    public static func preloadBirthdayAnimations(context: AccountContext, birthday: TelegramBirthday) {
        let _ = context
        let _ = birthday
    }
}

public func keepPeerInfoScreenDataHot(context: AccountContext, peerId: PeerId, chatLocation: ChatLocation, chatLocationContextHolder: Atomic<ChatLocationContextHolder?>) -> Signal<Never, NoError> {
    let _ = context
    let _ = peerId
    let _ = chatLocation
    let _ = chatLocationContextHolder
    return .complete()
}

public func hasAvailablePeerInfoMediaPanes(context: AccountContext, peerId: PeerId) -> Signal<Bool, NoError> {
    let _ = context
    let _ = peerId
    return .single(false)
}
