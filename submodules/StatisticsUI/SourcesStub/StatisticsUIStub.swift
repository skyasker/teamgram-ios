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
    case boosts
    case monetization
}

public func messageStatsController(
    context: AccountContext,
    updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)? = nil,
    subject: StatsSubject
) -> ViewController {
    return ViewController(navigationBarPresentationData: nil)
}

public func channelStatsController(
    context: AccountContext,
    updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)? = nil,
    peerId: EnginePeer.Id,
    section: ChannelStatsSection = .stats,
    existingRevenueContext: RevenueStatsContext? = nil,
    boostStatus: ChannelBoostStatus? = nil,
    boostStatusUpdated: ((ChannelBoostStatus) -> Void)? = nil
) -> ViewController {
    return ViewController(navigationBarPresentationData: nil)
}

public func groupStatsController(
    context: AccountContext,
    updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)? = nil,
    peerId: EnginePeer.Id
) -> ViewController {
    return ViewController(navigationBarPresentationData: nil)
}
