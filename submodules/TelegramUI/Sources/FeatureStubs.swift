import Foundation
import AsyncDisplayKit
import Display
import UIKit

public struct CallListSettings: Codable, Equatable {
    public var showTab: Bool

    public init(showTab: Bool = false) {
        self.showTab = showTab
    }

    public static var defaultSettings: CallListSettings {
        return CallListSettings()
    }
}

public final class PresentationCall {
    public init() {
    }
}

public struct PresentationCurrentCall: Equatable {
    public init() {
    }
}

public struct PremiumGiveawayInfo {
    public init() {
    }
}

public struct StoryCameraTransitionIn {
    public init() {
    }
}

public struct StoryCameraTransitionOut {
    public init() {
    }
}

public final class StoryCameraTransitionInCoordinator {
    public init() {
    }
}

public final class AnimatedNavigationStripeNode: ASDisplayNode {
    public struct Colors: Equatable {
        public var foreground: UIColor
        public var background: UIColor
        public var clearBackground: UIColor

        public init(foreground: UIColor, background: UIColor, clearBackground: UIColor) {
            self.foreground = foreground
            self.background = background
            self.clearBackground = clearBackground
        }
    }

    public struct Configuration: Equatable {
        public var height: CGFloat
        public var index: Int32

        public init(height: CGFloat, index: Int32) {
            self.height = height
            self.index = index
        }
    }

    public override init() {
        super.init()
    }

    public func update(colors: Colors, configuration: Configuration, transition: ContainedViewLayoutTransition) {
        let _ = colors
        let _ = configuration
        let _ = transition
    }
}

public final class TabBarAccountSwitchController: ViewController {
    public override init(navigationBarPresentationData: NavigationBarPresentationData?) {
        super.init(navigationBarPresentationData: navigationBarPresentationData)
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
