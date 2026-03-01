import Foundation
import Display
import SwiftSignalKit
import TelegramCore
import TelegramPresentationData
import AccountContext

public enum StatsSubject {
    case message(id: EngineMessage.Id)
}

public enum ChannelStatsSection {
    case stats
}

public func messageStatsController(
    context: AccountContext,
    updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)? = nil,
    subject: StatsSubject
) -> ViewController {
    let _ = context
    let _ = updatedPresentationData
    let _ = subject
    return ViewController(navigationBarPresentationData: nil)
}

public func channelStatsController(
    context: AccountContext,
    updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)? = nil,
    peerId: EnginePeer.Id,
    section: ChannelStatsSection = .stats
) -> ViewController {
    let _ = context
    let _ = updatedPresentationData
    let _ = peerId
    let _ = section
    return ViewController(navigationBarPresentationData: nil)
}

public func groupStatsController(
    context: AccountContext,
    updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)? = nil,
    peerId: EnginePeer.Id
) -> ViewController {
    let _ = context
    let _ = updatedPresentationData
    let _ = peerId
    return ViewController(navigationBarPresentationData: nil)
}
