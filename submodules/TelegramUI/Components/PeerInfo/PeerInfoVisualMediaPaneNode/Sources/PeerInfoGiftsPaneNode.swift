import AsyncDisplayKit
import Display
import SwiftSignalKit
import Postbox
import TelegramCore
import TelegramPresentationData
import AccountContext
import ChatControllerInteraction
import PeerInfoPaneNode

public final class PeerInfoGiftsPaneNode: ASDisplayNode, PeerInfoPaneNode {
    private let ready = Promise<Bool>()
    
    public var isReady: Signal<Bool, NoError> {
        return self.ready.get()
    }
    
    public weak var parentController: ViewController?
    
    public var status: Signal<PeerInfoStatusData?, NoError> {
        return .single(nil)
    }
    
    public var tabBarOffsetUpdated: ((ContainedViewLayoutTransition) -> Void)?
    public var tabBarOffset: CGFloat {
        return 0.0
    }
    
    public init(context: AccountContext, peerId: PeerId, chatControllerInteraction: ChatControllerInteraction, profileGifts: ProfileGiftsContext, canManage: Bool) {
        let _ = context
        let _ = peerId
        let _ = chatControllerInteraction
        let _ = profileGifts
        let _ = canManage
        super.init()
        self.ready.set(.single(true))
    }
    
    public func update(size: CGSize, topInset: CGFloat, sideInset: CGFloat, bottomInset: CGFloat, deviceMetrics: DeviceMetrics, visibleHeight: CGFloat, isScrollingLockedAtTop: Bool, expandProgress: CGFloat, navigationHeight: CGFloat, presentationData: PresentationData, synchronous: Bool, transition: ContainedViewLayoutTransition) {
    }
    
    public func scrollToTop() -> Bool {
        return false
    }
    
    public func transferVelocity(_ velocity: CGFloat) {
    }
    
    public func cancelPreviewGestures() {
    }
    
    public func findLoadedMessage(id: MessageId) -> Message? {
        return nil
    }
    
    public func transitionNodeForGallery(messageId: MessageId, media: Media) -> (ASDisplayNode, CGRect, () -> (UIView?, UIView?))? {
        return nil
    }
    
    public func addToTransitionSurface(view: UIView) {
    }
    
    public func updateHiddenMedia() {
    }
    
    public func updateSelectedMessages(animated: Bool) {
    }
    
    public func ensureMessageIsVisible(id: MessageId) {
    }
}
