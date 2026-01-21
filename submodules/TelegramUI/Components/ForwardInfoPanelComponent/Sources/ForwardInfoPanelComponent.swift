import UIKit
import ComponentFlow
import Display
import TelegramCore
import TelegramPresentationData
import AccountContext

public struct ForwardInfoPanelComponent: Component {
    public let context: AccountContext
    public let authorName: String
    public let text: String
    public let entities: [MessageTextEntity]
    public let isChannel: Bool
    public let isVibrant: Bool
    public let fillsWidth: Bool
    
    public init(
        context: AccountContext,
        authorName: String,
        text: String,
        entities: [MessageTextEntity],
        isChannel: Bool,
        isVibrant: Bool,
        fillsWidth: Bool
    ) {
        self.context = context
        self.authorName = authorName
        self.text = text
        self.entities = entities
        self.isChannel = isChannel
        self.isVibrant = isVibrant
        self.fillsWidth = fillsWidth
    }
    
    public static func ==(lhs: ForwardInfoPanelComponent, rhs: ForwardInfoPanelComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        return lhs.authorName == rhs.authorName
            && lhs.text == rhs.text
            && lhs.entities == rhs.entities
            && lhs.isChannel == rhs.isChannel
            && lhs.isVibrant == rhs.isVibrant
            && lhs.fillsWidth == rhs.fillsWidth
    }
    
    public final class View: UIView {
        public let backgroundView: UIView
        
        override public init(frame: CGRect) {
            self.backgroundView = UIView()
            super.init(frame: frame)
            self.addSubview(self.backgroundView)
        }
        
        required public init?(coder: NSCoder) {
            return nil
        }
    }
    
    public func makeView() -> View {
        return View()
    }
    
    public func update(view: View, availableSize: CGSize, state: EmptyComponentState, environment: Environment<Empty>, transition: ComponentTransition) -> CGSize {
        let height: CGFloat = self.text.isEmpty ? 0.0 : 36.0
        let size = CGSize(width: availableSize.width, height: min(availableSize.height, height))
        transition.setFrame(view: view.backgroundView, frame: CGRect(origin: .zero, size: size))
        return size
    }
}
