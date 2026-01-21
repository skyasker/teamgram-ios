import Foundation
import AsyncDisplayKit
import Display
import SwiftSignalKit
import TelegramCore
import TelegramPresentationData
import AccountContext
import Postbox
import SearchUI

public protocol SettingsController {
}

public enum ThemeSettingsEntryTag {
    case icon
}

public final class ThemeSettingsController: ViewController, SettingsController {
    public init(context: AccountContext) {
        let _ = context
        super.init(navigationBarPresentationData: nil)
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

public final class ThemeSettingsCrossfadeController: ViewController {
    public override init(navigationBarPresentationData: NavigationBarPresentationData?) {
        super.init(navigationBarPresentationData: navigationBarPresentationData)
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

public final class ThemePreviewController: ViewController {
    public init(context: AccountContext, previewTheme: PresentationTheme, source: Any) {
        let _ = context
        let _ = previewTheme
        let _ = source
        super.init(navigationBarPresentationData: nil)
    }

    public override init(navigationBarPresentationData: NavigationBarPresentationData?) {
        super.init(navigationBarPresentationData: navigationBarPresentationData)
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

public enum NotificationsAndSoundsEntryTag {
    case none
}

public final class TermsOfServiceController: ViewController {
    public var inProgress: Bool = false

    public init(presentationData: PresentationData, text: String, entities: [MessageTextEntity], ageConfirmation: Int32?, signingUp: Bool, accept: @escaping (String?) -> Void, decline: @escaping () -> Void, openUrl: @escaping (String) -> Void = { _ in }) {
        let _ = presentationData
        let _ = text
        let _ = entities
        let _ = ageConfirmation
        let _ = signingUp
        let _ = accept
        let _ = decline
        let _ = openUrl
        super.init(navigationBarPresentationData: nil)
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

public final class ProxyServerActionSheetController: ViewController {
    public convenience init(context: AccountContext, server: ProxyServerSettings) {
        self.init(
            presentationData: context.sharedContext.currentPresentationData.with { $0 },
            accountManager: context.sharedContext.accountManager,
            postbox: context.account.postbox,
            network: context.account.network,
            server: server,
            updatedPresentationData: nil
        )
    }

    public init(presentationData: PresentationData, accountManager: AccountManager<TelegramAccountManagerTypes>, postbox: Postbox, network: Network, server: ProxyServerSettings, updatedPresentationData: (initial: PresentationData, signal: Signal<PresentationData, NoError>)?) {
        let _ = presentationData
        let _ = accountManager
        let _ = postbox
        let _ = network
        let _ = server
        let _ = updatedPresentationData
        super.init(navigationBarPresentationData: nil)
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

public func themeSettingsController(context: AccountContext, focusOnItemTag: ThemeSettingsEntryTag? = nil) -> ViewController {
    let _ = focusOnItemTag
    return ThemeSettingsController(context: context)
}

public func notificationsAndSoundsController(context: AccountContext, exceptionsList: NotificationExceptionsList?, focusOnItemTag: NotificationsAndSoundsEntryTag? = nil) -> ViewController {
    let _ = context
    let _ = exceptionsList
    let _ = focusOnItemTag
    return ViewController(navigationBarPresentationData: nil)
}

public func translationSettingsController(context: AccountContext) -> ViewController {
    let _ = context
    return ViewController(navigationBarPresentationData: nil)
}

public enum ProxySettingsMode {
    case modal
}

public func proxySettingsController(context: AccountContext) -> ViewController {
    let _ = context
    return ViewController(navigationBarPresentationData: nil)
}

public func proxySettingsController(accountManager: AccountManager<TelegramAccountManagerTypes>, sharedContext: SharedAccountContext, postbox: Postbox, network: Network, mode: ProxySettingsMode, presentationData: PresentationData, updatedPresentationData: Signal<PresentationData, NoError>) -> ViewController {
    let _ = accountManager
    let _ = sharedContext
    let _ = postbox
    let _ = network
    let _ = mode
    let _ = presentationData
    let _ = updatedPresentationData
    return ViewController(navigationBarPresentationData: nil)
}

public func archiveSettingsController(context: AccountContext) -> ViewController {
    let _ = context
    return ViewController(navigationBarPresentationData: nil)
}

public func filterSettingsController(context: AccountContext, modal: Bool, scrollToTags: Bool, dismissed: (() -> Void)?) -> ViewController {
    let _ = context
    let _ = modal
    let _ = scrollToTags
    let _ = dismissed
    return ViewController(navigationBarPresentationData: nil)
}

public func makePrivacyAndSecurityController(context: AccountContext) -> ViewController {
    let _ = context
    return ViewController(navigationBarPresentationData: nil)
}

public func makeBioPrivacyController(context: AccountContext, settings: Promise<AccountPrivacySettings?>, present: @escaping (ViewController) -> Void) {
    let _ = context
    let _ = settings
    present(ViewController(navigationBarPresentationData: nil))
}

public func makeBirthdayPrivacyController(context: AccountContext, settings: Promise<AccountPrivacySettings?>, openedFromBirthdayScreen: Bool, present: @escaping (ViewController) -> Void) {
    let _ = context
    let _ = settings
    let _ = openedFromBirthdayScreen
    present(ViewController(navigationBarPresentationData: nil))
}

public func makeSetupTwoFactorAuthController(context: AccountContext) -> ViewController {
    let _ = context
    return ViewController(navigationBarPresentationData: nil)
}

public func makeBotSettingsScreen(context: AccountContext, peerId: EnginePeer.Id?) -> ViewController {
    let _ = context
    let _ = peerId
    return ViewController(navigationBarPresentationData: nil)
}

public func makeIncomingMessagePrivacyScreen(context: AccountContext, value: GlobalPrivacySettings.NonContactChatsPrivacy, exceptions: SelectivePrivacySettings, update: @escaping (GlobalPrivacySettings.NonContactChatsPrivacy) -> Void) -> ViewController {
    let _ = context
    let _ = value
    let _ = exceptions
    let _ = update
    return ViewController(navigationBarPresentationData: nil)
}

public func storageUsageExceptionsScreen(context: AccountContext, category: CacheStorageSettings.PeerStorageCategory, isModal: Bool = false) -> ViewController {
    let _ = context
    let _ = category
    let _ = isModal
    return ViewController(navigationBarPresentationData: nil)
}

public struct VoiceCallSettings: Equatable, Codable {
    public init() {
    }
}

public func selectivePrivacySettingsController(context: AccountContext, kind: SelectivePrivacySettingsKind, current: SelectivePrivacySettings, phoneDiscoveryEnabled: Bool? = nil, updated: @escaping (SelectivePrivacySettings, Bool?, GlobalPrivacySettings?) -> Void) -> ViewController {
    let _ = context
    let _ = kind
    let _ = current
    let _ = phoneDiscoveryEnabled
    let _ = updated
    return ViewController(navigationBarPresentationData: nil)
}

public struct TwoStepVerificationAccessConfiguration {
    public let configuration: TwoStepVerificationConfiguration
    public let password: String?

    public init(configuration: TwoStepVerificationConfiguration, password: String?) {
        self.configuration = configuration
        self.password = password
    }
}

public struct TwoStepVerificationUnlockSettingsControllerData {
    public static func access(configuration: TwoStepVerificationAccessConfiguration) -> TwoStepVerificationUnlockSettingsControllerData {
        let _ = configuration
        return TwoStepVerificationUnlockSettingsControllerData()
    }
}

public enum TwoStepVerificationUnlockSettingsControllerMode {
    case access(intro: Bool, data: Signal<TwoStepVerificationUnlockSettingsControllerData, NoError>?)
}

public func twoStepVerificationUnlockSettingsController(context: AccountContext, mode: TwoStepVerificationUnlockSettingsControllerMode, openSetupPasswordImmediately: Bool = false) -> ViewController {
    let _ = context
    let _ = mode
    let _ = openSetupPasswordImmediately
    return ViewController(navigationBarPresentationData: nil)
}

public struct SettingsSearchableItem {
    public init() {
    }
}

public final class SettingsSearchContainerNode: SearchDisplayControllerContentNode {
    private let openResult: (SettingsSearchableItem) -> Void

    public init(context: AccountContext, openResult: @escaping (SettingsSearchableItem) -> Void) {
        let _ = context
        self.openResult = openResult
        super.init()
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
