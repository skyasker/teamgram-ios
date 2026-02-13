import AsyncDisplayKit
import Display
import SwiftSignalKit
import Postbox
import TelegramCore
import TelegramPresentationData
import AccountContext
import ContextUI
import ChatControllerInteraction
import PeerInfoPaneNode

final class PeerInfoRecommendedPeersPaneNode: ASDisplayNode, PeerInfoPaneNode {
    private let ready = Promise<Bool>()

    weak var parentController: ViewController?

    var isReady: Signal<Bool, NoError> {
        return self.ready.get()
    }

    var status: Signal<PeerInfoStatusData?, NoError> {
        return .single(nil)
    }

    var tabBarOffsetUpdated: ((ContainedViewLayoutTransition) -> Void)?
    var tabBarOffset: CGFloat {
        return 0.0
    }

    init(context: AccountContext, peerId: PeerId, chatControllerInteraction: ChatControllerInteraction, openPeerContextAction: @escaping (Bool, Peer, ASDisplayNode, ContextGesture?) -> Void) {
        let _ = context
        let _ = peerId
        let _ = chatControllerInteraction
        let _ = openPeerContextAction
        super.init()
        self.ready.set(.single(true))
    }

    func ensureMessageIsVisible(id: MessageId) {
    }

    func scrollToTop() -> Bool {
        return false
    }

    func update(size: CGSize, topInset: CGFloat, sideInset: CGFloat, bottomInset: CGFloat, deviceMetrics: DeviceMetrics, visibleHeight: CGFloat, isScrollingLockedAtTop: Bool, expandProgress: CGFloat, navigationHeight: CGFloat, presentationData: PresentationData, synchronous: Bool, transition: ContainedViewLayoutTransition) {
        let _ = size
        let _ = topInset
        let _ = sideInset
        let _ = bottomInset
        let _ = deviceMetrics
        let _ = visibleHeight
        let _ = isScrollingLockedAtTop
        let _ = expandProgress
        let _ = navigationHeight
        let _ = presentationData
        let _ = synchronous
        let _ = transition
    }

    func transferVelocity(_ velocity: CGFloat) {
        let _ = velocity
    }

    func cancelPreviewGestures() {
    }

    func findLoadedMessage(id: MessageId) -> Message? {
        return nil
    }

    func transitionNodeForGallery(messageId: MessageId, media: Media) -> (ASDisplayNode, CGRect, () -> (UIView?, UIView?))? {
        return nil
    }

    func addToTransitionSurface(view: UIView) {
    }

    func updateHiddenMedia() {
    }

    func updateSelectedMessages(animated: Bool) {
        let _ = animated
    }
}
