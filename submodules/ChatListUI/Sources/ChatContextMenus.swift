import Foundation
import UIKit
import SwiftSignalKit
import ContextUI
import AccountContext
import Postbox
import TelegramCore
import Display
import OverlayStatusController
import AlertUI
import PresentationDataUtils
import UndoUI
import TelegramPresentationData
import TelegramStringFormatting
import ChatTimerScreen
import NotificationPeerExceptionController

enum ChatContextMenuSource {
    case chatList
    case search(ChatListSearchContextActionSource)
}

func chatContextMenuItems(context: AccountContext, peerId: PeerId, promoInfo: ChatListNodeEntryPromoInfo?, source: ChatContextMenuSource, chatListController: ChatListControllerImpl?, joined: Bool) -> Signal<[ContextMenuItem], NoError> {
    let presentationData = context.sharedContext.currentPresentationData.with({ $0 })
    let strings = presentationData.strings
    let presentUnsupported: () -> Void = { [weak chatListController] in
        let controller = textAlertController(context: context, title: nil, text: presentationData.strings.Theme_Unsupported, actions: [
            TextAlertAction(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})
        ])
        chatListController?.present(controller, in: .window(.root))
    }

    return combineLatest(
        context.engine.data.get(TelegramEngine.EngineData.Item.Messages.ChatListIndex(id: peerId)),
        context.engine.peers.recentlySearchedPeers() |> take(1),
        context.engine.data.get(
            TelegramEngine.EngineData.Item.Peer.Peer(id: context.account.peerId),
            TelegramEngine.EngineData.Item.Configuration.UserLimits(isPremium: false),
            TelegramEngine.EngineData.Item.Configuration.UserLimits(isPremium: true)
        )
    )
    |> mapToSignal { chatListIndex, recentlySearchedPeers, limitsData -> Signal<[ContextMenuItem], NoError> in
        let location: TogglePeerChatPinnedLocation = .group(.root)

        return context.engine.peers.getPinnedItemIds(location: location)
        |> mapToSignal { pinnedItemIds -> Signal<[ContextMenuItem], NoError> in
            let isPinned = pinnedItemIds.contains(.peer(peerId))
            
            let renderedPeer = context.engine.data.get(TelegramEngine.EngineData.Item.Peer.RenderedPeer(id: peerId))
            
            return renderedPeer
            |> mapToSignal { renderedPeer -> Signal<[ContextMenuItem], NoError> in
                guard let renderedPeer = renderedPeer else {
                    return .single([])
                }
                guard let peer = renderedPeer.chatMainPeer else {
                    return .single([])
                }
                
                return context.engine.data.get(
                    TelegramEngine.EngineData.Item.Peer.IsContact(id: peer.id),
                    TelegramEngine.EngineData.Item.Peer.NotificationSettings(id: peer.id),
                    TelegramEngine.EngineData.Item.NotificationSettings.Global(),
                    TelegramEngine.EngineData.Item.Messages.PeerReadCounters(id: peer.id)
                )
                |> map { [weak chatListController] isContact, notificationSettings, globalNotificationSettings, readCounters -> [ContextMenuItem] in
                    if promoInfo != nil {
                        return []
                    }

                    var items: [ContextMenuItem] = []

                    if case let .search(search) = source {
                        switch search {
                        case .recentPeers:
                            items.append(.action(ContextMenuActionItem(text: strings.ChatList_Context_RemoveFromRecents, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Clear"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
                                let _ = (context.engine.peers.removeRecentPeer(peerId: peerId)
                                |> deliverOnMainQueue).startStandalone(completed: {
                                    f(.default)
                                })
                            })))
                            items.append(.separator)
                        case .recentSearch:
                            items.append(.action(ContextMenuActionItem(text: strings.ChatList_Context_RemoveFromRecents, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Clear"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
                                let _ = (context.engine.peers.removeRecentlySearchedPeer(peerId: peerId)
                                |> deliverOnMainQueue).startStandalone(completed: {
                                    f(.default)
                                })
                            })))
                            items.append(.separator)
                        case .search:
                            if recentlySearchedPeers.contains(where: { $0.peer.peerId == peerId }) {
                                items.append(.action(ContextMenuActionItem(text: strings.ChatList_Context_RemoveFromRecents, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Clear"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
                                    let _ = (context.engine.peers.removeRecentlySearchedPeer(peerId: peerId)
                                    |> deliverOnMainQueue).startStandalone(completed: {
                                        f(.default)
                                    })
                                })))
                                items.append(.separator)
                            }
                        }
                    }

                    let isSavedMessages = peerId == context.account.peerId
                    
                    if !isSavedMessages, case let .user(peer) = peer, !peer.flags.contains(.isSupport), peer.botInfo == nil && !peer.isDeleted {
                        if !isContact {
                            items.append(.action(ContextMenuActionItem(text: strings.ChatList_Context_AddToContacts, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/AddUser"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                context.sharedContext.openAddPersonContact(context: context, peerId: peerId, pushController: { controller in
                                    if let navigationController = chatListController?.navigationController as? NavigationController {
                                        navigationController.pushViewController(controller)
                                    }
                                }, present: { c, a in
                                    if let chatListController = chatListController {
                                        chatListController.present(c, in: .window(.root), with: a)
                                    }
                                })
                                f(.default)
                            })))
                            items.append(.separator)
                        }
                    }
                    
                        var isUnread = false
                        if readCounters.isUnread {
                            isUnread = true
                        }
                        
                        if isUnread {
                            items.append(.action(ContextMenuActionItem(text: strings.ChatList_Context_MarkAsRead, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/MarkAsRead"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                let _ = context.engine.messages.togglePeersUnreadMarkInteractively(peerIds: [peerId], setToValue: nil).startStandalone()
                                f(.default)
                            })))
                        } else {
                            items.append(.action(ContextMenuActionItem(text: strings.ChatList_Context_MarkAsUnread, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/MarkAsUnread"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                let _ = context.engine.messages.togglePeersUnreadMarkInteractively(peerIds: [peerId], setToValue: nil).startStandalone()
                                f(.default)
                            })))
                        }
                        
                        if chatListIndex != nil {
                            items.append(.action(ContextMenuActionItem(text: isPinned ? strings.ChatList_Context_Unpin : strings.ChatList_Context_Pin, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: isPinned ? "Chat/Context Menu/Unpin" : "Chat/Context Menu/Pin"), color: theme.contextMenu.primaryColor) }, action: { c, f in
                                let _ = (context.engine.peers.toggleItemPinned(location: location, itemId: .peer(peerId))
                                         |> deliverOnMainQueue).startStandalone(next: { result in
                                    switch result {
                                    case .done:
                                        f(.default)
                                    case .limitExceeded(_, _):
                                        f(.default)
                                        presentUnsupported()
                                    }
                                })
                            })))
                            
                            if !isSavedMessages {
                                var isMuted = false
                                if case let .muted(until) = notificationSettings.muteState, until >= Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970) {
                                    isMuted = true
                                } else if case .default = notificationSettings.muteState {
                                    if case .user = peer {
                                        isMuted = !globalNotificationSettings.privateChats.enabled
                                    } else if case .legacyGroup = peer {
                                        isMuted = !globalNotificationSettings.groupChats.enabled
                                    } else if case let .channel(channel) = peer {
                                        switch channel.info {
                                        case .group:
                                            isMuted = !globalNotificationSettings.groupChats.enabled
                                        case .broadcast:
                                            isMuted = !globalNotificationSettings.channels.enabled
                                        }
                                    }
                                }
                                items.append(.action(ContextMenuActionItem(text: isMuted ? strings.ChatList_Context_Unmute : strings.ChatList_Context_Mute, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: isMuted ? "Chat/Context Menu/Unmute" : "Chat/Context Menu/Muted"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                    let _ = (context.engine.peers.togglePeerMuted(peerId: peerId, threadId: nil)
                                             |> deliverOnMainQueue).startStandalone(completed: {
                                        f(.default)
                                    })
                                })))
                            }
                        } else {
                            if case .search = source {
                                if case let .channel(peer) = peer {
                                    let text: String
                                    if case .broadcast = peer.info {
                                        text = strings.ChatList_Context_JoinChannel
                                    } else {
                                        text = strings.ChatList_Context_JoinChat
                                    }
                                    items.append(.action(ContextMenuActionItem(text: text, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Add"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                        var createSignal = context.peerChannelMemberCategoriesContextsManager.join(engine: context.engine, peerId: peerId, hash: nil)
                                        var cancelImpl: (() -> Void)?
                                        let progressSignal = Signal<Never, NoError> { subscriber in
                                            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                            let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                                                cancelImpl?()
                                            }))
                                            chatListController?.present(controller, in: .window(.root))
                                            return ActionDisposable { [weak controller] in
                                                Queue.mainQueue().async() {
                                                    controller?.dismiss()
                                                }
                                            }
                                        }
                                        |> runOn(Queue.mainQueue())
                                        |> delay(0.15, queue: Queue.mainQueue())
                                        let progressDisposable = progressSignal.start()
                                        
                                        createSignal = createSignal
                                        |> afterDisposed {
                                            Queue.mainQueue().async {
                                                progressDisposable.dispose()
                                            }
                                        }
                                        let joinChannelDisposable = MetaDisposable()
                                        cancelImpl = {
                                            joinChannelDisposable.set(nil)
                                        }
                                        
                                        joinChannelDisposable.set((createSignal
                                                                   |> deliverOnMainQueue).start(next: { _ in
                                        }, error: { _ in
                                            if let chatListController = chatListController {
                                                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                                chatListController.present(textAlertController(context: context, title: nil, text: presentationData.strings.Login_UnknownError, actions: [TextAlertAction(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                                            }
                                        }, completed: {
                                            let _ = (context.engine.data.get(TelegramEngine.EngineData.Item.Peer.Peer(id: peerId))
                                                     |> deliverOnMainQueue).startStandalone(next: { peer in
                                                guard let peer = peer else {
                                                    return
                                                }
                                                if let navigationController = (chatListController?.navigationController as? NavigationController) {
                                                    context.sharedContext.navigateToChatController(NavigateToChatControllerParams(navigationController: navigationController, context: context, chatLocation: .peer(peer)))
                                                }
                                            })
                                        }))
                                        f(.default)
                                    })))
                                }
                            }
                        }
                        
                        if case .chatList = source, chatListIndex != nil {
                            items.append(.action(ContextMenuActionItem(text: strings.ChatList_Context_Delete, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Delete"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
                                if let chatListController = chatListController {
                                    chatListController.deletePeerChat(peerId: peerId, joined: joined)
                                }
                                f(.default)
                            })))
                        }

                        if let item = items.last, case .separator = item {
                            items.removeLast()
                        }

                        return items
                    }
                }
            }
        }
    }

public func savedMessagesPeerMenuItems(context: AccountContext, threadId: Int64, parentController: ViewController, deletePeerChat: @escaping (EnginePeer.Id) -> Void) -> Signal<[ContextMenuItem], NoError> {
    let presentationData = context.sharedContext.currentPresentationData.with({ $0 })
    let strings = presentationData.strings

    return combineLatest(
        context.engine.data.get(
            TelegramEngine.EngineData.Item.Peer.Peer(id: PeerId(threadId))
        ),
        context.account.postbox.transaction { transaction -> [Int64] in
            return transaction.getPeerPinnedThreads(peerId: context.account.peerId)
        }
    )
    |> mapToSignal { [weak parentController] peer, pinnedThreadIds -> Signal<[ContextMenuItem], NoError> in
        var items: [ContextMenuItem] = []
        
        let _ = pinnedThreadIds
        let _ = parentController
        let _ = presentationData
        
        items.append(.action(ContextMenuActionItem(text: strings.ChatList_Context_Delete, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Delete"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
                deletePeerChat(PeerId(threadId))
            f(.default)
        })))
        
        return .single(items)
    }
}
