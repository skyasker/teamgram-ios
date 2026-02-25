import Foundation
import UIKit
import SwiftSignalKit
import TelegramCore
import AccountContext

enum ChatListSelectionReadOption: Equatable {
    case all(enabled: Bool)
    case selective(enabled: Bool)
}

struct ChatListSelectionOptions: Equatable {
    let read: ChatListSelectionReadOption
    let delete: Bool
}

func chatListSelectionOptions(context: AccountContext, peerIds: Set<EnginePeer.Id>) -> Signal<ChatListSelectionOptions, NoError> {
    if peerIds.isEmpty {
        return context.engine.data.subscribe(TelegramEngine.EngineData.Item.Messages.TotalReadCounters())
        |> map { readCounters -> ChatListSelectionOptions in
            var hasUnread = false
            if readCounters.count(for: .raw, in: .chats, with: .all) != 0 {
                hasUnread = true
            }
            return ChatListSelectionOptions(read: .all(enabled: hasUnread), delete: false)
        }
        |> distinctUntilChanged
    } else {
        return context.engine.data.subscribe(EngineDataList(
            peerIds.map(TelegramEngine.EngineData.Item.Messages.PeerReadCounters.init)
        ))
        |> map { readCounters -> ChatListSelectionOptions in
            var hasUnread = false
            for counters in readCounters {
                if counters.isUnread {
                    hasUnread = true
                    break
                }
            }
            return ChatListSelectionOptions(read: .selective(enabled: hasUnread), delete: true)
        }
        |> distinctUntilChanged
    }
}
