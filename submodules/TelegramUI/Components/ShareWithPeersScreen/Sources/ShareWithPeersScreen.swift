import UIKit
import Display
import SwiftSignalKit
import TelegramCore
import AccountContext

public final class ShareWithPeersScreen: ViewController {
    public final class State {
        public init() {
        }
    }
    
    public final class StateContext {
        public enum Subject: Equatable {
            case peers(peers: [EnginePeer], peerId: EnginePeer.Id?)
            case stories(editing: Bool)
            case chats(blocked: Bool)
            case contacts(base: EngineStoryPrivacy.Base)
            case contactsSearch(query: String, onlyContacts: Bool)
            case members(isGroup: Bool, peerId: EnginePeer.Id, searchQuery: String?)
            case channels(isGroup: Bool, exclude: Set<EnginePeer.Id>, searchQuery: String?)
        }
        
        public let subject: Subject
        public let editing: Bool
        public let ready: Signal<Bool, NoError>
        
        public init(
            context: AccountContext,
            subject: Subject = .chats(blocked: false),
            editing: Bool = false,
            initialSelectedPeers: [EngineStoryPrivacy.Base: [EnginePeer.Id]] = [:],
            initialPeerIds: Set<EnginePeer.Id> = Set(),
            closeFriends: Signal<[EnginePeer], NoError> = .single([]),
            adminedChannels: Signal<[EnginePeer], NoError> = .single([]),
            blockedPeersContext: BlockedPeersContext? = nil
        ) {
            let _ = context
            let _ = initialSelectedPeers
            let _ = initialPeerIds
            let _ = closeFriends
            let _ = adminedChannels
            let _ = blockedPeersContext
            
            self.subject = subject
            self.editing = editing
            self.ready = .single(true)
        }
    }
    
    public var dismissed: () -> Void = {}
    
    public init(
        context: AccountContext,
        initialPrivacy: EngineStoryPrivacy,
        initialSendAsPeerId: EnginePeer.Id? = nil,
        allowScreenshots: Bool,
        pin: Bool,
        timeout: Int = 0,
        mentions: [String] = [],
        coverImage: UIImage? = nil,
        stateContext: StateContext,
        completion: @escaping (EnginePeer.Id?, EngineStoryPrivacy, Bool, Bool, [EnginePeer], Bool) -> Void,
        editCategory: @escaping (EngineStoryPrivacy, Bool, Bool) -> Void,
        editBlockedPeers: @escaping (EngineStoryPrivacy, Bool, Bool) -> Void,
        editCover: @escaping () -> Void = {}
    ) {
        let _ = context
        let _ = initialPrivacy
        let _ = initialSendAsPeerId
        let _ = allowScreenshots
        let _ = pin
        let _ = timeout
        let _ = mentions
        let _ = coverImage
        let _ = stateContext
        let _ = editCategory
        let _ = editBlockedPeers
        let _ = editCover
        
        super.init(navigationBarPresentationData: nil)
        
    }
    
    required public init(coder: NSCoder) {
        preconditionFailure()
    }
    
    deinit {
        self.dismissed()
    }
}
