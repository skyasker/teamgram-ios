import Foundation
import UIKit
import Display
import Postbox
import TelegramCore
import SwiftSignalKit
import TelegramPresentationData

public final class AuthorizationSequenceSplashController: ViewController {
    private var controllerNode: AuthorizationSequenceSplashControllerNode {
        return self.displayNode as! AuthorizationSequenceSplashControllerNode
    }

    private let accountManager: AccountManager<TelegramAccountManagerTypes>
    private let account: UnauthorizedAccount
    private var presentationData: PresentationData

    var nextPressed: ((PresentationStrings?) -> Void)?

    private let suggestedLocalization = Promise<SuggestedLocalizationInfo?>()
    private let activateLocalizationDisposable = MetaDisposable()
    private let suggestedLocalizationDisposable = MetaDisposable()

    init(accountManager: AccountManager<TelegramAccountManagerTypes>, account: UnauthorizedAccount, presentationData: PresentationData) {
        self.accountManager = accountManager
        self.account = account
        self.presentationData = presentationData

        self.suggestedLocalization.set(.single(nil)
        |> then(TelegramEngineUnauthorized(account: self.account).localization.currentlySuggestedLocalization(extractKeys: ["Login.ContinueWithLocalization"])))

        super.init(navigationBarPresentationData: nil)

        self.supportedOrientations = ViewControllerSupportedOrientations(regularSize: .all, compactSize: .portrait)
        self.statusBar.statusBarStyle = presentationData.theme.intro.statusBarStyle.style
    }

    required init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        self.activateLocalizationDisposable.dispose()
        self.suggestedLocalizationDisposable.dispose()
    }

    public override func loadDisplayNode() {
        let node = AuthorizationSequenceSplashControllerNode(theme: self.presentationData.theme, strings: self.presentationData.strings, reduceMotion: self.presentationData.reduceMotion)
        node.startPressed = { [weak self] in
            self?.activateLocalization("en")
        }
        node.alternativeLanguagePressed = { [weak self] code in
            self?.activateLocalization(code)
        }
        self.displayNode = node
        self.displayNodeDidLoad()

        self.suggestedLocalizationDisposable.set((self.suggestedLocalization.get()
        |> deliverOnMainQueue).start(next: { [weak self] localization in
            self?.controllerNode.updateSuggestedLocalization(localization)
        }))
    }

    func animateIn() {
        self.controllerNode.animateIn()
    }

    var buttonFrame: CGRect {
        return self.controllerNode.startButtonFrame
    }

    var buttonTitle: String {
        return self.controllerNode.startButtonTitle
    }

    var animationSnapshot: UIView? {
        return self.controllerNode.createAnimationSnapshot()
    }

    var textSnaphot: UIView? {
        return self.controllerNode.createTextSnapshot()
    }

    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.controllerNode.setIsActive(true)
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.controllerNode.setIsActive(false)
    }

    public override func containerLayoutUpdated(_ layout: ContainerViewLayout, transition: ContainedViewLayoutTransition) {
        super.containerLayoutUpdated(layout, transition: transition)
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: 0.0, transition: transition)
    }

    private func activateLocalization(_ code: String) {
        let currentCode = self.accountManager.transaction { transaction -> String in
            if let current = transaction.getSharedData(SharedDataKeys.localizationSettings)?.get(LocalizationSettings.self) {
                return current.primaryComponent.languageCode
            } else {
                return "en"
            }
        }
        let suggestedCode = self.suggestedLocalization.get()
        |> map { localization -> String? in
            return localization?.availableLocalizations.first?.languageCode
        }

        let _ = (combineLatest(currentCode, suggestedCode)
        |> take(1)
        |> deliverOnMainQueue).start(next: { [weak self] currentCode, suggestedCode in
            guard let strongSelf = self else {
                return
            }

            if let suggestedCode = suggestedCode {
                _ = TelegramEngineUnauthorized(account: strongSelf.account).localization.markSuggestedLocalizationAsSeenInteractively(languageCode: suggestedCode).start()
            }

            if currentCode == code {
                strongSelf.pressNext(strings: nil)
                return
            }

            strongSelf.controllerNode.isEnabled = false
            let accountManager = strongSelf.accountManager

            strongSelf.activateLocalizationDisposable.set(TelegramEngineUnauthorized(account: strongSelf.account).localization.downloadAndApplyLocalization(accountManager: accountManager, languageCode: code).start(completed: {
                let _ = (accountManager.transaction { transaction -> PresentationStrings? in
                    let localizationSettings: LocalizationSettings?
                    if let current = transaction.getSharedData(SharedDataKeys.localizationSettings)?.get(LocalizationSettings.self) {
                        localizationSettings = current
                    } else {
                        localizationSettings = nil
                    }
                    let stringsValue: PresentationStrings
                    if let localizationSettings = localizationSettings {
                        stringsValue = PresentationStrings(primaryComponent: PresentationStrings.Component(languageCode: localizationSettings.primaryComponent.languageCode, localizedName: localizationSettings.primaryComponent.localizedName, pluralizationRulesCode: localizationSettings.primaryComponent.customPluralizationCode, dict: dictFromLocalization(localizationSettings.primaryComponent.localization)), secondaryComponent: localizationSettings.secondaryComponent.flatMap({ PresentationStrings.Component(languageCode: $0.languageCode, localizedName: $0.localizedName, pluralizationRulesCode: $0.customPluralizationCode, dict: dictFromLocalization($0.localization)) }), groupingSeparator: "")
                    } else {
                        stringsValue = defaultPresentationStrings
                    }
                    return stringsValue
                }
                |> deliverOnMainQueue).start(next: { strings in
                    guard let self else {
                        return
                    }
                    if let strings {
                        self.presentationData = self.presentationData.withStrings(strings)
                        self.controllerNode.updatePresentationData(theme: self.presentationData.theme, strings: self.presentationData.strings, reduceMotion: self.presentationData.reduceMotion)
                    }
                    self.controllerNode.isEnabled = true
                    self.pressNext(strings: strings)
                })
            }))
        })
    }

    private func pressNext(strings: PresentationStrings?) {
        if let navigationController = self.navigationController, navigationController.viewControllers.last === self {
            self.nextPressed?(strings)
        }
    }
}
