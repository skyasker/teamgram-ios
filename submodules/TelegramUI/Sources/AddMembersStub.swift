import Foundation
import SwiftSignalKit
import AccountContext
import TelegramCore
import TelegramPresentationData
import Display
import Postbox
#if canImport(PeerInfoScreen)
import PeerInfoScreen
#endif

func presentAddMembersImpl(context: AccountContext, updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)?, parentController: ViewController, groupPeer: Peer, selectAddMemberDisposable: MetaDisposable, addMemberDisposable: MetaDisposable) {
#if canImport(PeerInfoScreen)
    peerInfoScreenPresentAddMembersImpl(context: context, updatedPresentationData: updatedPresentationData, parentController: parentController, groupPeer: groupPeer, selectAddMemberDisposable: selectAddMemberDisposable, addMemberDisposable: addMemberDisposable)
#else
    let _ = context
    let _ = updatedPresentationData
    let _ = parentController
    let _ = groupPeer
    let _ = selectAddMemberDisposable
    let _ = addMemberDisposable
#endif
}
